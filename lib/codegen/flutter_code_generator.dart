// ─────────────────────────────────────────────────────────────
//  Flutter Code Generator — orchestrates file generation for
//  a full Flutter project from an AppProject.
//
//  Element-specific code generation lives in:
//    codegen/text_codegen.dart    — text widgets + animations
//    codegen/button_codegen.dart  — button widgets + actions
//    codegen/codegen_helpers.dart — shared utilities
// ─────────────────────────────────────────────────────────────
import '../models/models.dart';
import '../elements/image_element.dart';
import '../elements/container_element.dart';
import '../elements/google_login_element.dart';
import 'codegen_helpers.dart';
import 'text_codegen.dart';
import 'button_codegen.dart';
import 'image_codegen.dart';
import 'container_codegen.dart';
import 'google_login_codegen.dart';

class FlutterCodeGenerator {
  final AppProject project;

  FlutterCodeGenerator(this.project);

  // ── Entry point ───────────────────────────────────────────────
  Map<String, String> generate() {
    final files = <String, String>{};

    files['pubspec.yaml'] = _pubspec();
    files['lib/main.dart'] = _mainDart();
    files['lib/app.dart']  = _appDart();

    for (final screen in project.screens) {
      final fileName = 'lib/screens/${codegenSnakeCase(screen.name)}_screen.dart';
      files[fileName] = _screenDart(screen);
    }

    files['android/app/src/main/AndroidManifest.xml'] = _androidManifest();

    return files;
  }

  // ── Windows main.cpp ──────────────────────────────────────────
  String windowsMainCpp() {
    final appName      = codegenSnakeCase(project.name);
    final titleLiteral = 'L"$appName"';
    return '''
#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  flutter::DartProject project(L"data");
  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();
  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));
  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create($titleLiteral, origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);
  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }
  ::CoUninitialize();
  return EXIT_SUCCESS;
}
''';
  }

  // ── windows/runner/CMakeLists.txt ─────────────────────────────
  // Ensures WIN32 subsystem so no console window flashes on launch.
  String windowsRunnerCMake() {
    final appName = codegenSnakeCase(project.name);
    return '''
cmake_minimum_required(VERSION 3.14...3.31)
project(runner LANGUAGES CXX)

set(BINARY_NAME "$appName")

cmake_policy(SET CMP0063 NEW)

set(CMAKE_INSTALL_RPATH "\$ORIGIN/lib")

# Configure build options.
get_property(IS_MULTICONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(IS_MULTICONFIG)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release"
    CACHE STRING "" FORCE)
endif()
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "Flutter build mode" FORCE)
  set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
    "Debug" "Profile" "Release")
endif()

set(CMAKE_EXE_LINKER_FLAGS_PROFILE "\${CMAKE_EXE_LINKER_FLAGS_RELEASE}")
set(CMAKE_SHARED_LINKER_FLAGS_PROFILE "\${CMAKE_SHARED_LINKER_FLAGS_RELEASE}")
set(CMAKE_MODULE_LINKER_FLAGS_PROFILE "\${CMAKE_MODULE_LINKER_FLAGS_RELEASE}")

add_executable(\${BINARY_NAME} WIN32
  "flutter_window.cpp"
  "main.cpp"
  "utils.cpp"
  "win32_window.cpp"
  "\${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
  "Runner.rc"
  "runner.exe.manifest"
)

apply_standard_settings(\${BINARY_NAME})
target_compile_definitions(\${BINARY_NAME} PRIVATE "NOMINMAX")
target_link_libraries(\${BINARY_NAME} PRIVATE flutter flutter_wrapper_app)
target_link_libraries(\${BINARY_NAME} PRIVATE "dwmapi.lib")
target_include_directories(\${BINARY_NAME} PRIVATE "\${CMAKE_SOURCE_DIR}")

add_dependencies(\${BINARY_NAME} flutter_assemble)
''';
  }

