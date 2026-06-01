// ─────────────────────────────────────────────────────────────
//  Text Element — model, animation types, properties panel,
//  and live animation preview widget.
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/base_element.dart';
import 'shared_widgets.dart';

// ── Animation types ────────────────────────────────────────────────
enum TextAnimationType {
  none,
  fadeIn,
  fadeOut,
  slideInLeft,
  slideInRight,
  slideInUp,
  slideInDown,
  popUp,
  typewriter,
  bounce,
  zoomIn,
}

extension TextAnimationTypeExt on TextAnimationType {
  String get label {
    switch (this) {
      case TextAnimationType.none:        return 'None';
      case TextAnimationType.fadeIn:      return 'Fade In';
      case TextAnimationType.fadeOut:     return 'Fade Out';
      case TextAnimationType.slideInLeft: return 'Slide In Left';
      case TextAnimationType.slideInRight:return 'Slide In Right';
      case TextAnimationType.slideInUp:   return 'Slide In Up';
      case TextAnimationType.slideInDown: return 'Slide In Down';
      case TextAnimationType.popUp:       return 'Pop Up';
      case TextAnimationType.typewriter:  return 'Typewriter';
      case TextAnimationType.bounce:      return 'Bounce';
      case TextAnimationType.zoomIn:      return 'Zoom In';
    }
  }
}

// ── Text element model ─────────────────────────────────────────────
class TextElement extends CanvasElement {
  String content;
  double fontSize;
  bool isBold;
  bool isItalic;
  bool isUnderline;
  Color color;
  String fontFamily;
  TextAlign textAlign;
  TextAnimationType animationType;
  double animationDelay;
  double animationDuration;

  TextElement({
    super.id,
    required super.x,
    required super.y,
    super.width = 200,
    super.height = 40,
    this.content = 'Text',
    this.fontSize = 16,
    this.isBold = false,
    this.isItalic = false,
    this.isUnderline = false,
    this.color = Colors.white,
    this.fontFamily = 'Roboto',
    this.textAlign = TextAlign.left,
    this.animationType = TextAnimationType.none,
    this.animationDelay = 0.0,
    this.animationDuration = 0.6,
  });

  @override
  ElementType get type => ElementType.text;

  @override
  TextElement copyWith({
    double? x, double? y, double? width, double? height,
    String? content, double? fontSize, bool? isBold, bool? isItalic,
    bool? isUnderline, Color? color, String? fontFamily, TextAlign? textAlign,
    TextAnimationType? animationType,
    double? animationDelay,
    double? animationDuration,
  }) => TextElement(
    id: id, x: x ?? this.x, y: y ?? this.y,
    width: width ?? this.width, height: height ?? this.height,
    content: content ?? this.content, fontSize: fontSize ?? this.fontSize,
    isBold: isBold ?? this.isBold, isItalic: isItalic ?? this.isItalic,
    isUnderline: isUnderline ?? this.isUnderline, color: color ?? this.color,
    fontFamily: fontFamily ?? this.fontFamily, textAlign: textAlign ?? this.textAlign,
    animationType: animationType ?? this.animationType,
    animationDelay: animationDelay ?? this.animationDelay,
    animationDuration: animationDuration ?? this.animationDuration,
  );

  @override
  Map<String, dynamic> toJson() => {
    'id': id, 'type': 'text', 'x': x, 'y': y, 'width': width, 'height': height,
    'content': content, 'fontSize': fontSize, 'isBold': isBold,
    'isItalic': isItalic, 'isUnderline': isUnderline,
    'color': color.value, 'fontFamily': fontFamily,
    'textAlign': textAlign.name,
    'animationType': animationType.name,
    'animationDelay': animationDelay,
    'animationDuration': animationDuration,
  };

