// ─────────────────────────────────────────────────────────────
//  ContainerElement — a styled box that holds child elements
//  stacked vertically, centred, with auto-height growth.
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/base_element.dart';
import 'shared_widgets.dart';

// ── Animation types ────────────────────────────────────────────────
enum ContainerAnimationType {
  none,
  fadeIn,
  fadeOut,
  slideInLeft,
  slideInRight,
  slideInUp,
  slideInDown,
  popUp,
  zoomIn,
  bounce,
}

extension ContainerAnimationTypeExt on ContainerAnimationType {
  String get label {
    switch (this) {
      case ContainerAnimationType.none:         return 'None';
      case ContainerAnimationType.fadeIn:       return 'Fade In';
      case ContainerAnimationType.fadeOut:      return 'Fade Out';
      case ContainerAnimationType.slideInLeft:  return 'Slide In Left';
      case ContainerAnimationType.slideInRight: return 'Slide In Right';
      case ContainerAnimationType.slideInUp:    return 'Slide In Up';
      case ContainerAnimationType.slideInDown:  return 'Slide In Down';
      case ContainerAnimationType.popUp:        return 'Pop Up';
      case ContainerAnimationType.zoomIn:       return 'Zoom In';
      case ContainerAnimationType.bounce:       return 'Bounce';
    }
  }
}

// ── Alignment options ──────────────────────────────────────────────
enum ContainerAlignment { center, topLeft, topCenter, topRight, bottomLeft, bottomCenter, bottomRight }

// ── ContainerElement model ─────────────────────────────────────────
class ContainerElement extends CanvasElement {
  @override
  ElementType get type => ElementType.container;

  Color backgroundColor;
  Color borderColor;
  double borderWidth;
  double borderRadius;

  // Shadow
  bool hasShadow;
  double shadowBlur;
  double shadowSpread;
  Offset shadowOffset;
  Color shadowColor;

  // Layout
  double padding;
  double childSpacing;
  ContainerAlignment alignment;

  // Children — stored as element IDs referencing the screen's element list
  List<String> childIds;

  // Auto-resize to fit children
  bool autoHeight;

  // Animation
  ContainerAnimationType animationType;
  double animationDelay;
  double animationDuration;

  ContainerElement({
    super.id,
    required super.x,
    required super.y,
    super.width = 280,
    super.height = 200,
    this.backgroundColor = const Color(0xFF1E2235),
    this.borderColor = const Color(0xFF3A3F5C),
    this.borderWidth = 1.0,
    this.borderRadius = 12.0,
    this.hasShadow = true,
    this.shadowBlur = 20.0,
    this.shadowSpread = 0.0,
    this.shadowOffset = const Offset(0, 4),
    this.shadowColor = const Color(0x55000000),
    this.padding = 16.0,
    this.childSpacing = 12.0,
    this.alignment = ContainerAlignment.center,
    List<String>? childIds,
    this.autoHeight = true,
    this.animationType = ContainerAnimationType.none,
    this.animationDelay = 0.0,
    this.animationDuration = 0.6,
  }) : childIds = childIds ?? [];

  @override
  ContainerElement copyWith({
    double? x, double? y, double? width, double? height,
    Color? backgroundColor, Color? borderColor, double? borderWidth,
    double? borderRadius, bool? hasShadow, double? shadowBlur,
    double? shadowSpread, Offset? shadowOffset, Color? shadowColor,
    double? padding, double? childSpacing, ContainerAlignment? alignment,
    List<String>? childIds, bool? autoHeight,
    ContainerAnimationType? animationType, double? animationDelay, double? animationDuration,
  }) => ContainerElement(
    id: id, x: x ?? this.x, y: y ?? this.y,
    width: width ?? this.width, height: height ?? this.height,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    borderColor: borderColor ?? this.borderColor,
    borderWidth: borderWidth ?? this.borderWidth,
    borderRadius: borderRadius ?? this.borderRadius,
    hasShadow: hasShadow ?? this.hasShadow,
    shadowBlur: shadowBlur ?? this.shadowBlur,
    shadowSpread: shadowSpread ?? this.shadowSpread,
    shadowOffset: shadowOffset ?? this.shadowOffset,
    shadowColor: shadowColor ?? this.shadowColor,
    padding: padding ?? this.padding,
    childSpacing: childSpacing ?? this.childSpacing,
    alignment: alignment ?? this.alignment,
    childIds: childIds ?? List.from(this.childIds),
    autoHeight: autoHeight ?? this.autoHeight,
    animationType: animationType ?? this.animationType,
    animationDelay: animationDelay ?? this.animationDelay,
    animationDuration: animationDuration ?? this.animationDuration,
  );