  // ── windows/runner/runner.exe.manifest ────────────────────────
  // DPI-aware manifest prevents blurry rendering and ensures clean launch.
  String windowsAppManifest() {
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">
  <application xmlns="urn:schemas-microsoft-com:asm.v3">
    <windowsSettings>
      <dpiAwareness xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">PerMonitorV2</dpiAwareness>
    </windowsSettings>
  </application>
</assembly>
''';
  }

  // ── pubspec.yaml ──────────────────────────────────────────────
  String _pubspec() {
    final appName = codegenSnakeCase(project.name);
    final imagePaths = collectImagePaths();
    final assetsSection = imagePaths.isEmpty
        ? ''
        : '''  assets:\n''' +
          imagePaths.map((p) {
            final fileName = p.replaceAll('\\\\', '/').replaceAll('\\', '/').split('/').last;
            return '    - assets/images/$fileName\n';
          }).join();

    final hasGoogleLogin = project.screens
        .any((s) => s.elements.any((e) => e is GoogleLoginElement));
    final firebaseDeps = hasGoogleLogin
        ? '  firebase_core: ^3.8.0\n  firebase_auth: ^5.4.0\n  desktop_webview_auth: ^0.0.8\n'
        : '';

    return '''
name: $appName
description: Built with FlutterForge
publish_to: none
version: 1.0.0+1

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  google_fonts: ^6.2.1
$firebaseDeps
flutter:
  uses-material-design: true
${assetsSection.isEmpty ? '' : assetsSection}''';
  }

  // ── Collect all image paths used in this project ──────────────
  List<String> collectImagePaths() {
    final paths = <String>{};
    for (final screen in project.screens) {
      for (final el in screen.elements) {
        if (el is ImageElement &&
            el.fillType == BgFillType.image &&
            el.imagePath != null &&
            el.imagePath!.isNotEmpty) {
          paths.add(el.imagePath!);
        }
      }
    }
    return paths.toList();
  }

  // ── main.dart ─────────────────────────────────────────────────
  String _mainDart() {
    final hasGoogleLogin = project.screens
        .any((s) => s.elements.any((e) => e is GoogleLoginElement));
    final firebaseImport = hasGoogleLogin
        ? "import 'package:firebase_core/firebase_core.dart';\n"
        : '';
    final firebaseInit = hasGoogleLogin
        ? '  await Firebase.initializeApp();\n'
        : '';
    final asyncMain = hasGoogleLogin ? 'async ' : '';
    return '''
import 'package:flutter/material.dart';
${firebaseImport}import 'app.dart';

void main() ${asyncMain}{
  WidgetsFlutterBinding.ensureInitialized();
${firebaseInit}  runApp(MyApp());
}
''';
  }

  // ── app.dart ──────────────────────────────────────────────────
  String _appDart() {
    final imports = project.screens
        .map((s) => "import 'screens/${codegenSnakeCase(s.name)}_screen.dart';")
        .join('\n');

    final initialRoute = project.screens.isNotEmpty
        ? '/${codegenSnakeCase(project.screens.first.name)}'
        : '/home';

    final routes = project.screens.map((s) {
      final route     = '/${codegenSnakeCase(s.name)}';
      final className = codegenClassName(s.name);
      return "      '$route': (context) => ${className}Screen(),";
    }).join('\n');

    return '''
import 'package:flutter/material.dart';
$imports

class MyApp extends StatelessWidget {
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${project.name}',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      initialRoute: '$initialRoute',
      routes: {
$routes
      },
    );
  }
}
''';
  }

  // ── Screen dart file ──────────────────────────────────────────
  String _screenDart(AppScreen screen) {
    final className = codegenClassName(screen.name);
    final bgHex     = codegenColorToHex(screen.backgroundColor);

    final otherScreenImports = project.screens
        .where((s) => s.id != screen.id)
        .map((s) => "import '${codegenSnakeCase(s.name)}_screen.dart';")
        .join('\n');

    final animatedTexts = screen.elements
        .whereType<TextElement>()
        .where((e) => e.animationType != TextAnimationType.none)
        .toList();

    // Containers have their own StatefulWidget — no shared controllers needed.
    final idToIdx = <String, int>{};
    for (var i = 0; i < animatedTexts.length; i++) {
      idToIdx[animatedTexts[i].id] = i;
    }

    final dw = project.designWidth;
    final dh = project.designHeight;
    // Collect ids of elements that are children of containers (skip at top level)
    final containerChildIds = screen.elements
        .whereType<ContainerElement>()
        .expand((c) => c.childIds)
        .toSet();

    final elements = screen.elements.where((el) => !containerChildIds.contains(el.id)).map((el) {
      if (el is ImageElement)  return generateBgWidget(el, designW: dw, designH: dh);
      if (el is TextElement && idToIdx.containsKey(el.id)) {
        return generateAnimatedTextWidget(el, idToIdx[el.id]!, designW: dw, designH: dh);
      }
      if (el is TextElement)   return generateTextWidget(el, designW: dw, designH: dh);
      if (el is ButtonElement) return generateButtonWidget(el, project, designW: dw, designH: dh);
      if (el is ContainerElement) return generateContainerWidget(el, screen, project, designW: dw, designH: dh);
      if (el is GoogleLoginElement) return generateGoogleLoginWidget(el, project, designW: dw, designH: dh);
      return '';
    }).join('\n');

    final importBlock = otherScreenImports.isNotEmpty
        ? '$otherScreenImports\n'
        : '';

    const ioImport = ''; // images now use Image.asset — no dart:io needed

    final hasAnimGradient = screen.elements.whereType<ImageElement>()
        .any((e) => e.fillType == BgFillType.gradient && e.animateGradient);
    // Animated gradient helper class (no width/height — uses SizedBox.expand inside Positioned.fill)
    const animGradHelper = '''

