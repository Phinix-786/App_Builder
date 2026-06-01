// ─────────────────────────────────────────────────────────────
//  Text Codegen — generates the Dart widget code string for
//  TextElement, including all animation types.
//  Used by FlutterCodeGenerator; not a Flutter widget itself.
// ─────────────────────────────────────────────────────────────
import '../elements/text_element.dart';
import 'codegen_helpers.dart';

// ── Static text widget (no animation) ─────────────────────────────
String generateTextWidget(TextElement el, {double designW = 1280, double designH = 800}) {
  final colorHex   = codegenColorToHex(el.color);
  final fontWeight = el.isBold    ? 'FontWeight.bold'          : 'FontWeight.normal';
  final fontStyle  = el.isItalic  ? 'FontStyle.italic'         : 'FontStyle.normal';
  final decoration = el.isUnderline ? 'TextDecoration.underline' : 'TextDecoration.none';
  final textAlign  = codegenTextAlignDart(el.textAlign);
  final content    = codegenEscapeString(el.content);
  final font       = codegenFontMethodName(el.fontFamily);

  return '''
          Positioned(
            left: sw * ${(el.x / designW).toStringAsFixed(6)},
            top: sh * ${(el.y / designH).toStringAsFixed(6)},
            width: sw * ${(el.width / designW).toStringAsFixed(6)},
            height: sh * ${(el.height / designH).toStringAsFixed(6)},
            child: Text(
              '$content',
              textAlign: $textAlign,
              style: GoogleFonts.$font(
                color: const Color(0xFF$colorHex),
                fontSize: sw * ${(el.fontSize / designW).toStringAsFixed(6)},
                fontWeight: $fontWeight,
                fontStyle: $fontStyle,
                decoration: $decoration,
              ),
            ),
          ),''';
}

// ── Animated text widget ───────────────────────────────────────────
// ctrlIdx refers to the AnimationController index (_ctrl0, _ctrl1 …)
// declared in the generated StatefulWidget screen.
String generateAnimatedTextWidget(TextElement el, int ctrlIdx, {double designW = 1280, double designH = 800}) {
  final colorHex   = codegenColorToHex(el.color);
  final fontWeight = el.isBold    ? 'FontWeight.bold'          : 'FontWeight.normal';
  final fontStyle  = el.isItalic  ? 'FontStyle.italic'         : 'FontStyle.normal';
  final decoration = el.isUnderline ? 'TextDecoration.underline' : 'TextDecoration.none';
  final textAlign  = codegenTextAlignDart(el.textAlign);
  final content    = codegenEscapeString(el.content);
  final ctrl       = '_ctrl$ctrlIdx';
  final font       = codegenFontMethodName(el.fontFamily);

  final textWidget = '''Text(
              '$content',
              textAlign: $textAlign,
              style: GoogleFonts.$font(
                color: const Color(0xFF$colorHex),
                fontSize: sw * ${(el.fontSize / designW).toStringAsFixed(6)},
                fontWeight: $fontWeight,
                fontStyle: $fontStyle,
                decoration: $decoration,
              ),
            )''';

  final wrappedChild = _wrapWithAnimation(
    el, ctrl, textWidget, content, textAlign, colorHex, font,
    fontWeight, fontStyle, decoration,
    designW: designW,
  );

  return '''
          Positioned(
            left: sw * ${(el.x / designW).toStringAsFixed(6)},
            top: sh * ${(el.y / designH).toStringAsFixed(6)},
            width: sw * ${(el.width / designW).toStringAsFixed(6)},
            height: sh * ${(el.height / designH).toStringAsFixed(6)},
            child: $wrappedChild,
          ),''';
}

// ── Animation wrapper ──────────────────────────────────────────────
String _wrapWithAnimation(
  TextElement el,
  String ctrl,
  String textWidget,
  String content,
  String textAlign,
  String colorHex,
  String font,
  String fontWeight,
  String fontStyle,
  String decoration, {
  double designW = 1280,
}) {
  switch (el.animationType) {
    case TextAnimationType.fadeIn:
      return '''FadeTransition(
              opacity: CurvedAnimation(parent: $ctrl, curve: Curves.easeIn),
              child: $textWidget,
            )''';

    case TextAnimationType.fadeOut:
      return '''FadeTransition(
              opacity: Tween<double>(begin: 1.0, end: 0.0).animate(
                  CurvedAnimation(parent: $ctrl, curve: Curves.easeOut)),
              child: $textWidget,
            )''';

    case TextAnimationType.slideInLeft:
      return '''SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(-1.0, 0.0), end: Offset.zero,
              ).animate(CurvedAnimation(parent: $ctrl, curve: Curves.easeOut)),
              child: $textWidget,
            )''';

    case TextAnimationType.slideInRight:
      return '''SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0), end: Offset.zero,
              ).animate(CurvedAnimation(parent: $ctrl, curve: Curves.easeOut)),
              child: $textWidget,
            )''';

    case TextAnimationType.slideInUp:
      return '''SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 1.0), end: Offset.zero,
              ).animate(CurvedAnimation(parent: $ctrl, curve: Curves.easeOut)),
              child: $textWidget,
            )''';

    case TextAnimationType.slideInDown:
      return '''SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, -1.0), end: Offset.zero,
              ).animate(CurvedAnimation(parent: $ctrl, curve: Curves.easeOut)),
              child: $textWidget,
            )''';

    case TextAnimationType.popUp:
      return '''ScaleTransition(
              scale: CurvedAnimation(parent: $ctrl, curve: Curves.elasticOut),
              child: $textWidget,
            )''';

    case TextAnimationType.zoomIn:
      return '''ScaleTransition(
              scale: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(parent: $ctrl, curve: Curves.easeOut)),
              child: FadeTransition(
                opacity: CurvedAnimation(parent: $ctrl, curve: Curves.easeIn),
                child: $textWidget,
              ),
            )''';

    case TextAnimationType.bounce:
      return '''AnimatedBuilder(
              animation: $ctrl,
              builder: (context, child) {
                final t = $ctrl.value;
                final bounce = (t < 0.5)
                    ? 4 * t * t * t
                    : 1 - (-2 * t + 2) * (-2 * t + 2) * (-2 * t + 2) / 2;
                return Transform.translate(
                  offset: Offset(0, -30 * (1 - bounce)),
                  child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                );
              },
              child: $textWidget,
            )''';

    case TextAnimationType.typewriter:
      return '''AnimatedBuilder(
              animation: $ctrl,
              builder: (context, _) {
                final fullText = '$content';
                final charCount = ($ctrl.value * fullText.length).round().clamp(0, fullText.length);
                return Text(
                  fullText.substring(0, charCount),
                  textAlign: $textAlign,
                  style: GoogleFonts.$font(
                    color: const Color(0xFF$colorHex),
                    fontSize: sw * ${(el.fontSize / designW).toStringAsFixed(6)},
                    fontWeight: $fontWeight,
                    fontStyle: $fontStyle,
                    decoration: $decoration,
                  ),
                );
              },
            )''';

    default:
      return textWidget;
  }
}