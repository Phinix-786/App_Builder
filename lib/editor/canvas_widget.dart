import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../state/app_state.dart';
import '../../../models/models.dart';
import '../../../elements/image_element.dart';
import 'dart:io';
import '../elements/container_element.dart';
import '../elements/google_login_element.dart';

// Canvas sizes by platform (windows uses full available area dynamically)
const Map<String, Size> kPlatformCanvasSizes = {
  'mobile': Size(390, 844),
  'tablet': Size(768, 1024),
  'windows': Size(1280, 800), // fallback only; overridden by LayoutBuilder
};

class EditorCanvas extends StatefulWidget {
  final AppScreen screen;
  final String platform;
  const EditorCanvas({super.key, required this.screen, required this.platform});

  @override
  State<EditorCanvas> createState() => _EditorCanvasState();
}

class _EditorCanvasState extends State<EditorCanvas> {
  String? _draggingId;
  Offset _dragStart = Offset.zero;
  double _elStartX = 0, _elStartY = 0;

  String? _resizingId;
  Offset _resizeStart = Offset.zero;
  double _elStartW = 0, _elStartH = 0;

  // Holds the latest resolved canvas size so _spawnElement can reference it
  Size _currentCanvasSize = const Size(390, 844);

  Size _resolveCanvasSize(BoxConstraints constraints) {
    if (widget.platform == 'windows') {
      // No subtraction — canvas fills constraints exactly.
      // A small visual margin comes from the label row (≈24px) only.
      final w = constraints.maxWidth.clamp(100.0, double.infinity);
      final h = (constraints.maxHeight - 24).clamp(100.0, double.infinity);
      return Size(w, h);
    }
    return kPlatformCanvasSizes[widget.platform] ?? const Size(390, 844);
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.select<AppState, double>((s) => s.canvasScale);
    final showGrid = context.select<AppState, bool>((s) => s.showGrid);
    final selectedId = context.select<AppState, String?>((s) => s.selectedElement?.id);
    final state = context.read<AppState>();
    final isWindows = widget.platform == 'windows';

    return Container(
      color: AppTheme.bg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _currentCanvasSize = _resolveCanvasSize(constraints);
          final cs = _currentCanvasSize;

          // Persist the design canvas size so codegen can emit responsive fractions
          if (isWindows) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              state.updateDesignCanvasSize(cs.width, cs.height);
            });
          }

          if (isWindows) {
            // Windows: canvas fills all available editor space — no extra padding
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    '${cs.width.round()} × ${cs.height.round()}  (full screen)',
                    style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 11),
                  ),
                ),
                Expanded(
                  child: ClipRect(
                    child: scale == 1.0
                        ? _buildDragTarget(cs, showGrid, selectedId, state)
                        : Transform.scale(
                            scale: scale,
                            alignment: Alignment.topLeft,
                            child: _buildDragTarget(cs, showGrid, selectedId, state),
                          ),
                  ),
                ),
              ],
            );
          }

          // Mobile / Tablet: scrollable fixed-size canvas
          return Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${cs.width.round()} × ${cs.height.round()}',
                          style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 11),
                        ),
                      ),
                      Transform.scale(
                        scale: scale,
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: cs.width,
                          height: cs.height,
                          child: _buildDragTarget(cs, showGrid, selectedId, state),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDragTarget(Size cs, bool showGrid, String? selectedId, AppState state) {
    return DragTarget<ElementType>(
      onAcceptWithDetails: (details) {
        final box = context.findRenderObject() as RenderBox;
        final local = box.globalToLocal(details.offset);
        _spawnElement(context, details.data, local.dx, local.dy);
      },
      builder: (ctx, candidates, _) {
        final highlight = candidates.isNotEmpty;
        return Container(
          decoration: BoxDecoration(
            color: widget.screen.backgroundColor,
            border: Border.all(
              color: highlight ? AppTheme.accent : AppTheme.border,
              width: highlight ? 2 : 1,
            ),
          ),
          child: ClipRect(
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (_) => state.selectElement(null),
                  ),
                ),
                ...widget.screen.elements
                    .where((el) => !_isChildOfAnyContainer(el.id, widget.screen))
                    .map((el) => _buildElement(el, state, selectedId, cs)),
                if (showGrid)
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _GridPainter(),
                      child: const SizedBox.expand(),
                    ),
                  ),
                if (highlight)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGlow,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.accent),
                      ),
                      child: Text('Drop here',
                          style: GoogleFonts.inter(color: AppTheme.accent, fontSize: 13)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _isChildOfAnyContainer(String id, AppScreen screen) {
    return screen.elements
        .whereType<ContainerElement>()
        .any((c) => c.childIds.contains(id));
  }

  // Try to adopt the element into a container it was dragged onto
  void _tryAdoptIntoContainer(CanvasElement el, AppState state) {
    final screen = widget.screen;
    for (final candidate in screen.elements.whereType<ContainerElement>()) {
      if (candidate.id == el.id) continue;
      if (candidate.childIds.contains(el.id)) continue;
      final rect = Rect.fromLTWH(candidate.x, candidate.y, candidate.width, candidate.height);
      final elCenter = Offset(el.x + el.width / 2, el.y + el.height / 2);
      if (rect.contains(elCenter)) {
        final newChildIds = List<String>.from(candidate.childIds)..add(el.id);
        state.updateElement(candidate.copyWith(childIds: newChildIds));
        state.expandContainerForChild(candidate.id, el);
        return;
      }
    }
  }

  void _spawnElement(BuildContext context, ElementType type, double x, double y) {
    final state = context.read<AppState>();
    final cs = _currentCanvasSize;
    CanvasElement el;
    switch (type) {
      case ElementType.text:
        el = TextElement(x: x.clamp(0, cs.width - 100), y: y.clamp(0, cs.height - 40));
        break;
      case ElementType.button:
        el = ButtonElement(x: x.clamp(0, cs.width - 120), y: y.clamp(0, cs.height - 44));
        break;
      case ElementType.image:
        const double defaultImgW = 300;
        const double defaultImgH = 200;
        el = ImageElement(
          x: x.clamp(0, (cs.width - defaultImgW).clamp(0, cs.width)),
          y: y.clamp(0, (cs.height - defaultImgH).clamp(0, cs.height)),
          width: defaultImgW,
          height: defaultImgH,
          fillScreen: false,
        );
        break;
      case ElementType.container:
        el = ContainerElement(
          x: x.clamp(0, cs.width - 280),
          y: y.clamp(0, cs.height - 200),
          width: 280, height: 200,
        );
        break;
      case ElementType.googleLogin:
        el = GoogleLoginElement(
          x: x.clamp(0, cs.width - 280),
          y: y.clamp(0, cs.height - 52),
          width: 280, height: 52,
        );
        break;
      default:
        return;
    }
    state.addElement(el);
  }

  Widget _buildElement(CanvasElement el, AppState state, String? selectedId, Size cs) {
    final selected = el.id == selectedId;
    final isFillScreen = el is ImageElement && (el as ImageElement).fillScreen;
    final posLeft = isFillScreen ? 0.0 : el.x;
    final posTop = isFillScreen ? 0.0 : el.y;
    final elWidth = isFillScreen ? cs.width : el.width;
    final elHeight = isFillScreen ? cs.height : el.height;

    return Positioned(
      left: posLeft,
      top: posTop,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => state.selectElement(el),
        onPanStart: (d) {
          if (isFillScreen) return;
          _draggingId = el.id;
          _dragStart = d.globalPosition;
          _elStartX = el.x;
          _elStartY = el.y;
          state.selectElement(el);
        },
        onPanUpdate: (d) {
          if (isFillScreen) return;
          if (_draggingId != el.id) return;
          final dx = d.globalPosition.dx - _dragStart.dx;
          final dy = d.globalPosition.dy - _dragStart.dy;
          final newX = (_elStartX + dx / state.canvasScale).clamp(0.0, cs.width - el.width);
          final newY = (_elStartY + dy / state.canvasScale).clamp(0.0, cs.height - el.height);
          el.x = newX;
          el.y = newY;
          setState(() {});
        },
        onPanEnd: (_) {
          if (_draggingId == el.id) {
            _tryAdoptIntoContainer(el, state);
          }
          _draggingId = null;
          state.saveNow();
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: elWidth,
              height: elHeight,
              decoration: BoxDecoration(
                border: selected ? Border.all(color: AppTheme.accent, width: 1.5) : null,
              ),
              child: _renderElement(el, width: elWidth, height: elHeight),
            ),
            if (selected && !isFillScreen) ...[
              _SelectionHandle(
                alignment: Alignment.bottomRight,
                onDragStart: (d) {
                  _resizingId = el.id;
                  _resizeStart = d.globalPosition;
                  _elStartW = el.width;
                  _elStartH = el.height;
                },
                onDragUpdate: (d) {
                  if (_resizingId != el.id) return;
                  final dw = d.globalPosition.dx - _resizeStart.dx;
                  final dh = d.globalPosition.dy - _resizeStart.dy;
                  state.resizeElement(el.id,
                      _elStartW + dw / state.canvasScale,
                      _elStartH + dh / state.canvasScale);
                },
                onDragEnd: (_) { _resizingId = null; state.saveNow(); },
              ),
              _SelectionHandle(
                alignment: Alignment.bottomCenter,
                onDragStart: (d) {
                  _resizingId = el.id;
                  _resizeStart = d.globalPosition;
                  _elStartH = el.height;
                  _elStartW = el.width;
                },
                onDragUpdate: (d) {
                  if (_resizingId != el.id) return;
                  final dh = d.globalPosition.dy - _resizeStart.dy;
                  state.resizeElement(el.id, _elStartW, _elStartH + dh / state.canvasScale);
                },
                onDragEnd: (_) { _resizingId = null; state.saveNow(); },
              ),
              _SelectionHandle(
                alignment: Alignment.centerRight,
                onDragStart: (d) {
                  _resizingId = el.id;
                  _resizeStart = d.globalPosition;
                  _elStartW = el.width;
                  _elStartH = el.height;
                },
                onDragUpdate: (d) {
                  if (_resizingId != el.id) return;
                  final dw = d.globalPosition.dx - _resizeStart.dx;
                  state.resizeElement(el.id, _elStartW + dw / state.canvasScale, _elStartH);
                },
                onDragEnd: (_) { _resizingId = null; state.saveNow(); },
              ),
            ],
            if (selected && isFillScreen)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.accent.withOpacity(0.7)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_rounded, color: AppTheme.accent, size: 10),
                      const SizedBox(width: 4),
                      Text('Fill Screen',
                          style: GoogleFonts.inter(
                              color: AppTheme.accent,
                              fontSize: 9,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _renderElement(CanvasElement el, {double? width, double? height}) {
    if (el is TextElement) return _RenderText(el: el);
    if (el is ButtonElement) return _RenderButton(el: el);
    if (el is ImageElement) return _RenderImageBg(el: el, overrideWidth: width, overrideHeight: height);
    if (el is ContainerElement) return _RenderContainer(el: el, screen: widget.screen);
    if (el is GoogleLoginElement) return _RenderGoogleLogin(el: el);
    return const SizedBox();
  }
}

// ── Element renderers ─────────────────────────────────────────────
class _RenderText extends StatelessWidget {
  final TextElement el;
  const _RenderText({required this.el});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: el.width,
      height: el.height,
      child: Text(
        el.content,
        textAlign: el.textAlign,
        style: GoogleFonts.getFont(
          el.fontFamily,
          color: el.color,
          fontSize: el.fontSize,
          fontWeight: el.isBold ? FontWeight.bold : FontWeight.normal,
          fontStyle: el.isItalic ? FontStyle.italic : FontStyle.normal,
          decoration: el.isUnderline ? TextDecoration.underline : TextDecoration.none,
          decorationColor: el.color,
        ),
      ),
    );
  }
}

class _RenderButton extends StatelessWidget {
  final ButtonElement el;
  const _RenderButton({required this.el});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: el.width,
      height: el.height,
      decoration: BoxDecoration(
        color: el.backgroundColor,
        borderRadius: BorderRadius.circular(el.borderRadius),
      ),
      alignment: Alignment.center,
      child: Text(
        el.label,
        style: GoogleFonts.inter(
          color: el.textColor,
          fontSize: el.fontSize,
          fontWeight: el.isBold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

// ── Selection handle ──────────────────────────────────────────────
class _SelectionHandle extends StatelessWidget {
  final Alignment alignment;
  final Function(DragStartDetails) onDragStart;
  final Function(DragUpdateDetails) onDragUpdate;
  final Function(DragEndDetails) onDragEnd;

  const _SelectionHandle({
    required this.alignment,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Transform.translate(
          offset: Offset(alignment.x * 7, alignment.y * 7),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: onDragStart,
            onPanUpdate: onDragUpdate,
            onPanEnd: onDragEnd,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppTheme.accent,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Grid painter ──────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1;
    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Image/Background renderer ─────────────────────────────────────
class _RenderImageBg extends StatefulWidget {
  final ImageElement el;
  final double? overrideWidth;
  final double? overrideHeight;
  const _RenderImageBg({required this.el, this.overrideWidth, this.overrideHeight});
  @override
  State<_RenderImageBg> createState() => _RenderImageBgState();
}

class _RenderImageBgState extends State<_RenderImageBg>
    with TickerProviderStateMixin {
  AnimationController? _ctrl;

  bool get _needsAnim =>
      widget.el.fillType == BgFillType.gradient && widget.el.animateGradient;

  @override
  void initState() {
    super.initState();
    if (_needsAnim) _startAnim();
  }

  @override
  void didUpdateWidget(_RenderImageBg old) {
    super.didUpdateWidget(old);
    final wasAnim = old.el.fillType == BgFillType.gradient && old.el.animateGradient;
    if (wasAnim == _needsAnim) return;
    if (_needsAnim) {
      _startAnim();
    } else {
      _ctrl?.stop();
      _ctrl?.dispose();
      _ctrl = null;
    }
  }

  void _startAnim() {
    _ctrl?.stop();
    _ctrl?.dispose();
    _ctrl = null;
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final el = widget.el;
    final w = widget.overrideWidth ?? el.width;
    final h = widget.overrideHeight ?? el.height;

    if (el.fillType == BgFillType.image && el.imagePath != null) {
      return SizedBox(
        width: w,
        height: h,
        child: Image.file(
          File(el.imagePath!),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.black54,
            child: const Center(child: Icon(Icons.broken_image, color: Colors.white54)),
          ),
        ),
      );
    }
    if (el.fillType == BgFillType.gradient) {
      if (_ctrl != null) {
        return AnimatedBuilder(
          animation: _ctrl!,
          builder: (_, __) => _gradientBox(el, _ctrl!.value, w, h),
        );
      }
      return _gradientBox(el, 0, w, h);
    }
    return Container(width: w, height: h, color: el.solidColor);
  }

  Widget _gradientBox(ImageElement el, double t, double w, double h) {
    final colors = el.gradientColors.length >= 2
        ? el.gradientColors
        : [el.gradientColors.first, el.gradientColors.first];

    final animatedColors = el.animateGradient
        ? colors.map((c) {
            final hsl = HSLColor.fromColor(c);
            return hsl.withHue((hsl.hue + t * 30) % 360).toColor();
          }).toList()
        : colors;

    AlignmentGeometry begin, end;
    switch (el.gradientDirection) {
      case GradientDirection.toRight:
        begin = Alignment.centerLeft; end = Alignment.centerRight; break;
      case GradientDirection.toLeft:
        begin = Alignment.centerRight; end = Alignment.centerLeft; break;
      case GradientDirection.toUp:
        begin = Alignment.bottomCenter; end = Alignment.topCenter; break;
      case GradientDirection.toDown:
      default:
        begin = Alignment.topCenter; end = Alignment.bottomCenter;
    }

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: begin, end: end, colors: animatedColors),
      ),
    );
  }
}

// ── Container renderer ─────────────────────────────────────────────
class _RenderContainer extends StatelessWidget {
  final ContainerElement el;
  final AppScreen screen;
  const _RenderContainer({required this.el, required this.screen});

  CrossAxisAlignment _crossAxis(ContainerAlignment a) {
    switch (a) {
      case ContainerAlignment.topLeft:
      case ContainerAlignment.bottomLeft:   return CrossAxisAlignment.start;
      case ContainerAlignment.topRight:
      case ContainerAlignment.bottomRight:  return CrossAxisAlignment.end;
      default:                              return CrossAxisAlignment.center;
    }
  }

  MainAxisAlignment _mainAxis(ContainerAlignment a) {
    switch (a) {
      case ContainerAlignment.topLeft:
      case ContainerAlignment.topCenter:
      case ContainerAlignment.topRight:     return MainAxisAlignment.start;
      case ContainerAlignment.bottomLeft:
      case ContainerAlignment.bottomCenter:
      case ContainerAlignment.bottomRight:  return MainAxisAlignment.end;
      default:                              return MainAxisAlignment.center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();

    final children = el.childIds
        .map((id) {
          try { return screen.elements.firstWhere((e) => e.id == id); }
          catch (_) { return null; }
        })
        .whereType<CanvasElement>()
        .toList();

    return DragTarget<String>(
      onWillAcceptWithDetails: (d) {
        try {
          final srcEl = screen.elements.firstWhere((e) => e.id == d.data);
          return srcEl is! ContainerElement && !el.childIds.contains(d.data);
        } catch (_) { return false; }
      },
      onAcceptWithDetails: (d) {
        final newChildIds = List<String>.from(el.childIds)..add(d.data);
        state.updateElement(el.copyWith(childIds: newChildIds));
      },
      builder: (ctx, candidates, _) {
        final highlight = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: el.width,
          constraints: BoxConstraints(minHeight: el.height),
          padding: EdgeInsets.all(el.padding),
          decoration: BoxDecoration(
            color: highlight
                ? Color.alphaBlend(AppTheme.accentGlow, el.backgroundColor)
                : el.backgroundColor,
            borderRadius: BorderRadius.circular(el.borderRadius),
            border: Border.all(
              color: highlight ? AppTheme.accent : el.borderColor,
              width: highlight ? 2 : el.borderWidth,
            ),
            boxShadow: el.hasShadow
                ? [BoxShadow(
                    color: el.shadowColor,
                    blurRadius: el.shadowBlur,
                    spreadRadius: el.shadowSpread,
                    offset: el.shadowOffset,
                  )]
                : [],
          ),
          child: children.isEmpty
              ? Center(
                  child: Text('Drop elements here',
                      style: GoogleFonts.inter(
                          color: el.borderColor.withOpacity(0.6), fontSize: 12)),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: _crossAxis(el.alignment),
                  mainAxisAlignment: _mainAxis(el.alignment),
                  children: [
                    for (var i = 0; i < children.length; i++) ...[
                      _ContainerChildItem(
                        child: children[i],
                        container: el,
                        state: state,
                      ),
                      if (i < children.length - 1)
                        SizedBox(height: el.childSpacing),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _ContainerChildItem extends StatelessWidget {
  final CanvasElement child;
  final ContainerElement container;
  final AppState state;
  const _ContainerChildItem({
    required this.child,
    required this.container,
    required this.state,
  });

  Widget _preview() {
    if (child is TextElement) return _RenderText(el: child as TextElement);
    if (child is ButtonElement) return _RenderButton(el: child as ButtonElement);
    return Container(
      width: child.width,
      height: child.height,
      color: AppTheme.surfaceAlt,
    );
  }

  void _showMenu(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black45,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          child is TextElement ? 'Text Element'
              : child is ButtonElement ? 'Button Element'
              : 'Element',
          style: GoogleFonts.inter(
              color: AppTheme.textPri, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              leading: Icon(Icons.edit_rounded, color: AppTheme.accent, size: 18),
              title: Text('Edit properties',
                  style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13)),
              onTap: () {
                Navigator.pop(context);
                state.selectElement(child);
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.logout_rounded, color: Colors.orangeAccent, size: 18),
              title: Text('Remove from container',
                  style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13)),
              subtitle: Text('Puts it back on the canvas',
                  style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 11)),
              onTap: () {
                Navigator.pop(context);
                final newIds = List<String>.from(container.childIds)..remove(child.id);
                state.updateElement(container.copyWith(childIds: newIds));
                child.x = container.x + container.padding;
                child.y = container.y + container.height + 10;
                state.updateElement(child);
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 18),
              title: Text('Delete element',
                  style: GoogleFonts.inter(color: Colors.redAccent, fontSize: 13)),
              onTap: () {
                Navigator.pop(context);
                final newIds = List<String>.from(container.childIds)..remove(child.id);
                state.updateElement(container.copyWith(childIds: newIds));
                state.deleteElement(child.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = state.selectedElement?.id == child.id;
    return GestureDetector(
      onTap: () => state.selectElement(child),
      onLongPress: () => _showMenu(context),
      child: Container(
        decoration: isSelected
            ? BoxDecoration(
                border: Border.all(color: AppTheme.accent, width: 1.5),
                borderRadius: BorderRadius.circular(4),
              )
            : null,
        child: _preview(),
      ),
    );
  }
}

// ── Google Login renderer (canvas preview) ────────────────────────
class _RenderGoogleLogin extends StatelessWidget {
  final GoogleLoginElement el;
  const _RenderGoogleLogin({required this.el});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: el.width,
      height: el.height,
      decoration: BoxDecoration(
        color: el.backgroundColor,
        borderRadius: BorderRadius.circular(el.borderRadius),
        border: Border.all(color: const Color(0xFFDADADA)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 20, height: 20,
            decoration: const BoxDecoration(
              color: Colors.white, shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('G',
                  style: TextStyle(
                      color: Color(0xFF4285F4),
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            el.buttonText,
            style: TextStyle(
              color: el.textColor,
              fontSize: el.fontSize.clamp(10, 18),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