  factory TextElement.fromJson(Map<String, dynamic> j) => TextElement(
    id: j['id'], x: j['x'], y: j['y'], width: j['width'], height: j['height'],
    content: j['content'], fontSize: j['fontSize'],
    isBold: j['isBold'], isItalic: j['isItalic'], isUnderline: j['isUnderline'],
    color: Color(j['color']), fontFamily: j['fontFamily'],
    textAlign: TextAlign.values.firstWhere(
        (e) => e.name == j['textAlign'], orElse: () => TextAlign.left),
    animationType: TextAnimationType.values.firstWhere(
        (e) => e.name == (j['animationType'] ?? 'none'),
        orElse: () => TextAnimationType.none),
    animationDelay: (j['animationDelay'] ?? 0.0).toDouble(),
    animationDuration: (j['animationDuration'] ?? 0.6).toDouble(),
  );
}

// ── Text properties panel ──────────────────────────────────────────
class TextProperties extends StatefulWidget {
  final TextElement el;
  const TextProperties({super.key, required this.el});

  @override
  State<TextProperties> createState() => _TextPropertiesState();
}

class _TextPropertiesState extends State<TextProperties> {
  late TextEditingController _contentCtrl;
  late TextEditingController _sizeCtrl;
  late TextEditingController _xCtrl, _yCtrl, _wCtrl, _hCtrl;

  static const fonts = [
    'Roboto', 'Open Sans', 'Lato', 'Montserrat', 'Raleway',
    'Poppins', 'Oswald', 'Merriweather', 'Playfair Display',
    'Source Code Pro',
  ];

  @override
  void initState() {
    super.initState();
    _contentCtrl = TextEditingController(text: widget.el.content);
    _sizeCtrl = TextEditingController(text: widget.el.fontSize.toStringAsFixed(0));
    _xCtrl = TextEditingController(text: widget.el.x.toStringAsFixed(0));
    _yCtrl = TextEditingController(text: widget.el.y.toStringAsFixed(0));
    _wCtrl = TextEditingController(text: widget.el.width.toStringAsFixed(0));
    _hCtrl = TextEditingController(text: widget.el.height.toStringAsFixed(0));
  }

