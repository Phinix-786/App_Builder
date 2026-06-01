# ⚡ FlutterForge — Visual Flutter App Builder

> A drag-and-drop desktop tool for designing Flutter apps and exporting them as fully buildable projects — no hand-coding required.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat-square&logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/runs%20on-Windows-0078D6?style=flat-square&logo=windows&logoColor=white)
![Exports](https://img.shields.io/badge/exports-Windows%20%7C%20Android-success?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-blue?style=flat-square)

---

## What is FlutterForge?

FlutterForge is a Flutter desktop app that acts as a visual UI designer. You place elements on a canvas, configure their properties, and FlutterForge generates a complete, compilable Flutter project — including `pubspec.yaml`, per-screen Dart files, `AndroidManifest.xml`, and Windows runner boilerplate. You can build to Windows `.exe` or Android `.apk` directly from the app.

---

## ✨ Features

### Canvas Editor
- **Drag and drop** elements onto a freeform canvas
- **Resize** any element by dragging its handle
- **Multi-screen projects** — add, rename, and switch between screens
- **Zoom** from 0.25× to 3× with toggleable grid overlay
- **Platform preview sizes** — Mobile (390×844), Tablet (768×1024), Windows (fills available area)
- **Responsive output** — all positions and sizes are stored as design-relative fractions, so generated code scales correctly on any screen

### Elements

| Element | Configurable Properties |
|---|---|
| **Text** | Content, font size, color, bold/italic, alignment, 10 entry animations |
| **Button** | Label, background/text color, border radius, font size, bold, 9 entry animations, 3 action types |
| **Image** | Source file (local), fit mode, border radius, opacity |
| **Container** | Background color, border radius, padding, child spacing, alignment, child elements, 9 entry animations |
| **Google Login** | Button text, colors, border radius, Firebase Google Sign-In, success action |

### Animations

All animated elements get their own generated `StatefulWidget` with an `AnimationController` created in `initState` — never inside `build()`.

| Animation | Available on |
|---|---|
| Fade In / Fade Out | Text, Button, Container |
| Slide In Left / Right / Up / Down | Text, Button, Container |
| Pop Up | Text, Button, Container |
| Bounce | Text, Button, Container |
| Zoom In | Text, Button, Container |
| Typewriter | Text only |

Each animation has a configurable **delay** and **duration**.

### Button Actions
- **Navigate** — push to any other screen in the project
- **Custom code** — inject arbitrary Dart into the `onPressed` handler
- **None** — renders a static button

### Google Sign-In
The Google Login element generates a complete Firebase Google Sign-In flow with a browser-based OAuth popup and configurable success action (navigate or custom code). The generated code includes all necessary imports and error handling.

### Build Pipeline

The Compile page runs a full build inside the app with a live log:

1. **Generate** — writes all Dart files, `pubspec.yaml`, manifests
2. **Scaffold** — runs `flutter create` (skipped if already scaffolded)
3. **Sync assets** — copies local images into `assets/images/`
4. **Inject runner files** — patches `windows/runner/main.cpp`, `CMakeLists.txt`, and `.manifest` for Win32 builds
5. **`flutter pub get`**
6. **Firebase patching** — fixes CMake compatibility and C++17 flags in Firebase SDK files
7. **Build** — runs `flutter build windows` or `flutter build apk`

Output path is configurable. Defaults to the system temp directory.

---

## 🏗️ Project Structure

```
lib/
├── main.dart                        # App entry point, Provider setup
├── state/
│   └── app_state.dart               # All editor state (ChangeNotifier), debounced persistence
├── models/
│   ├── base_element.dart            # Abstract CanvasElement, ElementType enum
│   └── models.dart                  # AppProject, AppScreen, serialization
├── elements/
│   ├── text_element.dart            # TextElement + property panel
│   ├── button_element.dart          # ButtonElement + property panel
│   ├── image_element.dart           # ImageElement + property panel
│   ├── container_element.dart       # ContainerElement + property panel + child management
│   ├── google_login_element.dart    # GoogleLoginElement + property panel
│   └── shared_widgets.dart          # Reusable property panel widgets (PropLabel, PropDropdown, etc.)
├── editor/
│   ├── canvas_widget.dart           # Drag, resize, selection, grid, zoom
│   ├── element_panel.dart           # Left sidebar — element palette
│   ├── properties_panel.dart        # Right sidebar — element inspector
│   ├── image_properties.dart        # Image-specific property UI
│   └── screen_editor_page.dart      # Editor shell (canvas + panels)
├── codegen/
│   ├── flutter_code_generator.dart  # Orchestrator — pubspec, main, app, screen files
│   ├── text_codegen.dart            # Text widget + animation class generation
│   ├── button_codegen.dart          # Button widget + animation class generation
│   ├── container_codegen.dart       # Container widget + animation class generation
│   ├── image_codegen.dart           # Image widget generation
│   ├── google_login_codegen.dart    # Google Sign-In widget generation
│   └── codegen_helpers.dart         # Color→hex, snake_case, string escaping
├── pages/
│   ├── landing_page.dart            # Project grid / home
│   ├── create_app_page.dart         # New project wizard (name → location → platform)
│   ├── screen_manager_page.dart     # Add/rename/delete screens
│   └── compile_page.dart            # Build UI with live log output
└── theme/
    └── app_theme.dart               # Dark theme tokens
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter 3.x with the **Windows desktop** target enabled
- Flutter CLI available in PATH (required for the build pipeline)

```bash
flutter config --enable-windows-desktop
```

### Run FlutterForge

```bash
git clone https://github.com/your-username/flutterforge.git
cd flutterforge
flutter pub get
flutter run -d windows
```

### Create your first app

1. Click **+ New App** on the landing page
2. Enter an app name and choose an output folder and target platform
3. Drop elements onto the canvas from the left panel
4. Configure properties in the right panel
5. Add more screens via the screen manager
6. Go to **Compile** and click **Build**

---

## 📋 Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `shared_preferences` | Project persistence (debounced) |
| `path` / `path_provider` | File path resolution |
| `file_picker` | Output folder picker |
| `google_fonts` | UI typography (Space Grotesk, Inter) |
| `uuid` | Element and project IDs |

---

## 🗂️ Generated Project Format

Each exported project contains:

```
your_app_name/
├── pubspec.yaml                          # With all required dependencies
├── lib/
│   ├── main.dart
│   ├── app.dart                          # MaterialApp + routing
│   └── screens/
│       ├── screen_1_screen.dart          # One file per screen
│       └── screen_2_screen.dart
├── assets/
│   └── images/                           # Copied from your design
└── android/
    └── app/src/main/
        └── AndroidManifest.xml
```

For Windows targets, `windows/runner/main.cpp` and `CMakeLists.txt` are also injected.

All widget positions use responsive fractional coordinates:

```dart
// Example generated output
Positioned(
  left:   sw * 0.062500,   // 80px on a 1280px design canvas
  top:    sh * 0.125000,
  width:  sw * 0.250000,
  height: sh * 0.062500,
  child: ...,
)
```

where `sw` and `sh` are the runtime screen width and height from a `LayoutBuilder`.

---

## 🛠️ Extending FlutterForge

**Add a new element type:**
1. Create `lib/elements/your_element.dart` extending `CanvasElement`
2. Add a case to `ElementType` in `base_element.dart`
3. Add deserialization to `AppScreen.fromJson` in `models.dart`
4. Create `lib/codegen/your_codegen.dart`
5. Wire it into `FlutterCodeGenerator._screenDart()`
6. Add it to the element panel in `element_panel.dart`

**Add a new animation:**
Add the variant to the relevant `AnimationType` enum and handle it in the matching `codegen` file.

---

## 🤝 Contributing

1. Fork the repository
2. Create a branch: `git checkout -b feature/my-feature`
3. Commit: `git commit -m 'Add my feature'`
4. Push: `git push origin feature/my-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

---

<div align="center">
  Design visually · Generate cleanly · Build instantly.
</div>
