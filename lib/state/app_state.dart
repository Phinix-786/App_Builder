import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;
import '../models/models.dart';
import '../elements/image_element.dart';
import '../elements/container_element.dart';
import '../elements/google_login_element.dart';

class AppState extends ChangeNotifier {
  // ── Project list ─────────────────────────────────────────────
  List<AppProject> projects = [];

  // ── Active project / screen ──────────────────────────────────
  AppProject? activeProject;
  AppScreen? activeScreen;
  CanvasElement? selectedElement;

  // ── Editor state ─────────────────────────────────────────────
  double canvasScale = 1.0;
  bool showGrid = true;

  // ── Internals ─────────────────────────────────────────────────
  bool _disposed = false;
  SharedPreferences? _prefs;          // cached — no repeated getInstance()
  Timer? _saveDebounce;               // debounce saves so rapid edits = 1 write

  AppState() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString('projects');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List;
        projects = list.map((j) => AppProject.fromJson(j)).toList();
      } catch (_) {}
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _saveDebounce?.cancel();
    super.dispose();
  }

  // ── Persistence ───────────────────────────────────────────────
  /// Debounced save — coalesces rapid edits into one disk write after 600 ms.
  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 600), _flushSave);
  }

  Future<void> _flushSave() async {
    if (_disposed || _prefs == null) return;
    final payload = jsonEncode(projects.map((p) => p.toJson()).toList());
    await _prefs!.setString('projects', payload);
  }

  /// Immediate notify + schedule a save. UI updates instantly; disk write is
  /// debounced so switching tabs 5× only writes once.
  void _commit({bool save = true}) {
    if (_disposed) return;
    notifyListeners();           // synchronous — instant UI update
    if (save) _scheduleSave();
  }

  // ── Project CRUD ─────────────────────────────────────────────
  void createProject(String name, {String? outputPath, String platform = 'windows'}) {
    final p = AppProject(name: name, outputPath: outputPath, platform: platform);
    p.screens.add(AppScreen(name: 'Screen 1'));
    projects.add(p);
    _commit();
  }

  /// Returns the resolved project directory for [project].
  /// If outputPath is set, uses that; otherwise returns null (temp — unknown until build).
  String? getProjectDir(AppProject project) {
    if (project.outputPath == null || project.outputPath!.isEmpty) return null;
    final projectName = project.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '_');
    return p.join(project.outputPath!, projectName);
  }

  /// Ensures assets/images dir exists inside the project folder.
  /// Returns the path to the assets/images dir, or null if outputPath not set.
  Future<String?> ensureAssetsDir(AppProject project) async {
    final dir = getProjectDir(project);
    if (dir == null) return null;
    final assetsDir = Directory(p.join(dir, 'assets', 'images'));
    await assetsDir.create(recursive: true);
    return assetsDir.path;
  }

  void deleteProject(String id) {
    projects.removeWhere((p) => p.id == id);
    if (activeProject?.id == id) {
      activeProject = null;
      activeScreen = null;
      selectedElement = null;
    }
    _commit();
  }

  void openProject(AppProject project) {
    activeProject = project;
    activeScreen = project.screens.isNotEmpty ? project.screens.first : null;
    selectedElement = null;
    _commit(save: false);        // opening a project doesn't change data
  }

  void updateProjectOutputPath(String projectId, String? path) {
    final idx = projects.indexWhere((p) => p.id == projectId);
    if (idx == -1) return;
    projects[idx] = projects[idx].copyWith(outputPath: path);
    if (activeProject?.id == projectId) activeProject = projects[idx];
    _commit();
  }

  /// Called by canvas_widget when the Windows canvas resolves its real size.
  void updateDesignCanvasSize(double width, double height) {
    if (activeProject == null) return;
    if (activeProject!.designWidth == width && activeProject!.designHeight == height) return;
    final idx = projects.indexWhere((p) => p.id == activeProject!.id);
    if (idx == -1) return;
    projects[idx] = projects[idx].copyWith(designWidth: width, designHeight: height);
    activeProject = projects[idx];
    _commit();
  }

  // ── Screen CRUD ───────────────────────────────────────────────
  void addScreen(String name) {
    if (activeProject == null) return;
    final s = AppScreen(name: name);
    activeProject!.screens.add(s);
    activeScreen = s;
    _commit();
  }

  void deleteScreen(String id) {
    if (activeProject == null) return;
    activeProject!.screens.removeWhere((s) => s.id == id);
    if (activeScreen?.id == id) {
      activeScreen = activeProject!.screens.isNotEmpty
          ? activeProject!.screens.first
          : null;
      selectedElement = null;
    }
    _commit();
  }

  void renameScreen(String id, String newName) {
    if (activeProject == null) return;
    final idx = activeProject!.screens.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    final s = activeProject!.screens[idx];
    activeProject!.screens[idx] = s.copyWith(name: newName);
    if (activeScreen?.id == id) activeScreen = activeProject!.screens[idx];
    _commit();
  }

  void selectScreen(AppScreen screen) {
    activeScreen = screen;
    selectedElement = null;
    _commit(save: false);
  }

  void updateScreenBackground(ImageElement updated) {
    if (activeScreen == null) return;
    final idx = activeScreen!.elements.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    activeScreen!.elements[idx] = updated;
    if (selectedElement?.id == updated.id) selectedElement = updated;
    _commit();
  }

  // ── Element CRUD ──────────────────────────────────────────────
  void addElement(CanvasElement el) {
    activeScreen?.elements.add(el);
    selectedElement = el;
    _commit();
  }

  void updateElement(CanvasElement updated) {
    if (activeScreen == null) return;
    final idx = activeScreen!.elements.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    activeScreen!.elements[idx] = updated;
    if (selectedElement?.id == updated.id) selectedElement = updated;
    _commit();
  }

  void deleteElement(String id) {
    // Remove from any container's childIds first
    if (activeScreen != null) {
      for (final el in activeScreen!.elements) {
        if (el is ContainerElement && el.childIds.contains(id)) {
          el.childIds.remove(id);
        }
      }
    }
    activeScreen?.elements.removeWhere((e) => e.id == id);
    if (selectedElement?.id == id) selectedElement = null;
    _commit();
  }

  void selectElement(CanvasElement? el) {
    if (selectedElement != null && activeScreen != null) {
      final idx = activeScreen!.elements
          .indexWhere((e) => e.id == selectedElement!.id);
      if (idx != -1) activeScreen!.elements[idx].isSelected = false;
    }
    selectedElement = el;
    if (el != null && activeScreen != null) {
      final idx = activeScreen!.elements.indexWhere((e) => e.id == el.id);
      if (idx != -1) activeScreen!.elements[idx].isSelected = true;
    }
    _commit(save: false);        // selection is in-memory only
  }

  void moveElement(String id, double dx, double dy) {
    if (activeScreen == null) return;
    final idx = activeScreen!.elements.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final el = activeScreen!.elements[idx];
    el.x += dx;
    el.y += dy;
    _commit(save: false);        // save triggered by onPanEnd → saveNow()
  }

  void resizeElement(String id, double w, double h) {
    if (activeScreen == null) return;
    final idx = activeScreen!.elements.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final el = activeScreen!.elements[idx];
    // If it's a container, don't let the user shrink below children's total size
    if (el is ContainerElement) {
      final minSize = _containerMinSize(el);
      el.width = w.clamp(minSize.width, 2000);
      el.height = h.clamp(minSize.height, 2000);
    } else {
      el.width = w.clamp(40, 2000);
      el.height = h.clamp(20, 2000);
    }
    _commit(save: false);
  }

  // Calculate the minimum size a container needs to hold all its children
  Size _containerMinSize(ContainerElement container) {
    if (activeScreen == null || container.childIds.isEmpty) {
      return const Size(80, 60);
    }
    final children = container.childIds
        .map((id) => activeScreen!.elements.firstWhere((e) => e.id == id, orElse: () => throw StateError('')))
        .toList();
    double maxW = 0;
    double totalH = 0;
    for (final c in children) {
      if (c.width > maxW) maxW = c.width;
      totalH += c.height;
    }
    totalH += container.childSpacing * (children.length - 1);
    final pad = container.padding * 2;
    return Size((maxW + pad + 24).clamp(80, 2000), (totalH + pad + 24).clamp(60, 2000));
  }

  // Auto-expand container to fit a newly added child
  void expandContainerForChild(String containerId, CanvasElement child) {
    if (activeScreen == null) return;
    final idx = activeScreen!.elements.indexWhere((e) => e.id == containerId);
    if (idx == -1) return;
    final container = activeScreen!.elements[idx] as ContainerElement;
    final minSize = _containerMinSize(container);
    if (container.width < minSize.width || container.height < minSize.height) {
      container.width = container.width < minSize.width ? minSize.width : container.width;
      container.height = container.height < minSize.height ? minSize.height : container.height;
      _commit();
    }
  }

  // ── Canvas ────────────────────────────────────────────────────
  void setCanvasScale(double s) {
    canvasScale = s.clamp(0.25, 3.0);
    _commit(save: false);
  }

  void toggleGrid() {
    showGrid = !showGrid;
    _commit(save: false);
  }

  void saveNow() {
    _saveDebounce?.cancel();
    _flushSave();
  }
}