  @override
  Map<String, dynamic> toJson() => {
    'type': 'container', 'id': id, 'x': x, 'y': y,
    'width': width, 'height': height,
    'backgroundColor': backgroundColor.toARGB32(),
    'borderColor': borderColor.toARGB32(),
    'borderWidth': borderWidth,
    'borderRadius': borderRadius,
    'hasShadow': hasShadow,
    'shadowBlur': shadowBlur,
    'shadowSpread': shadowSpread,
    'shadowOffsetX': shadowOffset.dx,
    'shadowOffsetY': shadowOffset.dy,
    'shadowColor': shadowColor.toARGB32(),
    'padding': padding,
    'childSpacing': childSpacing,
    'alignment': alignment.name,
    'childIds': childIds,
    'autoHeight': autoHeight,
    'animationType': animationType.name,
    'animationDelay': animationDelay,
    'animationDuration': animationDuration,
  };

  factory ContainerElement.fromJson(Map<String, dynamic> j) => ContainerElement(
    id: j['id'],
    x: (j['x'] as num).toDouble(),
    y: (j['y'] as num).toDouble(),
    width: (j['width'] as num).toDouble(),
    height: (j['height'] as num).toDouble(),
    backgroundColor: Color(j['backgroundColor']),
    borderColor: Color(j['borderColor'] ?? 0xFF3A3F5C),
    borderWidth: (j['borderWidth'] as num?)?.toDouble() ?? 1.0,
    borderRadius: (j['borderRadius'] as num?)?.toDouble() ?? 12.0,
    hasShadow: j['hasShadow'] ?? true,
    shadowBlur: (j['shadowBlur'] as num?)?.toDouble() ?? 20.0,
    shadowSpread: (j['shadowSpread'] as num?)?.toDouble() ?? 0.0,
    shadowOffset: Offset(
      (j['shadowOffsetX'] as num?)?.toDouble() ?? 0.0,
      (j['shadowOffsetY'] as num?)?.toDouble() ?? 4.0,
    ),
    shadowColor: Color(j['shadowColor'] ?? 0x55000000),
    padding: (j['padding'] as num?)?.toDouble() ?? 16.0,
    childSpacing: (j['childSpacing'] as num?)?.toDouble() ?? 12.0,
    alignment: ContainerAlignment.values.firstWhere(
        (e) => e.name == j['alignment'], orElse: () => ContainerAlignment.center),
    childIds: List<String>.from(j['childIds'] ?? []),
    autoHeight: j['autoHeight'] ?? true,
    animationType: ContainerAnimationType.values.firstWhere(
        (e) => e.name == (j['animationType'] ?? 'none'),
        orElse: () => ContainerAnimationType.none),
    animationDelay: (j['animationDelay'] ?? 0.0).toDouble(),
    animationDuration: (j['animationDuration'] ?? 0.6).toDouble(),
  );
}

// ── Properties panel ───────────────────────────────────────────────
class ContainerProperties extends StatelessWidget {
  final ContainerElement el;
  const ContainerProperties({super.key, required this.el});