class _AnimatedGradientBg extends StatefulWidget {
  final List<Color> colors;
  final AlignmentGeometry begin, end;
  const _AnimatedGradientBg({required this.colors, required this.begin, required this.end});
  @override
  State<_AnimatedGradientBg> createState() => _AnimatedGradientBgState();
}
class _AnimatedGradientBgState extends State<_AnimatedGradientBg>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = _ctrl.value;
        final animated = widget.colors.map((c) {
          final hsl = HSLColor.fromColor(c);
          return hsl.withHue((hsl.hue + t * 30) % 360).toColor();
        }).toList();
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: widget.begin, end: widget.end, colors: animated),
          ),
        );
      },
    );
  }
}''';
    final animGradSection = hasAnimGradient ? animGradHelper : '';

    // Collect animation StatefulWidget classes for buttons and containers
    final buttonAnimClasses = screen.elements
        .whereType<ButtonElement>()
        .map((el) => generateButtonAnimationClass(el, project, designW: dw, designH: dh))
        .where((s) => s.isNotEmpty)
        .join('\n');

    final containerAnimClasses = screen.elements
        .whereType<ContainerElement>()
        .map((el) => generateContainerAnimClass(el, screen, project, designW: dw, designH: dh))
        .where((s) => s.isNotEmpty)
        .join('\n');

    final googleLoginClasses = screen.elements
        .whereType<GoogleLoginElement>()
        .map((el) => generateGoogleLoginClass(el, project, screen, designW: dw, designH: dh))
        .join('\n');

    final hasGoogleLogin = screen.elements.any((e) => e is GoogleLoginElement);
    final googleImports = hasGoogleLogin
        ? "import 'package:firebase_auth/firebase_auth.dart';\nimport 'package:desktop_webview_auth/desktop_webview_auth.dart';\nimport 'package:desktop_webview_auth/google.dart';\n"
        : '';

    if (animatedTexts.isEmpty) {
      return '''
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
${ioImport}${googleImports}$importBlock
class ${className}Screen extends StatelessWidget {
  ${className}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF$bgHex),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sw = constraints.maxWidth;
          final sh = constraints.maxHeight;
          return SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
$elements
              ],
            ),
          );
        },
      ),
    );
  }
}
${animGradSection}
$buttonAnimClasses
$containerAnimClasses
$googleLoginClasses
''';
    }

    // StatefulWidget — needed for text AnimationControllers only.
    // Container animations are self-contained in their own StatefulWidgets.
    final ctrlDecls = animatedTexts.asMap().entries
        .map((e) => '  late AnimationController _ctrl' + e.key.toString() + ';')
        .join('\n');

    final ctrlInitParts = <String>[];
    for (var i = 0; i < animatedTexts.length; i++) {
      final el = animatedTexts[i];
      final ms = (el.animationDuration * 1000).round();
      final delayMs = (el.animationDelay * 1000).round();
      final ci = i.toString();
      ctrlInitParts.add(
        '    _ctrl' + ci + ' = AnimationController(\n'
        '      vsync: this,\n'
        '      duration: const Duration(milliseconds: ' + ms.toString() + '),\n'
        '    );\n'
        '    Future.delayed(\n'
        '      Duration(milliseconds: ' + delayMs.toString() + '),\n'
        '      () { if (mounted) _ctrl' + ci + '.forward(); },\n'
        '    );'
      );
    }
    final ctrlInits = ctrlInitParts.join('\n');

    final ctrlDispose = animatedTexts.asMap().entries
        .map((e) => '    _ctrl' + e.key.toString() + '.dispose();')
        .join('\n');


    return '''
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
${ioImport}${googleImports}$importBlock
class ${className}Screen extends StatefulWidget {
  ${className}Screen({super.key});

  @override
  State<${className}Screen> createState() => _${className}ScreenState();
}

class _${className}ScreenState extends State<${className}Screen>
    with TickerProviderStateMixin {
$ctrlDecls

  @override
  void initState() {
    super.initState();
$ctrlInits
  }

  @override
  void dispose() {
$ctrlDispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF$bgHex),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sw = constraints.maxWidth;
          final sh = constraints.maxHeight;
          return SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
$elements
              ],
            ),
          );
        },
      ),
    );
  }
}
$animGradSection
$buttonAnimClasses
$containerAnimClasses
$googleLoginClasses
''';
  }

  // ── Android manifest ──────────────────────────────────────────
  String _androidManifest() => '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="${project.packageName}">
    <application
        android:label="${project.name}"
        android:name="\${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
''';
}