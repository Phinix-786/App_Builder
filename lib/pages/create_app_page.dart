import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import 'screen_manager_page.dart';

class CreateAppPage extends StatefulWidget {
  const CreateAppPage({super.key});

  @override
  State<CreateAppPage> createState() => _CreateAppPageState();
}

class _CreateAppPageState extends State<CreateAppPage>
    with SingleTickerProviderStateMixin {
  // ── Step tracking ─────────────────────────────────────────
  int _step = 1; // 1 = name, 2 = location

  // ── Step 1: App name ──────────────────────────────────────
  final _nameCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  bool _nameValid = false;

  // ── Step 2: Output location ───────────────────────────────
  String? _selectedPath;
  String _platform = 'windows'; // default platform
  bool _scaffolding = false;
  String _scaffoldStatus = '';

  // ── Animation ─────────────────────────────────────────────
  late AnimationController _animCtrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();

    _nameCtrl.addListener(() {
      final v = _nameCtrl.text.trim().isNotEmpty;
      if (v != _nameValid) setState(() => _nameValid = v);
    });

    Future.delayed(const Duration(milliseconds: 300),
        () => _nameFocus.requestFocus());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nameFocus.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Step transitions ──────────────────────────────────────
  void _goToStep2() {
    if (!_nameValid) return;
    _animCtrl.reverse().then((_) {
      setState(() => _step = 2);
      _animCtrl.forward();
    });
  }

  void _goToStep1() {
    _animCtrl.reverse().then((_) {
      setState(() => _step = 1);
      _animCtrl.forward();
      Future.delayed(const Duration(milliseconds: 200),
          () => _nameFocus.requestFocus());
    });
  }

  // ── Location picker ───────────────────────────────────────
  Future<void> _pickFolder() async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choose output folder for your app',
    );
    if (result != null) {
      setState(() => _selectedPath = result);
    }
  }

  // ── Create project ────────────────────────────────────────
  Future<void> _create() async {
    final name = _nameCtrl.text.trim();
    final state = context.read<AppState>();

    state.createProject(name, outputPath: _selectedPath, platform: _platform);
    final project = state.projects.last;
    state.openProject(project);

    // ── Scaffold Flutter project immediately if output path is set ──
    if (_selectedPath != null && _selectedPath!.isNotEmpty) {
      setState(() { _scaffolding = true; _scaffoldStatus = 'Creating Flutter project...'; });
      try {
        final projectName = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
        final projectDir = Directory(p.join(_selectedPath!, projectName));
        // Always recreate to ensure full scaffold (windows/, linux/, etc.)
        if (await projectDir.exists()) await projectDir.delete(recursive: true);
        await projectDir.create(recursive: true);
        setState(() => _scaffoldStatus = 'Running flutter create...');
        final result = await Process.run(
          'flutter', ['create', '--project-name', projectName, '.'],
          workingDirectory: projectDir.path,
          runInShell: true,
        );
        if (result.exitCode != 0) {
          setState(() => _scaffoldStatus = 'flutter create failed — compile later.');
          await Future.delayed(const Duration(seconds: 2));
        } else {
          // Create assets/images immediately after scaffolding
          final assetsDir = Directory(p.join(projectDir.path, 'assets', 'images'));
          await assetsDir.create(recursive: true);
          setState(() => _scaffoldStatus = 'Project ready! ✅');
          await Future.delayed(const Duration(milliseconds: 800));
        }
      } catch (_) {}
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ScreenManagerPage(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(
        children: [
          // ── Top bar ──────────────────────────────────────────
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
                onPressed: () {
                  if (_step == 2) {
                    _goToStep1();
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(width: 8),
              Text(
                _step == 1 ? 'New App' : 'Choose Location',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPri,
                    fontSize: 16,
                    fontWeight: FontWeight.w700),
              ),
            ]),
          ),

          // ── Step content ─────────────────────────────────────
          Expanded(
            child: Center(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: _step == 1 ? _buildNameStep() : _buildLocationStep(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 1: Name ──────────────────────────────────────────
  Widget _buildNameStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepIndicator(current: 1, total: 2),
        const SizedBox(height: 36),
        Text('Name your app',
            style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textPri,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -1)),
        const SizedBox(height: 8),
        Text(
          'Give your app a name. You can change this later.',
          style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 14),
        ),
        const SizedBox(height: 36),
        TextField(
          controller: _nameCtrl,
          focusNode: _nameFocus,
          style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textPri,
              fontSize: 16,
              fontWeight: FontWeight.w500),
          decoration: const InputDecoration(
            hintText: 'e.g. My Awesome App',
            prefixIcon: Icon(Icons.apps_rounded,
                color: AppTheme.textMuted, size: 18),
          ),
          onSubmitted: (_) => _goToStep2(),
        ),
        const SizedBox(height: 28),
        Text('Target Platform',
            style: GoogleFonts.inter(
                color: AppTheme.textSec,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4)),
        const SizedBox(height: 10),
        Row(
          children: [
            _PlatformChip(label: 'Windows', icon: Icons.desktop_windows_rounded, value: 'windows', selected: _platform, onTap: (v) => setState(() => _platform = v)),
            const SizedBox(width: 8),
            _PlatformChip(label: 'Mobile', icon: Icons.smartphone_rounded, value: 'mobile', selected: _platform, onTap: (v) => setState(() => _platform = v)),
            const SizedBox(width: 8),
            _PlatformChip(label: 'Tablet', icon: Icons.tablet_rounded, value: 'tablet', selected: _platform, onTap: (v) => setState(() => _platform = v)),
          ],
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: _ActionButton(
            label: 'Continue',
            enabled: _nameValid,
            onTap: _goToStep2,
          ),
        ),
      ],
    );
  }

  // ── Step 2: Location ──────────────────────────────────────
  Widget _buildLocationStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepIndicator(current: 2, total: 2),
        const SizedBox(height: 36),
        Text('Choose output folder',
            style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textPri,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -1)),
        const SizedBox(height: 8),
        Text(
          'Where should your app be built? Leave empty to use the system temp folder.',
          style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 14),
        ),
        const SizedBox(height: 32),

        // ── Folder picker card ──────────────────────────────
        GestureDetector(
          onTap: _pickFolder,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedPath != null
                    ? AppTheme.accent
                    : AppTheme.border,
                width: _selectedPath != null ? 1.5 : 1,
              ),
            ),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _selectedPath != null
                      ? AppTheme.accent.withOpacity(0.15)
                      : AppTheme.border.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _selectedPath != null
                      ? Icons.folder_rounded
                      : Icons.folder_open_rounded,
                  color: _selectedPath != null
                      ? AppTheme.accent
                      : AppTheme.textMuted,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedPath != null ? 'Output folder' : 'No folder selected',
                      style: GoogleFonts.inter(
                          color: AppTheme.textSec,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _selectedPath ?? 'Tap to browse...',
                      style: GoogleFonts.sourceCodePro(
                        color: _selectedPath != null
                            ? AppTheme.textPri
                            : AppTheme.textMuted,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textMuted,
                size: 18,
              ),
            ]),
          ),
        ),

        // ── Clear path button ───────────────────────────────
        if (_selectedPath != null) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => setState(() => _selectedPath = null),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 14),
                const SizedBox(width: 4),
                Text('Clear (use temp folder)',
                    style: GoogleFonts.inter(
                        color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
        ],

        const SizedBox(height: 8),
        Text(
          _selectedPath == null
              ? 'The app will be built in the system temp directory.'
              : 'Your app will be built inside this folder.',
          style: GoogleFonts.inter(
              color: AppTheme.textMuted, fontSize: 12),
        ),

        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: _scaffolding
              ? Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(color: AppTheme.accent, strokeWidth: 2)),
                    const SizedBox(width: 12),
                    Text(_scaffoldStatus,
                        style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 13)),
                  ]),
                )
              : _ActionButton(
                  label: 'Create App',
                  enabled: true,
                  onTap: _create,
                  icon: Icons.rocket_launch_rounded,
                ),
        ),
      ],
    );
  }
}

