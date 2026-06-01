import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../codegen/flutter_code_generator.dart';

enum _BuildStatus { idle, generating, installing, building, done, error }

enum _BuildPlatform { windows, android }

class CompilePage extends StatefulWidget {
  const CompilePage({super.key});

  @override
  State<CompilePage> createState() => _CompilePageState();
}

class _CompilePageState extends State<CompilePage> {
  _BuildPlatform _platform = _BuildPlatform.windows;
  _BuildStatus _status = _BuildStatus.idle;
  final List<String> _logs = [];
  String? _outputPath;
  String? _errorMsg;

  void _log(String line) {
    setState(() => _logs.add(line));
  }

  // ── Pick output folder ────────────────────────────────────────
  Future<void> _pickOutputFolder() async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choose output folder for your app',
    );
    if (result != null && mounted) {
      final state = context.read<AppState>();
      final project = state.activeProject;
      if (project != null) {
        state.updateProjectOutputPath(project.id, result);
      }
    }
  }

  Future<void> _build() async {
    final state = context.read<AppState>();
    final project = state.activeProject;
    if (project == null) return;

    setState(() {
      _status = _BuildStatus.generating;
      _logs.clear();
      _outputPath = null;
      _errorMsg = null;
    });

    try {
      // ── 1. Generate project files ────────────────────────────
      _log('📦 Generating Flutter project files...');
      final gen = FlutterCodeGenerator(project);
      final files = gen.generate();

      // ── 2. Determine base directory ──────────────────────────
      // Use user-selected outputPath if set, otherwise system temp dir.
      final String buildRoot;
      if (project.outputPath != null && project.outputPath!.isNotEmpty) {
        buildRoot = project.outputPath!;
        _log('📂 Using custom output folder: $buildRoot');
      } else {
        final tmpDir = await getTemporaryDirectory();
        buildRoot = tmpDir.path;
        _log('📂 Using system temp folder: $buildRoot');
      }

      final projectName = project.name
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '_');
      final projectDir = Directory(p.join(buildRoot, projectName));

      // ── 3. Scaffold only if platform runner is missing ───────────
      setState(() => _status = _BuildStatus.installing);
      final windowsRunnerDir = Directory(p.join(projectDir.path, 'windows', 'runner'));
      final androidDir       = Directory(p.join(projectDir.path, 'android'));
      final alreadyScaffolded = _platform == _BuildPlatform.windows
          ? await windowsRunnerDir.exists()
          : await androidDir.exists();
      if (!alreadyScaffolded) {
        _log('🔧 Running flutter create to scaffold project...');
        await projectDir.create(recursive: true);
        final createResult = await _run(
          'flutter',
          ['create', '--project-name', projectName, '.'],
          workingDir: projectDir.path,
        );
        if (createResult.exitCode != 0) {
          throw Exception('flutter create failed:\n${createResult.stderr}');
        }
      } else {
        _log('✅ Flutter project already scaffolded — skipping flutter create');
      }

      // ── Write generated source files (never deletes scaffold) ───
      await projectDir.create(recursive: true);
      for (final entry in files.entries) {
        final file = File(p.join(projectDir.path, entry.key));
        await file.parent.create(recursive: true);
        await file.writeAsString(entry.value);
      }
      _log('✅ Project files written to ${projectDir.path}');

      // ── Copy images into assets/images/ (always, to keep in sync) ────
      final assetsDir = Directory(p.join(projectDir.path, 'assets', 'images'));
      await assetsDir.create(recursive: true);
      final imagePaths = gen.collectImagePaths();
      if (imagePaths.isNotEmpty) {
        _log('🖼️  Syncing ${imagePaths.length} image(s) to assets...');
        for (final srcPath in imagePaths) {
          final srcFile = File(srcPath);
          if (await srcFile.exists()) {
            final fileName = p.basename(srcPath);
            await srcFile.copy(p.join(assetsDir.path, fileName));
            _log('   ✅ ${fileName}');
          } else {
            _log('   ⚠️  Missing: $srcPath');
          }
        }
      }

      // ── 4. Inject windows/runner files AFTER scaffolding ──────
      if (_platform == _BuildPlatform.windows) {
        _log('🔧 Injecting custom windows/runner/main.cpp...');
        final mainCpp = File(
            p.join(projectDir.path, 'windows', 'runner', 'main.cpp'));
        await mainCpp.writeAsString(gen.windowsMainCpp());

        _log('🔧 Injecting windows/runner/CMakeLists.txt (WIN32 subsystem)...');
        final runnerCmake = File(
            p.join(projectDir.path, 'windows', 'runner', 'CMakeLists.txt'));
        await runnerCmake.writeAsString(gen.windowsRunnerCMake());

        _log('🔧 Injecting windows/runner/runner.exe.manifest...');
        final manifest = File(
            p.join(projectDir.path, 'windows', 'runner', 'runner.exe.manifest'));
        await manifest.writeAsString(gen.windowsAppManifest());
      }

      // ── 5. flutter pub get ────────────────────────────────────
      _log('📥 Running flutter pub get...');
      final pubResult = await _run(
        'flutter',
        ['pub', 'get'],
        workingDir: projectDir.path,
      );
      if (pubResult.exitCode != 0) {
        throw Exception('flutter pub get failed:\n${pubResult.stderr}');
      }

      // ── 6. Patch Firebase C++ SDK CMakeLists.txt (CMake ≥ 3.5 compat) ──
      if (_platform == _BuildPlatform.windows) {
        _log('🔧 Patching Firebase SDK CMakeLists.txt for CMake compatibility...');
        await _patchFirebaseCMakeLists(projectDir.path);
      }

      // ── 7. Build ──────────────────────────────────────────────
      setState(() => _status = _BuildStatus.building);
      final targetArg =
          _platform == _BuildPlatform.windows ? 'windows' : 'apk';

      if (_platform == _BuildPlatform.windows) {
        // Phase 1: CMake configure to generate vcxproj files
        _log('⚙️  Configuring CMake (phase 1/2)...');
        final configProc = await Process.start(
          'flutter', ['build', 'windows', '--release', '--config-only'],
          workingDirectory: projectDir.path, runInShell: true,
        );
        configProc.stdout.transform(utf8.decoder).listen(_log);
        configProc.stderr.transform(utf8.decoder).listen((l) => _log('⚠️  $l'));
        await configProc.exitCode; // ignore exit — vcxprojs are generated even on error

        // Phase 2: Patch generated vcxproj files (C++17 + /WX-)
        _log('🔧 Patching Firebase plugin vcxproj files (C++17, /WX-)...');
        await _patchFirebaseVcxproj(projectDir.path);
      }

      _log('🚀 Running flutter build $targetArg...');
      final buildArgs = ['build', targetArg, '--release'];

      final buildProc = await Process.start(
        'flutter',
        buildArgs,
        workingDirectory: projectDir.path,
        runInShell: true,
      );

      buildProc.stdout.transform(utf8.decoder).listen(_log);
      buildProc.stderr.transform(utf8.decoder).listen(
          (l) => _log('⚠️  $l'));

      final exitCode = await buildProc.exitCode;
      if (exitCode != 0) {
        throw Exception('Build failed with exit code $exitCode');
      }

      // ── 7. Find output ────────────────────────────────────────
      String outPath;
      if (_platform == _BuildPlatform.windows) {
        outPath = p.join(projectDir.path, 'build', 'windows', 'x64',
            'runner', 'Release');
      } else {
        outPath = p.join(projectDir.path, 'build', 'app', 'outputs',
            'flutter-apk', 'app-release.apk');
      }

      setState(() {
        _status = _BuildStatus.done;
        _outputPath = outPath;
      });
      _log('✅ Build complete! Output: $outPath');
    } catch (e) {
      setState(() {
        _status = _BuildStatus.error;
        _errorMsg = e.toString();
      });
      _log('❌ Error: $e');
    }
  }

  /// Patches any firebase_cpp_sdk CMakeLists.txt files that use
  /// cmake_minimum_required(VERSION < 3.5) to be compatible with
  /// modern CMake by updating to VERSION 3.5...3.31 syntax.
  Future<void> _patchFirebaseCMakeLists(String projectPath) async {
    // Search in the project's build directory and pub cache
    final searchDirs = [
      p.join(projectPath, 'build'),
      p.join(projectPath, '.dart_tool'),
    ];

    // Also search pub cache
    final home = Platform.environment['USERPROFILE'] ??
        Platform.environment['HOME'] ?? '';
    if (home.isNotEmpty) {
      searchDirs.add(p.join(home, 'AppData', 'Local', 'Pub', 'Cache'));
      searchDirs.add(p.join(home, '.pub-cache'));
    }

    int patchCount = 0;
    for (final dirPath in searchDirs) {
      final dir = Directory(dirPath);
      if (!await dir.exists()) continue;
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File && p.basename(entity.path) == 'CMakeLists.txt') {
          try {
            final content = await entity.readAsString();
            // Match cmake_minimum_required(VERSION X) where X < 3.5
            final oldPattern = RegExp(
              r'cmake_minimum_required\s*\(\s*VERSION\s+([0-9]+\.[0-9]+)\s*\)',
              caseSensitive: false,
            );
            final match = oldPattern.firstMatch(content);
            if (match != null) {
              final ver = match.group(1)!;
              final parts = ver.split('.');
              final major = int.tryParse(parts[0]) ?? 99;
              final minor = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
              if (major < 3 || (major == 3 && minor < 5)) {
                final patched = content.replaceFirst(
                  oldPattern,
                  'cmake_minimum_required(VERSION $ver...3.31)',
                );
                await entity.writeAsString(patched);
                patchCount++;
                _log('   ✅ Patched: ${entity.path}');
              }
            }
          } catch (_) {
            // Skip files we can't read/write
          }
        }
      }
    }
    if (patchCount == 0) {
      _log('   ℹ️  No CMakeLists.txt files needed patching');
    } else {
      _log('   ✅ Patched $patchCount CMakeLists.txt file(s)');
    }
  }

  /// Patches Firebase plugin .vcxproj files to:
  /// 1. Disable warnings-as-errors (/WX -> /WX-)
  /// 2. Force C++17 standard to fix std::variant errors with VS 2022 17.12+
  Future<void> _patchFirebaseVcxproj(String projectPath) async {
    final buildDir = Directory(p.join(projectPath, 'build'));
    if (!await buildDir.exists()) return;

    int patchCount = 0;
    await for (final entity in buildDir.list(recursive: true, followLinks: false)) {
      if (entity is File && entity.path.endsWith('.vcxproj') &&
          entity.path.toLowerCase().contains('firebase')) {
        try {
          var content = await entity.readAsString();
          bool changed = false;

          // Fix warnings-as-errors
          if (content.contains('/WX') && !content.contains('/WX-')) {
            content = content.replaceAll('/WX', '/WX-');
            changed = true;
          }

          // Force C++17 to fix std::variant errors with VS 2022 17.12+
          if (content.contains('<LanguageStandard>') && !content.contains('stdcpp17')) {
            content = content.replaceAll(
              RegExp(r'<LanguageStandard>.*?</LanguageStandard>'),
              '<LanguageStandard>stdcpp17</LanguageStandard>',
            );
            changed = true;
          } else if (!content.contains('<LanguageStandard>')) {
            content = content.replaceAll(
              '</ClCompile>',
              '  <LanguageStandard>stdcpp17</LanguageStandard>\n    </ClCompile>',
            );
            changed = true;
          }

          if (changed) {
            await entity.writeAsString(content);
            patchCount++;
            _log('   ✅ Patched: ${p.basename(entity.path)}');
          }
        } catch (_) {}
      }
    }

    if (patchCount == 0) {
      _log('   ℹ️  No Firebase vcxproj files needed patching (build will patch at CMake time)');
    } else {
      _log('   ✅ Patched $patchCount Firebase project file(s)');
    }
  }

  Future<ProcessResult> _run(
    String executable,
    List<String> args, {
    required String workingDir,
  }) async {
    _log('> $executable ${args.join(' ')}');
    return Process.run(
      executable,
      args,
      workingDirectory: workingDir,
      runInShell: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final project = state.activeProject;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(
        children: [
          // ── Top bar ─────────────────────────────────────────
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppTheme.textSec, size: 16),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              Text('Compile App',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textPri,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              if (project != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceAlt,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(project.name,
                      style: GoogleFonts.inter(
                          color: AppTheme.textSec, fontSize: 12)),
                ),
              ],
            ]),
          ),

          Expanded(
            child: Row(
              children: [
                // Left: config panel
                Container(
                  width: 320,
                  color: AppTheme.surface,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel('Platform'),
                      const SizedBox(height: 10),
                      _PlatformCard(
                        label: 'Windows',
                        icon: Icons.window_rounded,
                        subtitle: 'Compiles to .exe',
                        selected: _platform == _BuildPlatform.windows,
                        onTap: () => setState(
                            () => _platform = _BuildPlatform.windows),
                      ),
                      const SizedBox(height: 8),
                      _PlatformCard(
                        label: 'Android',
                        icon: Icons.android_rounded,
                        subtitle: 'Compiles to .apk',
                        selected: _platform == _BuildPlatform.android,
                        onTap: () => setState(
                            () => _platform = _BuildPlatform.android),
                      ),
                      const SizedBox(height: 28),

                      // ── Output folder ────────────────────────
                      _SectionLabel('Output Folder'),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _pickOutputFolder,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceAlt,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: project?.outputPath != null
                                  ? AppTheme.accent
                                  : AppTheme.border,
                              width: project?.outputPath != null ? 1.5 : 1,
                            ),
                          ),
                          child: Row(children: [
                            Icon(
                              project?.outputPath != null
                                  ? Icons.folder_rounded
                                  : Icons.folder_open_rounded,
                              color: project?.outputPath != null
                                  ? AppTheme.accent
                                  : AppTheme.textMuted,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                project?.outputPath ?? 'System temp folder',
                                style: GoogleFonts.sourceCodePro(
                                  color: project?.outputPath != null
                                      ? AppTheme.textPri
                                      : AppTheme.textMuted,
                                  fontSize: 11,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.edit_rounded,
                                color: AppTheme.textMuted, size: 13),
                          ]),
                        ),
                      ),
                      if (project?.outputPath != null) ...[
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () {
                            if (project != null) {
                              context.read<AppState>()
                                  .updateProjectOutputPath(project.id, null);
                            }
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.close_rounded,
                                  color: AppTheme.textMuted, size: 12),
                              const SizedBox(width: 4),
                              Text('Reset to temp',
                                  style: GoogleFonts.inter(
                                      color: AppTheme.textMuted,
                                      fontSize: 11)),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 28),
                      _SectionLabel('Project Info'),
                      const SizedBox(height: 10),
                      _InfoRow(label: 'Name', value: project?.name ?? '—'),
                      const SizedBox(height: 6),
                      _InfoRow(
                        label: 'Screens',
                        value: '${project?.screens.length ?? 0}',
                      ),
                      const SizedBox(height: 6),
                      _InfoRow(
                        label: 'Elements',
                        value:
                            '${project?.screens.fold<int>(0, (sum, s) => sum + s.elements.length) ?? 0}',
                      ),
                      const Spacer(),

                      // Compile button
                      _status == _BuildStatus.idle ||
                              _status == _BuildStatus.done ||
                              _status == _BuildStatus.error
                          ? _CompileButton(onTap: _build)
                          : _BuildingIndicator(status: _status),
                    ],
                  ),
                ),

                const VerticalDivider(width: 1, color: AppTheme.border),

                // Right: log output
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 40,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        color: AppTheme.surfaceAlt,
                        child: Row(children: [
                          const Icon(Icons.terminal_rounded,
                              color: AppTheme.textSec, size: 14),
                          const SizedBox(width: 8),
                          Text('Build Output',
                              style: GoogleFonts.inter(
                                  color: AppTheme.textSec,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                          const Spacer(),
                          if (_logs.isNotEmpty)
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _logs.clear()),
                              child: Text('Clear',
                                  style: GoogleFonts.inter(
                                      color: AppTheme.textMuted,
                                      fontSize: 11)),
                            ),
                        ]),
                      ),
                      const Divider(height: 1, color: AppTheme.border),
                      Expanded(
                        child: _logs.isEmpty
                            ? Center(
                                child: Text(
                                  'Hit Compile to start building',
                                  style: GoogleFonts.inter(
                                      color: AppTheme.textMuted,
                                      fontSize: 13),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: _logs.length,
                                itemBuilder: (_, i) => Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    _logs[i],
                                    style: GoogleFonts.sourceCodePro(
                                      color: _logColor(_logs[i]),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      if (_outputPath != null)
                        _OutputPathBar(path: _outputPath!),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _logColor(String line) {
    if (line.startsWith('✅')) return AppTheme.success;
    if (line.startsWith('❌') || line.startsWith('⚠️')) return AppTheme.error;
    if (line.startsWith('🚀') ||
        line.startsWith('📦') ||
        line.startsWith('🔧') ||
        line.startsWith('📥') ||
        line.startsWith('📂')) return AppTheme.accent;
    if (line.startsWith('>')) return AppTheme.textMuted;
    return AppTheme.textSec;
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: GoogleFonts.spaceGrotesk(
            color: AppTheme.textSec,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8));
  }
}

class _PlatformCard extends StatefulWidget {
  final String label;
  final IconData icon;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _PlatformCard({
    required this.label,
    required this.icon,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_PlatformCard> createState() => _PlatformCardState();
}

class _PlatformCardState extends State<_PlatformCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.selected
                ? AppTheme.accentGlow
                : (_hovered ? AppTheme.surfaceAlt : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: widget.selected ? AppTheme.accent : AppTheme.border,
                width: widget.selected ? 1.5 : 1),
          ),
          child: Row(children: [
            Icon(widget.icon,
                color: widget.selected
                    ? AppTheme.accent
                    : AppTheme.textSec,
                size: 22),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.label,
                    style: GoogleFonts.spaceGrotesk(
                        color: widget.selected
                            ? AppTheme.accent
                            : AppTheme.textPri,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                Text(widget.subtitle,
                    style: GoogleFonts.inter(
                        color: AppTheme.textSec, fontSize: 11)),
              ],
            ),
            const Spacer(),
            if (widget.selected)
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.accent, size: 18),
          ]),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(label,
          style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 12)),
      const Spacer(),
      Text(value,
          style: GoogleFonts.inter(
              color: AppTheme.textPri,
              fontSize: 12,
              fontWeight: FontWeight.w600)),
    ]);
  }
}