  void _update(BuildContext context, ContainerElement updated) {
    context.read<AppState>().updateElement(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surface,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          PanelHeader(label: 'Container', icon: Icons.view_agenda_rounded,
              color: const Color(0xFFB47CFF)),
          const SizedBox(height: 14),

          // ── Fill colour ──────────────────────────────────────────
          SectionDivider(label: 'Fill'),
          const SizedBox(height: 10),
          const PropLabel('Background'),
          ColorPickerField(
            color: el.backgroundColor,
            onChanged: (c) => _update(context, el.copyWith(backgroundColor: c)),
          ),
          const SizedBox(height: 8),

          // ── Border ───────────────────────────────────────────────
          SectionDivider(label: 'Border'),
          const SizedBox(height: 10),
          const PropLabel('Border Color'),
          ColorPickerField(
            color: el.borderColor,
            onChanged: (c) => _update(context, el.copyWith(borderColor: c)),
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'Border Width',
            value: el.borderWidth, min: 0, max: 8,
            onChanged: (v) => _update(context, el.copyWith(borderWidth: v)),
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'Corner Radius',
            value: el.borderRadius, min: 0, max: 60,
            onChanged: (v) => _update(context, el.copyWith(borderRadius: v)),
          ),
          const SizedBox(height: 14),

          // ── Shadow ───────────────────────────────────────────────
          SectionDivider(label: 'Shadow'),
          const SizedBox(height: 10),
          _ToggleRow(
            label: 'Enable Shadow',
            value: el.hasShadow,
            onChanged: (v) => _update(context, el.copyWith(hasShadow: v)),
          ),
          if (el.hasShadow) ...[
            const SizedBox(height: 8),
            const PropLabel('Shadow Color'),
            ColorPickerField(
              color: el.shadowColor,
              onChanged: (c) => _update(context, el.copyWith(shadowColor: c)),
            ),
            const SizedBox(height: 8),
            _SliderRow(
              label: 'Blur',
              value: el.shadowBlur, min: 0, max: 60,
              onChanged: (v) => _update(context, el.copyWith(shadowBlur: v)),
            ),
            const SizedBox(height: 8),
            _SliderRow(
              label: 'Spread',
              value: el.shadowSpread, min: -20, max: 20,
              onChanged: (v) => _update(context, el.copyWith(shadowSpread: v)),
            ),
            const SizedBox(height: 8),
            _SliderRow(
              label: 'Offset Y',
              value: el.shadowOffset.dy, min: -30, max: 30,
              onChanged: (v) => _update(context, el.copyWith(
                  shadowOffset: Offset(el.shadowOffset.dx, v))),
            ),
            const SizedBox(height: 8),
            _SliderRow(
              label: 'Offset X',
              value: el.shadowOffset.dx, min: -30, max: 30,
              onChanged: (v) => _update(context, el.copyWith(
                  shadowOffset: Offset(v, el.shadowOffset.dy))),
            ),
          ],
          const SizedBox(height: 14),

          // ── Layout ───────────────────────────────────────────────
          SectionDivider(label: 'Layout'),
          const SizedBox(height: 10),
          _SliderRow(
            label: 'Padding',
            value: el.padding, min: 0, max: 48,
            onChanged: (v) => _update(context, el.copyWith(padding: v)),
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'Child Spacing',
            value: el.childSpacing, min: 0, max: 40,
            onChanged: (v) => _update(context, el.copyWith(childSpacing: v)),
          ),
          const SizedBox(height: 8),
          _ToggleRow(
            label: 'Auto-Height',
            value: el.autoHeight,
            onChanged: (v) => _update(context, el.copyWith(autoHeight: v)),
          ),
          const SizedBox(height: 8),
          _AlignmentPicker(
            value: el.alignment,
            onChanged: (v) => _update(context, el.copyWith(alignment: v)),
          ),
          const SizedBox(height: 14),

          // ── Size ─────────────────────────────────────────────────
          SectionDivider(label: 'Size & Position'),
          const SizedBox(height: 10),
          _XYRow(el: el, onUpdate: (u) => _update(context, u)),
          const SizedBox(height: 8),
          _WHRow(el: el, onUpdate: (u) => _update(context, u)),
          const SizedBox(height: 12),
          _SnapPositionPicker(el: el, onUpdate: (u) => _update(context, u)),

          if (el.childIds.isNotEmpty) ...[
            const SizedBox(height: 14),
            SectionDivider(label: 'Children (${el.childIds.length})'),
            const SizedBox(height: 6),
            Text('Drop elements onto the container to add them.',
                style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 11)),
          ],

          // ── Animation ─────────────────────────────────────────────
          const SizedBox(height: 14),
          SectionDivider(label: 'Animation'),
          const SizedBox(height: 10),
          const PropLabel('Animation Type'),
          PropDropdown<ContainerAnimationType>(
            value: el.animationType,
            items: ContainerAnimationType.values,
            itemLabel: (t) => t.label,
            onChanged: (t) => _update(context, el.copyWith(animationType: t)),
          ),
          if (el.animationType != ContainerAnimationType.none) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const PropLabel('Delay'),
                Text('${el.animationDelay.toStringAsFixed(1)}s',
                    style: GoogleFonts.sourceCodePro(color: AppTheme.accent, fontSize: 12)),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.accent,
                inactiveTrackColor: AppTheme.border,
                thumbColor: AppTheme.accent,
                overlayColor: AppTheme.accentGlow,
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                value: el.animationDelay.clamp(0.0, 5.0),
                min: 0.0, max: 5.0, divisions: 50,
                onChanged: (v) => _update(context, el.copyWith(
                    animationDelay: double.parse(v.toStringAsFixed(1)))),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0s', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 10)),
                Text('5s', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const PropLabel('Duration'),
                Text('${el.animationDuration.toStringAsFixed(1)}s',
                    style: GoogleFonts.sourceCodePro(color: AppTheme.accent, fontSize: 12)),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.accent,
                inactiveTrackColor: AppTheme.border,
                thumbColor: AppTheme.accent,
                overlayColor: AppTheme.accentGlow,
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                value: el.animationDuration.clamp(0.1, 3.0),
                min: 0.1, max: 3.0, divisions: 29,
                onChanged: (v) => _update(context, el.copyWith(
                    animationDuration: double.parse(v.toStringAsFixed(1)))),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0.1s', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 10)),
                Text('3s', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 16),
            ContainerAnimationPreview(el: el),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────
class _SliderRow extends StatelessWidget {
  final String label;
  final double value, min, max;
  final ValueChanged<double> onChanged;
  const _SliderRow({required this.label, required this.value,
      required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      SizedBox(width: 90,
          child: Text(label, style: GoogleFonts.inter(
              color: AppTheme.textSec, fontSize: 11))),
      Expanded(child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 2, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
        child: Slider(value: value.clamp(min, max), min: min, max: max,
            activeColor: AppTheme.accent, inactiveColor: AppTheme.border,
            onChanged: onChanged),
      )),
      SizedBox(width: 32,
          child: Text(value.round().toString(), textAlign: TextAlign.right,
              style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 11))),
    ]);
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(label, style: GoogleFonts.inter(
          color: AppTheme.textSec, fontSize: 12))),
      Switch(value: value, onChanged: onChanged,
          activeThumbColor: AppTheme.accent,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
    ]);
  }
}