// ── Step indicator ─────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  final int current;
  final int total;
  const _StepIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i < current;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < total - 1 ? 6 : 0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              decoration: BoxDecoration(
                color: active ? AppTheme.accent : AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── Action button ──────────────────────────────────────────────
class _ActionButton extends StatefulWidget {
  final bool enabled;
  final VoidCallback onTap;
  final String label;
  final IconData? icon;
  const _ActionButton({
    required this.enabled,
    required this.onTap,
    required this.label,
    this.icon,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.enabled ? widget.onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 52,
          decoration: BoxDecoration(
            gradient: widget.enabled
                ? const LinearGradient(
                    colors: [AppTheme.accent, AppTheme.accentHot],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight)
                : null,
            color: widget.enabled ? null : AppTheme.surfaceAlt,
            borderRadius: BorderRadius.circular(10),
            boxShadow: widget.enabled && _hovered
                ? [BoxShadow(
                    color: AppTheme.accentGlow,
                    blurRadius: 20, spreadRadius: 0)]
                : [],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.label,
                    style: GoogleFonts.spaceGrotesk(
                        color: widget.enabled
                            ? Colors.white
                            : AppTheme.textMuted,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                if (widget.enabled) ...[
                  const SizedBox(width: 8),
                  Icon(
                    widget.icon ?? Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlatformChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final String selected;
  final void Function(String) onTap;
  const _PlatformChip({required this.label, required this.icon, required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = value == selected;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppTheme.accent.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: active ? AppTheme.accent : AppTheme.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: active ? AppTheme.accent : AppTheme.textMuted),
              const SizedBox(height: 4),
              Text(label, style: GoogleFonts.inter(
                color: active ? AppTheme.accent : AppTheme.textMuted,
                fontSize: 11, fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }
}