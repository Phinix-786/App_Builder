// ─────────────────────────────────────────────────────────────
//  Base element — CanvasElement abstract class and ElementType.
//  This file has NO imports from other element files so that
//  text_element.dart and button_element.dart can safely import
//  it without creating a circular dependency.
// ─────────────────────────────────────────────────────────────
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

enum ElementType { text, button, image, container, input, googleLogin }

abstract class CanvasElement {
  final String id;
  ElementType get type;
  double x, y, width, height;
  bool isSelected;

  CanvasElement({
    String? id,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.isSelected = false,
  }) : id = id ?? _uuid.v4();

  CanvasElement copyWith();
  Map<String, dynamic> toJson();
}