// ─────────────────────────────────────────────────────────────
//  Image / Background Codegen
//  Generates the Dart widget string for ImageElement.
// ─────────────────────────────────────────────────────────────
import '../elements/image_element.dart';
import 'codegen_helpers.dart';

String generateBgWidget(ImageElement el, {double designW = 1280, double designH = 800}) {
  switch (el.fillType) {
    case BgFillType.image:
      return _imageWidget(el, designW, designH);
    case BgFillType.gradient:
      return el.animateGradient
          ? _animatedGradientWidget(el, designW, designH)
          : _staticGradientWidget(el, designW, designH);
    case BgFillType.solid:
      return _solidWidget(el, designW, designH);
  }
}

// ── Fill screen helper ────────────────────────────────────────────
/// Wraps [inner] in either Positioned.fill (fillScreen) or a
/// Positioned at x/y with explicit width/height.
String _positioned(ImageElement el, String inner, double designW, double designH) {
  if (el.fillScreen) {
    return '''
          Positioned.fill(
            child: $inner,
          ),''';
  }
  return '''
          Positioned(
            left: sw * ${(el.x / designW).toStringAsFixed(6)},
            top: sh * ${(el.y / designH).toStringAsFixed(6)},
            width: sw * ${(el.width / designW).toStringAsFixed(6)},
            height: sh * ${(el.height / designH).toStringAsFixed(6)},
            child: $inner,
          ),''';
}

// ── Solid ─────────────────────────────────────────────────────────
String _solidWidget(ImageElement el, double designW, double designH) {
  final hex = codegenColorToHex(el.solidColor);
  final inner = 'Container(color: const Color(0xFF$hex))';
  return _positioned(el, inner, designW, designH);
}

// ── Static gradient ───────────────────────────────────────────────
String _staticGradientWidget(ImageElement el, double designW, double designH) {
  final colors = el.gradientColors
      .map((c) => 'const Color(0xFF${codegenColorToHex(c)})')
      .join(', ');
  final align = _directionAligns(el.gradientDirection);

  final inner = '''Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: ${align[0]},
                  end: ${align[1]},
                  colors: [$colors],
                ),
              ),
            )''';
  return _positioned(el, inner, designW, designH);
}

// ── Animated gradient ─────────────────────────────────────────────
String _animatedGradientWidget(ImageElement el, double designW, double designH) {
  final colors = el.gradientColors
      .map((c) => 'const Color(0xFF${codegenColorToHex(c)})')
      .join(', ');
  final align = _directionAligns(el.gradientDirection);

  final inner = '''_AnimatedGradientBg(
              colors: const [$colors],
              begin: ${align[0]},
              end: ${align[1]},
            )''';
  return _positioned(el, inner, designW, designH);
}

// ── Image ─────────────────────────────────────────────────────────
String _imageWidget(ImageElement el, double designW, double designH) {
  if (el.imagePath == null || el.imagePath!.isEmpty) {
    return _solidWidget(el, designW, designH);
  }
  // Use just the filename — build system copies it to assets/images/
  final fileName = codegenEscapeString(
      el.imagePath!.replaceAll('\\\\', '/').replaceAll('\\', '/').split('/').last);
  final inner = '''Image.asset(
              'assets/images/$fileName',
              fit: BoxFit.cover,
            )''';
  return _positioned(el, inner, designW, designH);
}

// ── Direction helper ──────────────────────────────────────────────
List<String> _directionAligns(GradientDirection dir) {
  switch (dir) {
    case GradientDirection.toRight:
      return ['Alignment.centerLeft', 'Alignment.centerRight'];
    case GradientDirection.toLeft:
      return ['Alignment.centerRight', 'Alignment.centerLeft'];
    case GradientDirection.toUp:
      return ['Alignment.bottomCenter', 'Alignment.topCenter'];
    case GradientDirection.toDown:
      return ['Alignment.topCenter', 'Alignment.bottomCenter'];
  }
}