  @override
  void didUpdateWidget(TextProperties old) {
    super.didUpdateWidget(old);
    if (old.el.id != widget.el.id) {
      _contentCtrl.text = widget.el.content;
      _sizeCtrl.text = widget.el.fontSize.toStringAsFixed(0);
      _xCtrl.text = widget.el.x.toStringAsFixed(0);
      _yCtrl.text = widget.el.y.toStringAsFixed(0);
      _wCtrl.text = widget.el.width.toStringAsFixed(0);
      _hCtrl.text = widget.el.height.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _sizeCtrl.dispose();
    _xCtrl.dispose(); _yCtrl.dispose();
    _wCtrl.dispose(); _hCtrl.dispose();
    super.dispose();
  }

  void _update(TextElement updated) {
    context.read<AppState>().updateElement(updated);
  }

  @override
  Widget build(BuildContext context) {
    final el = widget.el;
    return Container(
      color: AppTheme.surface,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          PanelHeader(label: 'Text', icon: Icons.text_fields_rounded,
              color: const Color(0xFF5C9EFF)),
          const SizedBox(height: 12),

          // ── Content ─────────────────────────────────────────
          const PropLabel('Content'),
          TextField(
            controller: _contentCtrl,
            maxLines: 3,
            style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
            onChanged: (v) => _update(el.copyWith(content: v)),
            decoration: const InputDecoration(hintText: 'Enter text...'),
          ),
          const SizedBox(height: 12),

          // ── Font family ──────────────────────────────────────
          const PropLabel('Font'),
          PropDropdown<String>(
            value: fonts.contains(el.fontFamily) ? el.fontFamily : fonts[0],
            items: fonts,
            itemLabel: (f) => f,
            onChanged: (f) => _update(el.copyWith(fontFamily: f)),
          ),
          const SizedBox(height: 12),

          // ── Font size + style ────────────────────────────────
          const PropLabel('Size & Style'),
          Row(children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _sizeCtrl,
                keyboardType: TextInputType.number,
                style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) _update(el.copyWith(fontSize: d));
                },
                decoration: const InputDecoration(hintText: 'Size'),
              ),
            ),
            const SizedBox(width: 6),
            StyleToggle(
              label: 'B', active: el.isBold, bold: true,
              onTap: () => _update(el.copyWith(isBold: !el.isBold)),
            ),
            const SizedBox(width: 4),
            StyleToggle(
              label: 'I', active: el.isItalic, italic: true,
              onTap: () => _update(el.copyWith(isItalic: !el.isItalic)),
            ),
            const SizedBox(width: 4),
            StyleToggle(
              label: 'U', active: el.isUnderline, underline: true,
              onTap: () => _update(el.copyWith(isUnderline: !el.isUnderline)),
            ),
          ]),
          const SizedBox(height: 12),

          // ── Text align ───────────────────────────────────────
          const PropLabel('Alignment'),
          AlignRow(
            current: el.textAlign,
            onChanged: (a) => _update(el.copyWith(textAlign: a)),
          ),
          const SizedBox(height: 12),

          // ── Color ────────────────────────────────────────────
          const PropLabel('Color'),
          ColorPickerField(
            color: el.color,
            onChanged: (c) => _update(el.copyWith(color: c)),
          ),
          const SizedBox(height: 16),

          // ── Position & Size ──────────────────────────────────
          const PropLabel('Position & Size'),
          Row(children: [
            Expanded(child: NumField(label: 'X', ctrl: _xCtrl,
                onChanged: (v) { el.x = v; context.read<AppState>().notifyListeners(); })),
            const SizedBox(width: 6),
            Expanded(child: NumField(label: 'Y', ctrl: _yCtrl,
                onChanged: (v) { el.y = v; context.read<AppState>().notifyListeners(); })),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: NumField(label: 'W', ctrl: _wCtrl,
                onChanged: (v) => context.read<AppState>().resizeElement(el.id, v, el.height))),
            const SizedBox(width: 6),
            Expanded(child: NumField(label: 'H', ctrl: _hCtrl,
                onChanged: (v) => context.read<AppState>().resizeElement(el.id, el.width, v))),
          ]),

          const SizedBox(height: 20),

          // ── Animation section ────────────────────────────────
          const SectionDivider(label: 'Animation'),
          const SizedBox(height: 12),

          const PropLabel('Animation Type'),
          PropDropdown<TextAnimationType>(
            value: el.animationType,
            items: TextAnimationType.values,
            itemLabel: (t) => t.label,
            onChanged: (t) => _update(el.copyWith(animationType: t)),
          ),

          if (el.animationType != TextAnimationType.none) ...[
            const SizedBox(height: 12),

            // ── Delay ──────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const PropLabel('Delay'),
                Text(
                  '${el.animationDelay.toStringAsFixed(1)}s',
                  style: GoogleFonts.sourceCodePro(
                      color: AppTheme.accent, fontSize: 12),
                ),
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
                onChanged: (v) => _update(el.copyWith(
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

            // ── Duration ───────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const PropLabel('Duration'),
                Text(
                  '${el.animationDuration.toStringAsFixed(1)}s',
                  style: GoogleFonts.sourceCodePro(
                      color: AppTheme.accent, fontSize: 12),
                ),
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
                onChanged: (v) => _update(el.copyWith(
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
            TextAnimationPreview(el: el),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

// ── Live animation preview ─────────────────────────────────────────
// Shows the text animating in real-time inside the properties panel.
// Replays automatically whenever animation settings change.
class TextAnimationPreview extends StatefulWidget {
  final TextElement el;
  const TextAnimationPreview({super.key, required this.el});

  @override
  State<TextAnimationPreview> createState() => _TextAnimationPreviewState();
}

class _TextAnimationPreviewState extends State<TextAnimationPreview>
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
  void didUpdateWidget(TextAnimationPreview old) {
    super.didUpdateWidget(old);
    final changed = old.el.animationType != widget.el.animationType ||
        old.el.animationDuration != widget.el.animationDuration ||
        old.el.animationDelay != widget.el.animationDelay ||
        old.el.content != widget.el.content ||
        old.el.fontSize != widget.el.fontSize ||
        old.el.color != widget.el.color ||
        old.el.fontFamily != widget.el.fontFamily;

    if (changed) {
      _ctrl.duration = Duration(
          milliseconds: (widget.el.animationDuration * 1000).round());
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3, height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF5CFFB4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text('Preview',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPri,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.replay_rounded, color: AppTheme.accent, size: 13),
                    const SizedBox(width: 5),
                    Text('Replay',
                        style: GoogleFonts.inter(
                            color: AppTheme.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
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
            builder: (context, child) => buildAnimatedText(el, _ctrl, child!),
            child: Text(
              el.content.isEmpty ? 'Preview Text' : el.content,
              textAlign: el.textAlign,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.getFont(
                el.fontFamily,
                color: el.color,
                fontSize: el.fontSize.clamp(10, 28),
                fontWeight: el.isBold ? FontWeight.bold : FontWeight.normal,
                fontStyle: el.isItalic ? FontStyle.italic : FontStyle.normal,
                decoration: el.isUnderline
                    ? TextDecoration.underline
                    : TextDecoration.none,
                decorationColor: el.color,
              ),
            ),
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
            Expanded(
              child: Text(
                '${el.animationType.label}  ·  delay ${el.animationDelay.toStringAsFixed(1)}s  ·  duration ${el.animationDuration.toStringAsFixed(1)}s',
                style: GoogleFonts.inter(
                    color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.w500),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

// ── Animation builder (shared with code generator) ─────────────────
Widget buildAnimatedText(TextElement el, AnimationController ctrl, Widget textChild) {
  switch (el.animationType) {
    case TextAnimationType.fadeIn:
      return FadeTransition(
        opacity: CurvedAnimation(parent: ctrl, curve: Curves.easeIn),
        child: textChild,
      );
    case TextAnimationType.fadeOut:
      return FadeTransition(
        opacity: Tween<double>(begin: 1.0, end: 0.0)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: textChild,
      );
    case TextAnimationType.slideInLeft:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(-1.0, 0.0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: textChild,
      );
    case TextAnimationType.slideInRight:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: textChild,
      );
    case TextAnimationType.slideInUp:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: textChild,
      );
    case TextAnimationType.slideInDown:
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.0, -1.0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: textChild,
      );
    case TextAnimationType.popUp:
      return ScaleTransition(
        scale: CurvedAnimation(parent: ctrl, curve: Curves.elasticOut),
        child: textChild,
      );
    case TextAnimationType.zoomIn:
      return ScaleTransition(
        scale: Tween<double>(begin: 0.0, end: 1.0)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: ctrl, curve: Curves.easeIn),
          child: textChild,
        ),
      );
    case TextAnimationType.bounce:
      final t = ctrl.value;
      final bounce = (t < 0.5)
          ? 4 * t * t * t
          : 1 - (-2 * t + 2) * (-2 * t + 2) * (-2 * t + 2) / 2;
      return Transform.translate(
        offset: Offset(0, -30 * (1 - bounce)),
        child: Opacity(opacity: t.clamp(0.0, 1.0), child: textChild),
      );
    case TextAnimationType.typewriter:
      final fullText = el.content.isEmpty ? 'Preview Text' : el.content;
      final charCount = (ctrl.value * fullText.length).round().clamp(0, fullText.length);
      return Text(
        fullText.substring(0, charCount),
        textAlign: el.textAlign, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: GoogleFonts.getFont(
          el.fontFamily, color: el.color,
          fontSize: el.fontSize.clamp(10, 28),
          fontWeight: el.isBold ? FontWeight.bold : FontWeight.normal,
          fontStyle: el.isItalic ? FontStyle.italic : FontStyle.normal,
          decoration: el.isUnderline ? TextDecoration.underline : TextDecoration.none,
          decorationColor: el.color,
        ),
      );
    case TextAnimationType.none:
    default:
      return textChild;
  }
}