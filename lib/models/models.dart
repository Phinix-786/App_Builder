// ─────────────────────────────────────────────────────────────
//  Core models — screen and project.
//  CanvasElement / ElementType live in base_element.dart.
//  TextElement / ButtonElement live in elements/.
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'base_element.dart';
import '../elements/text_element.dart';
import '../elements/button_element.dart';
import '../elements/image_element.dart';
import '../elements/container_element.dart';
import '../elements/google_login_element.dart';

export 'base_element.dart';
export '../elements/text_element.dart';
export '../elements/button_element.dart';
export '../elements/image_element.dart';
export '../elements/container_element.dart';
export '../elements/google_login_element.dart';

const _uuid = Uuid();

// ── Target platform ────────────────────────────────────────────────
enum TargetPlatform2 { windows, android }

// ── App screen ─────────────────────────────────────────────────────
class AppScreen {
  final String id;
  String name;
  Color backgroundColor;
  List<CanvasElement> elements;

  AppScreen({
    String? id,
    required this.name,
    this.backgroundColor = const Color(0xFF1A1A2E),
    List<CanvasElement>? elements,
  })  : id = id ?? _uuid.v4(),
        elements = elements ?? [];

  AppScreen copyWith({
    String? name,
    Color? backgroundColor,
    List<CanvasElement>? elements,
  }) => AppScreen(
        id: id,
        name: name ?? this.name,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        elements: elements ?? this.elements,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'backgroundColor': backgroundColor.toARGB32(),
        'elements': elements.map((e) => e.toJson()).toList(),
      };

  factory AppScreen.fromJson(Map<String, dynamic> j) {
    final els = (j['elements'] as List).map<CanvasElement>((e) {
      if (e['type'] == 'text')   return TextElement.fromJson(e);
      if (e['type'] == 'button') return ButtonElement.fromJson(e);
      if (e['type'] == 'image')  return ImageElement.fromJson(e);
      if (e['type'] == 'container') return ContainerElement.fromJson(e);
      if (e['type'] == 'googleLogin') return GoogleLoginElement.fromJson(e);
      throw Exception('Unknown element type: ${e['type']}');
    }).toList();
    return AppScreen(
      id: j['id'],
      name: j['name'],
      backgroundColor: Color(j['backgroundColor']),
      elements: els,
    );
  }
}

// ── App project ────────────────────────────────────────────────────
class AppProject {
  final String id;
  String name;
  String packageName;
  String platform; // 'windows' | 'mobile' | 'tablet'
  List<AppScreen> screens;
  DateTime createdAt;
  DateTime updatedAt;
  String? outputPath;
  // Design-time canvas size so codegen emits responsive fractional positions
  double designWidth;
  double designHeight;

  AppProject({
    String? id,
    required this.name,
    String? packageName,
    this.platform = 'windows',
    List<AppScreen>? screens,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.outputPath,
    this.designWidth = 1280,
    this.designHeight = 800,
  })  : id = id ?? _uuid.v4(),
        packageName = packageName ??
            'com.flutterforge.${name.toLowerCase().replaceAll(' ', '_')}',
        screens = screens ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  AppProject copyWith({
    String? platform,
    String? name,
    String? packageName,
    List<AppScreen>? screens,
    String? outputPath,
    double? designWidth,
    double? designHeight,
  }) => AppProject(
        id: id,
        name: name ?? this.name,
        packageName: packageName ?? this.packageName,
        platform: platform ?? this.platform,
        screens: screens ?? this.screens,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        outputPath: outputPath ?? this.outputPath,
        designWidth: designWidth ?? this.designWidth,
        designHeight: designHeight ?? this.designHeight,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'packageName': packageName,
        'platform': platform,
        'screens': screens.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'outputPath': outputPath,
        'designWidth': designWidth,
        'designHeight': designHeight,
      };

  factory AppProject.fromJson(Map<String, dynamic> j) => AppProject(
        id: j['id'],
        name: j['name'],
        packageName: j['packageName'],
        platform: j['platform'] ?? 'windows',
        screens: (j['screens'] as List)
            .map((s) => AppScreen.fromJson(s))
            .toList(),
        createdAt: DateTime.parse(j['createdAt']),
        updatedAt: DateTime.parse(j['updatedAt']),
        outputPath: j['outputPath'],
        designWidth: (j['designWidth'] as num?)?.toDouble() ?? 1280,
        designHeight: (j['designHeight'] as num?)?.toDouble() ?? 800,
      );
}