class _AlignmentPicker extends StatelessWidget {
  final ContainerAlignment value;
  final ValueChanged<ContainerAlignment> onChanged;
  const _AlignmentPicker({required this.value, required this.onChanged});

  // 3×3 grid: [topLeft, topCenter, topRight, bottomLeft, bottomCenter, bottomRight, center(middle)]
  static const _grid = [
    [ContainerAlignment.topLeft,    ContainerAlignment.topCenter,    ContainerAlignment.topRight],
    [ContainerAlignment.center,     null,                             null],
    [ContainerAlignment.bottomLeft, ContainerAlignment.bottomCenter, ContainerAlignment.bottomRight],
  ];

  static const _icons = {
    ContainerAlignment.topLeft:      Icons.align_vertical_top,
    ContainerAlignment.topCenter:    Icons.vertical_align_top,
    ContainerAlignment.topRight:     Icons.align_vertical_top,
    ContainerAlignment.center:       Icons.vertical_align_center,
    ContainerAlignment.bottomLeft:   Icons.align_vertical_bottom,
    ContainerAlignment.bottomCenter: Icons.vertical_align_bottom,
    ContainerAlignment.bottomRight:  Icons.align_vertical_bottom,
  };

  static const _labels = {
    ContainerAlignment.topLeft:      'Top\nLeft',
    ContainerAlignment.topCenter:    'Top\nCenter',
    ContainerAlignment.topRight:     'Top\nRight',
    ContainerAlignment.center:       'Center',
    ContainerAlignment.bottomLeft:   'Bot\nLeft',
    ContainerAlignment.bottomCenter: 'Bot\nCenter',
    ContainerAlignment.bottomRight:  'Bot\nRight',
  };

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Children Alignment',
          style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 11)),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            _gridRow(_grid[0]),
            const SizedBox(height: 4),
            _gridRow([_grid[1][0], null, null], centerOnly: true),
            const SizedBox(height: 4),
            _gridRow(_grid[2]),
          ],
        ),
      ),
    ]);
  }

  Widget _gridRow(List<ContainerAlignment?> items, {bool centerOnly = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: centerOnly
          ? [
              _cell(items[0]!),
              Expanded(child: Center(
                child: Text('Center', style: GoogleFonts.inter(
                    color: AppTheme.textMuted, fontSize: 10)),
              )),
              _empty(), _empty(),
            ]
          : items.map((a) => a != null ? _cell(a) : _empty()).toList(),
    );
  }

  Widget _empty() => const SizedBox(width: 52, height: 40);

  Widget _cell(ContainerAlignment a) {
    final active = a == value;
    return GestureDetector(
      onTap: () => onChanged(a),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 52, height: 40,
        decoration: BoxDecoration(
          color: active ? AppTheme.accentGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: active ? AppTheme.accent : AppTheme.border.withOpacity(0.5)),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            _labels[a] ?? a.name,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
                color: active ? AppTheme.accent : AppTheme.textMuted,
                fontSize: 9,
                height: 1.3),
          ),
        ]),
      ),
    );
  }
}

