// ─────────────────────────────────────────────────────────────
//  Container Codegen — generates Dart widget code for
//  ContainerElement, including children stacked vertically.
//  Animated containers get their own StatefulWidget (same as
//  buttons) for butter-smooth 60fps independent animation.
// ─────────────────────────────────────────────────────────────
import '../elements/container_element.dart';
import '../models/models.dart';
import 'codegen_helpers.dart';
import 'text_codegen.dart';
import 'button_codegen.dart';

// ── Public entry point ─────────────────────────────────────────────
// Called by the screen codegen. Animated containers reference their
// own private StatefulWidget class; non-animated ones inline directly.
String generateContainerWidget(
  ContainerElement el,
  AppScreen screen,
  AppProject project, {
  double designW = 1280,
  double designH = 800,
  int ctrlIdx = -1, // unused — kept for API compat
}) {
  final hasAnim = el.animationType != ContainerAnimationType.none;
  final cwFrac  = (el.width / designW).toStringAsFixed(6);
  final className = '_AnimCtr_' + el.id.replaceAll('-', '_');

  // Pass sw/sh from LayoutBuilder so animated widget uses same coordinate system
  final child = hasAnim
      ? '$className(sw: sw, sh: sh)'
      : _buildContainerInner(el, screen, project, designW: designW, designH: designH);

  return '''
          Positioned(
            left: sw * ${(el.x / designW).toStringAsFixed(6)},
            top: sh * ${(el.y / designH).toStringAsFixed(6)},
            width: sw * $cwFrac,
            child: $child,
          ),''';
}