class _CompileButton extends StatefulWidget {
  final VoidCallback onTap;
  const _CompileButton({required this.onTap});

  @override
  State<_CompileButton> createState() => _CompileButtonState();
}

class _CompileButtonState extends State<_CompileButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.accent, AppTheme.accentHot],
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: _hovered
                ? [BoxShadow(color: AppTheme.accentGlow, blurRadius: 20)]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.rocket_launch_rounded,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text('Compile App',
                  style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuildingIndicator extends StatelessWidget {
  final _BuildStatus status;
  const _BuildingIndicator({required this.status});

  String get label {
    switch (status) {
      case _BuildStatus.generating: return 'Generating code...';
      case _BuildStatus.installing: return 'Setting up project...';
      case _BuildStatus.building:   return 'Building...';
      default:                      return 'Working...';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 16, height: 16,
            child: CircularProgressIndicator(
              color: AppTheme.accent, strokeWidth: 2,
            ),
          ),
          const SizedBox(width: 12),
          Text(label,
              style: GoogleFonts.inter(
                  color: AppTheme.textSec, fontSize: 13)),
        ],
      ),
    );
  }
}

class _OutputPathBar extends StatelessWidget {
  final String path;
  const _OutputPathBar({required this.path});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.success.withOpacity(0.1),
        border: const Border(top: BorderSide(color: AppTheme.success, width: 1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.folder_open_rounded,
              color: AppTheme.success, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(path,
                style: GoogleFonts.sourceCodePro(
                    color: AppTheme.success, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}