// ── Snap-to-screen position picker ────────────────────────────────
class _SnapPositionPicker extends StatelessWidget {
  final ContainerElement el;
  final ValueChanged<ContainerElement> onUpdate;
  const _SnapPositionPicker({required this.el, required this.onUpdate});

  static const _positions = [
    ('TL', 'Top Left',    0.0,  0.0),
    ('TC', 'Top Center',  0.5,  0.0),
    ('TR', 'Top Right',   1.0,  0.0),
    ('CL', 'Mid Left',    0.0,  0.5),
    ('C',  'Center',      0.5,  0.5),
    ('CR', 'Mid Right',   1.0,  0.5),
    ('BL', 'Bot Left',    0.0,  1.0),
    ('BC', 'Bot Center',  0.5,  1.0),
    ('BR', 'Bot Right',   1.0,  1.0),
  ];

  @override
  Widget build(BuildContext context) {
    // Read actual canvas size from AppState (set by the editor for Windows builds)
    final state = context.read<AppState>();
    final cw = state.activeProject?.designWidth ?? 390.0;
    final ch = state.activeProject?.designHeight ?? 844.0;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Snap to Screen', style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 11)),
      const SizedBox(height: 6),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 2.2,
        children: _positions.map((p) {
          final label = p.$1;
          final tooltip = p.$2;
          final fx = p.$3;
          final fy = p.$4;
          return Tooltip(
            message: tooltip,
            child: GestureDetector(
              onTap: () {
                final nx = ((cw - el.width) * fx).clamp(0.0, (cw - el.width).abs());
                final ny = ((ch - el.height) * fy).clamp(0.0, (ch - el.height).abs());
                onUpdate(el.copyWith(x: nx, y: ny));
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceAlt,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.border),
                ),
                alignment: Alignment.center,
                child: Text(label,
                    style: GoogleFonts.inter(
                        color: AppTheme.textSec, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ),
          );
        }).toList(),
      ),
    ]);
  }
}

class _XYRow extends StatelessWidget {
  final ContainerElement el;
  final ValueChanged<ContainerElement> onUpdate;
  const _XYRow({required this.el, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: _NumField(label: 'X', value: el.x,
          onChanged: (v) => onUpdate(el.copyWith(x: v)))),
      const SizedBox(width: 8),
      Expanded(child: _NumField(label: 'Y', value: el.y,
          onChanged: (v) => onUpdate(el.copyWith(y: v)))),
    ]);
  }
}

class _WHRow extends StatelessWidget {
  final ContainerElement el;
  final ValueChanged<ContainerElement> onUpdate;
  const _WHRow({required this.el, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: _NumField(label: 'W', value: el.width,
          onChanged: (v) => onUpdate(el.copyWith(width: v)))),
      const SizedBox(width: 8),
      Expanded(child: _NumField(label: 'H', value: el.height,
          onChanged: (v) => onUpdate(el.copyWith(height: v)))),
    ]);
  }
}