// ── Animated container class (emitted at bottom of screen file) ────
// Returns empty string when animationType == none.
String generateContainerAnimClass(
  ContainerElement el,
  AppScreen screen,
  AppProject project, {
  double designW = 1280,
  double designH = 800,
}) {
  if (el.animationType == ContainerAnimationType.none) return '';

  final className  = '_AnimCtr_' + el.id.replaceAll('-', '_');
  final durationMs = (el.animationDuration * 1000).round().toString();
  final delayMs    = (el.animationDelay    * 1000).round().toString();
  final innerCode  = _buildContainerInner(el, screen, project,
      designW: designW, designH: designH);

  // Pre-build animation objects per animation type — created once in initState,
  // never inside build(). This matches how the login screen does it and is what
  // allows Flutter to composite on the raster thread with zero UI-thread cost.
  final String animFields;
  final String animInits;
  switch (el.animationType) {
    case ContainerAnimationType.fadeIn:
      animFields = 'late final Animation<double> _anim;';
      animInits  = '_anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);';
      break;
    case ContainerAnimationType.fadeOut:
      animFields = 'late final Animation<double> _anim;';
      animInits  = '_anim = Tween<double>(begin:1.0,end:0.0).animate(CurvedAnimation(parent:_ctrl,curve:Curves.easeInOut));';
      break;
    case ContainerAnimationType.slideInLeft:
      animFields = 'late final Animation<Offset> _anim;';
      animInits  = '_anim = Tween<Offset>(begin:const Offset(-1,0),end:Offset.zero).animate(CurvedAnimation(parent:_ctrl,curve:Curves.easeOutCubic));';
      break;
    case ContainerAnimationType.slideInRight:
      animFields = 'late final Animation<Offset> _anim;';
      animInits  = '_anim = Tween<Offset>(begin:const Offset(1,0),end:Offset.zero).animate(CurvedAnimation(parent:_ctrl,curve:Curves.easeOutCubic));';
      break;
    case ContainerAnimationType.slideInUp:
      animFields = 'late final Animation<Offset> _anim;';
      animInits  = '_anim = Tween<Offset>(begin:const Offset(0,1),end:Offset.zero).animate(CurvedAnimation(parent:_ctrl,curve:Curves.easeOutCubic));';
      break;
    case ContainerAnimationType.slideInDown:
      animFields = 'late final Animation<Offset> _anim;';
      animInits  = '_anim = Tween<Offset>(begin:const Offset(0,-1),end:Offset.zero).animate(CurvedAnimation(parent:_ctrl,curve:Curves.easeOutCubic));';
      break;
    case ContainerAnimationType.popUp:
      animFields = 'late final Animation<double> _scale; late final Animation<double> _fade;';
      animInits  = '_scale = CurvedAnimation(parent:_ctrl,curve:Curves.elasticOut); _fade = CurvedAnimation(parent:_ctrl,curve:Curves.easeIn);';
      break;
    case ContainerAnimationType.zoomIn:
      animFields = 'late final Animation<double> _fade; late final Animation<double> _scale;';
      animInits  = '_fade = CurvedAnimation(parent:_ctrl,curve:Curves.easeIn); _scale = Tween<double>(begin:0.5,end:1.0).animate(CurvedAnimation(parent:_ctrl,curve:Curves.easeOutCubic));';
      break;
    case ContainerAnimationType.bounce:
      animFields = 'late final Animation<Offset> _anim; late final Animation<double> _fade;';
      animInits  = '_anim = Tween<Offset>(begin:const Offset(0,-0.04),end:Offset.zero).animate(CurvedAnimation(parent:_ctrl,curve:Curves.elasticOut)); _fade = CurvedAnimation(parent:_ctrl,curve:Curves.easeIn);';
      break;
    case ContainerAnimationType.none:
      animFields = '';
      animInits  = '';
  }

  // Transition widget using the pre-built animation fields
  final String transitionWidget;
  switch (el.animationType) {
    case ContainerAnimationType.fadeIn:
    case ContainerAnimationType.fadeOut:
      transitionWidget = 'FadeTransition(opacity: _anim, child: _inner())';
      break;
    case ContainerAnimationType.slideInLeft:
    case ContainerAnimationType.slideInRight:
    case ContainerAnimationType.slideInUp:
    case ContainerAnimationType.slideInDown:
      transitionWidget = 'SlideTransition(position: _anim, child: ClipRect(child: _inner()))';
      break;
    case ContainerAnimationType.popUp:
      transitionWidget = 'ScaleTransition(scale: _scale, child: FadeTransition(opacity: _fade, child: _inner()))';
      break;
    case ContainerAnimationType.zoomIn:
      transitionWidget = 'FadeTransition(opacity: _fade, child: ScaleTransition(scale: _scale, child: _inner()))';
      break;
    case ContainerAnimationType.bounce:
      transitionWidget = 'SlideTransition(position: _anim, child: FadeTransition(opacity: _fade, child: _inner()))';
      break;
    case ContainerAnimationType.none:
      transitionWidget = '_inner()';
  }

  return '''

class $className extends StatefulWidget {
  final double sw, sh;
  const $className({super.key, required this.sw, required this.sh});
  @override
  State<$className> createState() => _${className}State();
}

class _${className}State extends State<$className>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  // Animation objects built once in initState — never recreated inside build().
  // This is what makes transitions run on the GPU raster thread at full fps.
  $animFields
  // Inner widget cached, invalidates on window resize
  Size? _cachedSize;
  Widget? _cachedInner;

  Widget _inner() {
    final size = Size(widget.sw, widget.sh);
    if (_cachedInner != null && _cachedSize == size) return _cachedInner!;
    _cachedSize = size;
    final sw = widget.sw;
    final sh = widget.sh;
    _cachedInner = RepaintBoundary(child: $innerCode);
    return _cachedInner!;
  }

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: $durationMs),
    );
    $animInits
    Future.delayed(const Duration(milliseconds: $delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    // build() contains zero animation object creation.
    // All transition widgets reference pre-built late final fields.
    return RepaintBoundary(child: $transitionWidget);
  }
}
''';
}

