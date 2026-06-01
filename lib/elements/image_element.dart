// ─────────────────────────────────────────────────────────────
//  ImageElement — background element supporting:
//    • solid colour
//    • gradient (up/down/left/right, optional animation)
//    • custom image (asset/file path)
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../models/base_element.dart';

enum BgFillType { solid, gradient, image }
enum GradientDirection { toRight, toLeft, toDown, toUp }

class ImageElement extends CanvasElement {
  @override
  ElementType get type => ElementType.image;

  BgFillType fillType;

  // Solid
  Color solidColor;

  // Gradient
  List<Color> gradientColors;
  GradientDirection gradientDirection;
  bool animateGradient;

  // Image
  String? imagePath; // absolute file path chosen by user

  // Fill screen
  bool fillScreen;

  ImageElement({
    super.id,
    super.x = 0,
    super.y = 0,
    required super.width,
    required super.height,
    this.fillType = BgFillType.solid,
    this.solidColor = const Color(0xFF1A1A2E),
    List<Color>? gradientColors,
    this.gradientDirection = GradientDirection.toDown,
    this.animateGradient = false,
    this.imagePath,
    this.fillScreen = false,
  }) : gradientColors =
            gradientColors ?? [const Color(0xFF1A1A2E), const Color(0xFF16213E)];

  @override
  ImageElement copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    BgFillType? fillType,
    Color? solidColor,
    List<Color>? gradientColors,
    GradientDirection? gradientDirection,
    bool? animateGradient,
    String? imagePath,
    bool clearImage = false,
    bool? fillScreen,
  }) {
    // When clearing an image, fall back to solid unless a specific fillType given
    final resolvedFill = clearImage
        ? (fillType ?? BgFillType.solid)
        : (fillType ?? this.fillType);

    return ImageElement(
      id: id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      fillType: resolvedFill,
      solidColor: solidColor ?? this.solidColor,
      gradientColors: gradientColors ?? this.gradientColors,
      gradientDirection: gradientDirection ?? this.gradientDirection,
      animateGradient: animateGradient ?? this.animateGradient,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      fillScreen: fillScreen ?? this.fillScreen,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'type': 'image',
        'id': id,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'fillType': fillType.name,
        'solidColor': solidColor.toARGB32(),
        'gradientColors': gradientColors.map((c) => c.toARGB32()).toList(),
        'gradientDirection': gradientDirection.name,
        'animateGradient': animateGradient,
        'imagePath': imagePath,
        'fillScreen': fillScreen,
      };

  factory ImageElement.fromJson(Map<String, dynamic> j) => ImageElement(
        id: j['id'],
        x: (j['x'] as num).toDouble(),
        y: (j['y'] as num).toDouble(),
        width: (j['width'] as num).toDouble(),
        height: (j['height'] as num).toDouble(),
        fillType: BgFillType.values.firstWhere(
            (e) => e.name == j['fillType'],
            orElse: () => BgFillType.solid),
        solidColor: Color(j['solidColor']),
        gradientColors: (j['gradientColors'] as List)
            .map((c) => Color(c as int))
            .toList(),
        gradientDirection: GradientDirection.values.firstWhere(
            (e) => e.name == j['gradientDirection'],
            orElse: () => GradientDirection.toDown),
        animateGradient: j['animateGradient'] ?? false,
        imagePath: j['imagePath'],
        fillScreen: j['fillScreen'] ?? false,
      );
}