class _NumField extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  const _NumField({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(children: [
        Text('$label  ', style: GoogleFonts.inter(
            color: AppTheme.textMuted, fontSize: 11)),
        Text(value.round().toString(), style: GoogleFonts.inter(
            color: AppTheme.textPri, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ── Live animation preview for Container ──────────────────────────
class ContainerAnimationPreview extends StatefulWidget {
  final ContainerElement el;
  const ContainerAnimationPreview({super.key, required this.el});

  @override
  State<ContainerAnimationPreview> createState() => _ContainerAnimationPreviewState();
}

class _ContainerAnimationPreviewState extends State<ContainerAnimationPreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (widget.el.animationDuration * 1000).round()),
    );
    _playWithDelay();
  }

  @override
  void didUpdateWidget(ContainerAnimationPreview old) {
    super.didUpdateWidget(old);
    if (old.el.animationType != widget.el.animationType ||
        old.el.animationDuration != widget.el.animationDuration ||
        old.el.animationDelay != widget.el.animationDelay) {
      _ctrl.duration = Duration(milliseconds: (widget.el.animationDuration * 1000).round());
      _ctrl.reset();
      _playWithDelay();
    }
  }

  void _playWithDelay() {
    final delayMs = (widget.el.animationDelay * 1000).round().clamp(0, 3000);
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) _ctrl.forward(from: 0);
    });
  }

  void _replay() {
    _ctrl.reset();
    _playWithDelay();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final el = widget.el;
    final bgHex = el.backgroundColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
    final previewBox = Container(
      width: 80, height: 50,
      decoration: BoxDecoration(
        color: el.backgroundColor,
        borderRadius: BorderRadius.circular(el.borderRadius.clamp(0, 10)),
        border: Border.all(color: el.borderColor, width: el.borderWidth.clamp(0, 3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 50, height: 6,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3))),
          const SizedBox(height: 4),
          Container(width: 36, height: 6,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(3))),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 3, height: 14,
                decoration: BoxDecoration(color: const Color(0xFF5CFFB4),
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 8),
            Text('Preview', style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textPri, fontSize: 13, fontWeight: FontWeight.w700)),
            const Spacer(),
            GestureDetector(
              onTap: _replay,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.accentGlow,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.accent),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.replay_rounded, color: AppTheme.accent, size: 13),
                  const SizedBox(width: 5),
                  Text('Replay', style: GoogleFonts.inter(
                      color: AppTheme.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 90,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppTheme.bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border),
          ),
          alignment: Alignment.center,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, child) => _buildAnimated(el, _ctrl, child!),
            child: previewBox,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.07),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
          ),
          child: Row(children: [
            const Icon(Icons.info_outline_rounded, color: AppTheme.accent, size: 12),
            const SizedBox(width: 6),
            Expanded(child: Text(
              '${el.animationType.label}  ·  delay ${el.animationDelay.toStringAsFixed(1)}s  ·  duration ${el.animationDuration.toStringAsFixed(1)}s',
              style: GoogleFonts.inter(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.w500),
            )),
          ]),
        ),
      ],
    );
  }
}

// ── Animation builder for container preview ────────────────────────
Widget _buildAnimated(ContainerElement el, AnimationController ctrl, Widget child) {
  switch (el.animationType) {
    case ContainerAnimationType.fadeIn:
      return FadeTransition(
        opacity: CurvedAnimation(parent: ctrl, curve: Curves.easeIn),
        child: child,
      );
    case ContainerAnimationType.fadeOut:
      return FadeTransition(
        opacity: Tween<double>(begin: 1.0, end: 0.0)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ContainerAnimationType.slideInLeft:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(-1.5, 0.0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ContainerAnimationType.slideInRight:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1.5, 0.0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ContainerAnimationType.slideInUp:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.0, 1.5), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ContainerAnimationType.slideInDown:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.0, -1.5), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ContainerAnimationType.popUp:
      return ScaleTransition(
        scale: CurvedAnimation(parent: ctrl, curve: Curves.elasticOut),
        child: child,
      );
    case ContainerAnimationType.zoomIn:
      return ScaleTransition(
        scale: Tween<double>(begin: 0.0, end: 1.0)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: ctrl, curve: Curves.easeIn),
          child: child,
        ),
      );
    case ContainerAnimationType.bounce:
      return AnimatedBuilder(
        animation: ctrl,
        builder: (context, c) {
          final t = ctrl.value;
          final bounce = (t < 0.5)
              ? 4 * t * t * t
              : 1 - (-2 * t + 2) * (-2 * t + 2) * (-2 * t + 2) / 2;
          return Transform.translate(
            offset: Offset(0, -30 * (1 - bounce)),
            child: Opacity(opacity: t.clamp(0.0, 1.0), child: c),
          );
        },
        child: child,
      );
    case ContainerAnimationType.none:
    default:
      return child;
  }
}