// ── Inner container widget (no animation wrapper) ──────────────────
String _buildContainerInner(
  ContainerElement el,
  AppScreen screen,
  AppProject project, {
  double designW = 1280,
  double designH = 800,
}) {
  final bgHex = codegenColorToHex(el.backgroundColor);
  final bdHex = codegenColorToHex(el.borderColor);

  final shadowCode = el.hasShadow ? '''
                  BoxShadow(
                    color: const Color(0x${codegenColorToHex(el.shadowColor).substring(0, 2)}${codegenColorToHex(el.shadowColor).substring(2)}),
                    blurRadius: ${el.shadowBlur.toStringAsFixed(1)},
                    spreadRadius: ${el.shadowSpread.toStringAsFixed(1)},
                    offset: const Offset(${el.shadowOffset.dx.toStringAsFixed(1)}, ${el.shadowOffset.dy.toStringAsFixed(1)}),
                  ),''' : '';

  final cwFrac = (el.width  / designW).toStringAsFixed(6);
  final chFrac = (el.height / designH).toStringAsFixed(6);
  final innerW = (el.width - el.padding * 2).clamp(0.0, el.width);

  final childWidgets = el.childIds.map((cid) {
    final child = screen.elements.cast<CanvasElement?>()
        .firstWhere((e) => e!.id == cid, orElse: () => null);
    if (child == null) return '';

    final clampedW = child.width.clamp(0.0, innerW > 0 ? innerW : child.width);
    final wFrac = (clampedW / designW).toStringAsFixed(6);
    final hFrac = (child.height / designH).toStringAsFixed(6);

    if (child is TextElement) {
      final rawInner = generateTextWidget(child, designW: designW, designH: designH);
      final stripped = _stripPositioned(rawInner);
      return '''
            SizedBox(
              width: sw * $wFrac,
              height: sh * $hFrac,
              child: $stripped,
            )''';
    }

    if (child is ButtonElement) {
      final bgHex2 = codegenColorToHex(child.backgroundColor);
      final fgHex2 = codegenColorToHex(child.textColor);
      final label  = codegenEscapeString(child.label);
      final action = generateButtonAction(child, project);
      final fsFrac = (child.fontSize / designW).toStringAsFixed(6);
      return '''
            SizedBox(
              width: sw * $wFrac,
              height: sh * $hFrac,
              child: ElevatedButton(
                onPressed: () { $action },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF$bgHex2),
                  foregroundColor: const Color(0xFF$fgHex2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(${child.borderRadius}),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  '$label',
                  style: TextStyle(
                    fontSize: sw * $fsFrac,
                    fontWeight: ${child.isBold ? 'FontWeight.bold' : 'FontWeight.normal'},
                  ),
                ),
              ),
            )''';
    }
    return '';
  }).where((s) => s.isNotEmpty).toList();

  final crossAlign  = _crossAlignCode(el.alignment);
  final mainAlign   = _mainAlignCode(el.alignment);
  final padFrac     = (el.padding / designW).toStringAsFixed(6);
  final spacingFrac = (el.childSpacing / designH).toStringAsFixed(6);

  final spacer = '''
            SizedBox(height: sh * $spacingFrac)''';
  final childrenCode = childWidgets.isEmpty
      ? ''
      : childWidgets.join(',\n$spacer,\n');

  return '''IntrinsicHeight(
              child: Container(
                width: sw * $cwFrac,
                constraints: BoxConstraints(minHeight: sh * $chFrac),
                padding: EdgeInsets.all(sw * $padFrac),
                decoration: BoxDecoration(
                  color: const Color(0xFF$bgHex),
                  borderRadius: BorderRadius.circular(${el.borderRadius.toStringAsFixed(1)}),
                  border: Border.all(color: const Color(0xFF$bdHex), width: ${el.borderWidth.toStringAsFixed(1)}),
                  boxShadow: [$shadowCode
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: $crossAlign,
                  mainAxisAlignment: $mainAlign,
                  children: [${childrenCode.isEmpty ? '' : '\n$childrenCode,\n                  '}],
                ),
              ),
            )''';
}

String _stripPositioned(String code) {
  final trimmed = code.trim();
  final idx = trimmed.indexOf('child:');
  if (idx == -1) return trimmed;
  final afterChild = trimmed.substring(idx + 6).trim();
  int depth = 0;
  int end = -1;
  for (int i = 0; i < afterChild.length; i++) {
    final c = afterChild[i];
    if (c == '(') depth++;
    else if (c == ')') {
      depth--;
      if (depth == 0) { end = i; break; }
    }
  }
  if (end == -1) return afterChild;
  return afterChild.substring(0, end + 1).trim();
}

const String containerHelperFunction = '';

String _crossAlignCode(ContainerAlignment a) {
  switch (a) {
    case ContainerAlignment.topLeft:
    case ContainerAlignment.bottomLeft:   return 'CrossAxisAlignment.start';
    case ContainerAlignment.topRight:
    case ContainerAlignment.bottomRight:  return 'CrossAxisAlignment.end';
    default:                              return 'CrossAxisAlignment.center';
  }
}

String _mainAlignCode(ContainerAlignment a) {
  switch (a) {
    case ContainerAlignment.topLeft:
    case ContainerAlignment.topCenter:
    case ContainerAlignment.topRight:     return 'MainAxisAlignment.start';
    case ContainerAlignment.bottomLeft:
    case ContainerAlignment.bottomCenter:
    case ContainerAlignment.bottomRight:  return 'MainAxisAlignment.end';
    default:                              return 'MainAxisAlignment.center';
  }
}
