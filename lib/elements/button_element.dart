// ─────────────────────────────────────────────────────────────
//  Button Element — model, action types, and properties panel
//  (Style tab + Function tab with navigate / custom code).
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/base_element.dart';
import 'shared_widgets.dart';

// ── Button animation types ─────────────────────────────────────────
enum ButtonAnimationType {
  none, fadeIn, fadeOut,
  slideInLeft, slideInRight, slideInUp, slideInDown,
  popUp, bounce, zoomIn,
}

extension ButtonAnimationTypeExt on ButtonAnimationType {
  String get label {
    switch (this) {
      case ButtonAnimationType.none:        return 'None';
      case ButtonAnimationType.fadeIn:      return 'Fade In';
      case ButtonAnimationType.fadeOut:     return 'Fade Out';
      case ButtonAnimationType.slideInLeft: return 'Slide In Left';
      case ButtonAnimationType.slideInRight:return 'Slide In Right';
      case ButtonAnimationType.slideInUp:   return 'Slide In Up';
      case ButtonAnimationType.slideInDown: return 'Slide In Down';
      case ButtonAnimationType.popUp:       return 'Pop Up';
      case ButtonAnimationType.bounce:      return 'Bounce';
      case ButtonAnimationType.zoomIn:      return 'Zoom In';
    }
  }
}

// ── Button action types ────────────────────────────────────────────
enum ButtonActionType { navigate, customCode, none }

class ButtonAction {
  ButtonActionType type;
  String? targetScreenId;
  String customCode;

  ButtonAction({
    this.type = ButtonActionType.none,
    this.targetScreenId,
    this.customCode = '',
  });

  ButtonAction copyWith({
    ButtonActionType? type,
    String? targetScreenId,
    String? customCode,
  }) => ButtonAction(
    type: type ?? this.type,
    targetScreenId: targetScreenId ?? this.targetScreenId,
    customCode: customCode ?? this.customCode,
  );

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'targetScreenId': targetScreenId,
    'customCode': customCode,
  };

  factory ButtonAction.fromJson(Map<String, dynamic> j) => ButtonAction(
    type: ButtonActionType.values.firstWhere(
        (e) => e.name == j['type'], orElse: () => ButtonActionType.none),
    targetScreenId: j['targetScreenId'],
    customCode: j['customCode'] ?? '',
  );
}

// ── Button element model ───────────────────────────────────────────
class ButtonElement extends CanvasElement {
  String label;
  Color backgroundColor;
  Color textColor;
  double borderRadius;
  double fontSize;
  bool isBold;
  ButtonAction action;
  ButtonAnimationType animationType;
  double animationDelay;
  double animationDuration;

  ButtonElement({
    super.id,
    required super.x,
    required super.y,
    super.width = 160,
    super.height = 48,
    this.label = 'Button',
    this.backgroundColor = const Color(0xFF5C6EFF),
    this.textColor = Colors.white,
    this.borderRadius = 8,
    this.fontSize = 14,
    this.isBold = true,
    ButtonAction? action,
    this.animationType = ButtonAnimationType.none,
    this.animationDelay = 0.0,
    this.animationDuration = 0.6,
  }) : action = action ?? ButtonAction();

  @override
  ElementType get type => ElementType.button;

  @override
  ButtonElement copyWith({
    double? x, double? y, double? width, double? height,
    String? label, Color? backgroundColor, Color? textColor,
    double? borderRadius, double? fontSize, bool? isBold, ButtonAction? action,
    ButtonAnimationType? animationType, double? animationDelay, double? animationDuration,
  }) => ButtonElement(
    id: id, x: x ?? this.x, y: y ?? this.y,
    width: width ?? this.width, height: height ?? this.height,
    label: label ?? this.label,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    textColor: textColor ?? this.textColor,
    borderRadius: borderRadius ?? this.borderRadius,
    fontSize: fontSize ?? this.fontSize,
    isBold: isBold ?? this.isBold,
    action: action ?? this.action,
    animationType: animationType ?? this.animationType,
    animationDelay: animationDelay ?? this.animationDelay,
    animationDuration: animationDuration ?? this.animationDuration,
  );

  @override
  Map<String, dynamic> toJson() => {
    'id': id, 'type': 'button', 'x': x, 'y': y, 'width': width, 'height': height,
    'label': label, 'backgroundColor': backgroundColor.value,
    'textColor': textColor.value, 'borderRadius': borderRadius,
    'fontSize': fontSize, 'isBold': isBold,
    'action': action.toJson(),
    'animationType': animationType.name,
    'animationDelay': animationDelay,
    'animationDuration': animationDuration,
  };

  factory ButtonElement.fromJson(Map<String, dynamic> j) => ButtonElement(
    id: j['id'], x: j['x'], y: j['y'], width: j['width'], height: j['height'],
    label: j['label'], backgroundColor: Color(j['backgroundColor']),
    textColor: Color(j['textColor']), borderRadius: j['borderRadius'],
    fontSize: j['fontSize'], isBold: j['isBold'],
    action: ButtonAction.fromJson(j['action']),
    animationType: ButtonAnimationType.values.firstWhere(
        (e) => e.name == (j['animationType'] ?? 'none'),
        orElse: () => ButtonAnimationType.none),
    animationDelay: (j['animationDelay'] ?? 0.0).toDouble(),
    animationDuration: (j['animationDuration'] ?? 0.6).toDouble(),
  );
}

// ── Button properties panel ────────────────────────────────────────
class ButtonProperties extends StatefulWidget {
  final ButtonElement el;
  const ButtonProperties({super.key, required this.el});

  @override
  State<ButtonProperties> createState() => _ButtonPropertiesState();
}

class _ButtonPropertiesState extends State<ButtonProperties>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  late TextEditingController _labelCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _radiusCtrl;
  late TextEditingController _sizeCtrl;
  late TextEditingController _widthCtrl;
  late TextEditingController _heightCtrl;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _labelCtrl = TextEditingController(text: widget.el.label);
    _codeCtrl = TextEditingController(text: widget.el.action.customCode);
    _radiusCtrl = TextEditingController(text: widget.el.borderRadius.toStringAsFixed(0));
    _sizeCtrl = TextEditingController(text: widget.el.fontSize.toStringAsFixed(0));
    _widthCtrl = TextEditingController(text: widget.el.width.toStringAsFixed(0));
    _heightCtrl = TextEditingController(text: widget.el.height.toStringAsFixed(0));
  }

  @override
  void didUpdateWidget(ButtonProperties old) {
    super.didUpdateWidget(old);
    if (old.el.id != widget.el.id) {
      _labelCtrl.text = widget.el.label;
      _codeCtrl.text = widget.el.action.customCode;
      _radiusCtrl.text = widget.el.borderRadius.toStringAsFixed(0);
      _sizeCtrl.text = widget.el.fontSize.toStringAsFixed(0);
      _widthCtrl.text = widget.el.width.toStringAsFixed(0);
      _heightCtrl.text = widget.el.height.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    _labelCtrl.dispose();
    _codeCtrl.dispose();
    _radiusCtrl.dispose();
    _sizeCtrl.dispose();
    _widthCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  void _update(ButtonElement updated) {
    context.read<AppState>().updateElement(updated);
  }

  @override
  Widget build(BuildContext context) {
    final el = widget.el;
    final state = context.watch<AppState>();
    final screens = state.activeProject?.screens ?? [];

    return Container(
      color: AppTheme.surface,
      child: Column(
        children: [
          // ── Tab bar ──────────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppTheme.border))),
            child: TabBar(
              controller: _tabs,
              labelStyle: GoogleFonts.spaceGrotesk(
                  fontSize: 12, fontWeight: FontWeight.w700),
              labelColor: AppTheme.accent,
              unselectedLabelColor: AppTheme.textSec,
              indicatorColor: AppTheme.accent,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [Tab(text: 'Style'), Tab(text: 'Function')],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                // ── Style tab ───────────────────────────────────
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    PanelHeader(
                        label: 'Button',
                        icon: Icons.smart_button_rounded,
                        color: const Color(0xFF5CFFB4)),
                    const SizedBox(height: 12),

                    const PropLabel('Label'),
                    TextField(
                      controller: _labelCtrl,
                      style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                      onChanged: (v) => _update(el.copyWith(label: v)),
                      decoration: const InputDecoration(hintText: 'Button text'),
                    ),
                    const SizedBox(height: 12),

                    const PropLabel('Background Color'),
                    ColorPickerField(
                      color: el.backgroundColor,
                      onChanged: (c) => _update(el.copyWith(backgroundColor: c)),
                    ),
                    const SizedBox(height: 12),

                    const PropLabel('Text Color'),
                    ColorPickerField(
                      color: el.textColor,
                      onChanged: (c) => _update(el.copyWith(textColor: c)),
                    ),
                    const SizedBox(height: 12),

                    const PropLabel('Font Size'),
                    Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _sizeCtrl,
                          keyboardType: TextInputType.number,
                          style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                          onChanged: (v) {
                            final d = double.tryParse(v);
                            if (d != null) _update(el.copyWith(fontSize: d));
                          },
                          decoration: const InputDecoration(hintText: 'px'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StyleToggle(
                        label: 'B', active: el.isBold, bold: true,
                        onTap: () => _update(el.copyWith(isBold: !el.isBold)),
                      ),
                    ]),
                    const SizedBox(height: 12),

                    const PropLabel('Border Radius'),
                    TextField(
                      controller: _radiusCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                      onChanged: (v) {
                        final d = double.tryParse(v);
                        if (d != null) _update(el.copyWith(borderRadius: d));
                      },
                      decoration: const InputDecoration(hintText: 'px'),
                    ),
                    const SizedBox(height: 12),

                    const PropLabel('Size (W × H)'),
                    Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _widthCtrl,
                          keyboardType: TextInputType.number,
                          style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                          onChanged: (v) {
                            final d = double.tryParse(v);
                            if (d != null && d >= 40) _update(el.copyWith(width: d));
                          },
                          decoration: const InputDecoration(hintText: 'W (px)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _heightCtrl,
                          keyboardType: TextInputType.number,
                          style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                          onChanged: (v) {
                            final d = double.tryParse(v);
                            if (d != null && d >= 20) _update(el.copyWith(height: d));
                          },
                          decoration: const InputDecoration(hintText: 'H (px)'),
                        ),
                      ),
                    ]),

                    // ── Animation section ────────────────────────────────
                    const SectionDivider(label: 'Animation'),
                    const SizedBox(height: 4),
                    const PropLabel('Animation Type'),
                    PropDropdown<ButtonAnimationType>(
                      value: el.animationType,
                      items: ButtonAnimationType.values,
                      itemLabel: (t) => t.label,
                      onChanged: (t) => _update(el.copyWith(animationType: t)),
                    ),
                    if (el.animationType != ButtonAnimationType.none) ...[
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            const PropLabel('Delay'),
                            Text('${el.animationDelay.toStringAsFixed(1)}s',
                                style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 11)),
                          ]),
                          Slider(
                            min: 0, max: 5, divisions: 50,
                            value: el.animationDelay.clamp(0.0, 5.0),
                            onChanged: (v) => _update(el.copyWith(
                                animationDelay: double.parse(v.toStringAsFixed(1)))),
                          ),
                        ])),
                        const SizedBox(width: 8),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            const PropLabel('Duration'),
                            Text('${el.animationDuration.toStringAsFixed(1)}s',
                                style: GoogleFonts.inter(color: AppTheme.textSec, fontSize: 11)),
                          ]),
                          Slider(
                            min: 0.1, max: 3, divisions: 29,
                            value: el.animationDuration.clamp(0.1, 3.0),
                            onChanged: (v) => _update(el.copyWith(
                                animationDuration: double.parse(v.toStringAsFixed(1)))),
                          ),
                        ])),
                      ]),
                      const SizedBox(height: 8),
                      ButtonAnimationPreview(el: el),
                    ],
                  ],
                ),

                // ── Function tab ────────────────────────────────
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    const PropLabel('Action'),
                    PropDropdown<ButtonActionType>(
                      value: el.action.type,
                      items: ButtonActionType.values,
                      itemLabel: (t) {
                        switch (t) {
                          case ButtonActionType.none: return 'None';
                          case ButtonActionType.navigate: return 'Navigate to screen';
                          case ButtonActionType.customCode: return 'Custom code';
                        }
                      },
                      onChanged: (t) => _update(el.copyWith(
                          action: el.action.copyWith(type: t))),
                    ),
                    const SizedBox(height: 16),

                    if (el.action.type == ButtonActionType.navigate) ...[
                      const PropLabel('Target Screen'),
                      PropDropdown<String?>(
                        value: el.action.targetScreenId,
                        items: [
                          null,
                          ...screens
                              .where((s) => s.id != state.activeScreen?.id)
                              .map((s) => s.id)
                        ],
                        itemLabel: (id) {
                          if (id == null) return '— Select screen —';
                          final s = screens.firstWhere((s) => s.id == id,
                              orElse: () => screens.first);
                          return s.name;
                        },
                        onChanged: (id) => _update(el.copyWith(
                            action: el.action.copyWith(targetScreenId: id))),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceAlt,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(children: [
                          Icon(Icons.bolt_rounded, color: AppTheme.textMuted, size: 13),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Instant screen switch — no animation',
                              style: GoogleFonts.inter(
                                  color: AppTheme.textMuted, fontSize: 11),
                            ),
                          ),
                        ]),
                      ),
                    ],

                    if (el.action.type == ButtonActionType.customCode) ...[
                      const PropLabel('Dart Code'),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceAlt,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: TextField(
                          controller: _codeCtrl,
                          maxLines: 10,
                          style: GoogleFonts.sourceCodePro(
                              color: AppTheme.textPri, fontSize: 12),
                          onChanged: (v) => _update(el.copyWith(
                              action: el.action.copyWith(customCode: v))),
                          decoration: const InputDecoration(
                            hintText: '// Your Dart code here\n'
                                'print("Hello!");\n',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This code runs when the button is pressed. '
                        'You have access to context and Navigator.',
                        style: GoogleFonts.inter(
                            color: AppTheme.textMuted, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// ── Live animation preview ─────────────────────────────────────────
class ButtonAnimationPreview extends StatefulWidget {
  final ButtonElement el;
  const ButtonAnimationPreview({super.key, required this.el});
  @override
  State<ButtonAnimationPreview> createState() => _ButtonAnimationPreviewState();
}

class _ButtonAnimationPreviewState extends State<ButtonAnimationPreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (widget.el.animationDuration * 1000).round()),
    );
    _play();
  }

  void _play() async {
    final delayMs = (widget.el.animationDelay * 1000).round().clamp(0, 3000);
    await Future.delayed(Duration(milliseconds: delayMs));
    if (mounted) _ctrl.forward(from: 0);
  }

  @override
  void didUpdateWidget(ButtonAnimationPreview old) {
    super.didUpdateWidget(old);
    final changed = old.el.animationType != widget.el.animationType ||
        old.el.animationDuration != widget.el.animationDuration ||
        old.el.animationDelay != widget.el.animationDelay;
    if (changed) {
      _ctrl.duration =
          Duration(milliseconds: (widget.el.animationDuration * 1000).round());
      _ctrl.reset();
      _play();
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final el = widget.el;
    final btnChild = Container(
      width: el.width.clamp(80, 160),
      height: el.height.clamp(32, 48),
      decoration: BoxDecoration(
        color: el.backgroundColor,
        borderRadius: BorderRadius.circular(el.borderRadius),
      ),
      alignment: Alignment.center,
      child: Text(el.label,
          style: GoogleFonts.inter(
              color: el.textColor,
              fontSize: el.fontSize.clamp(10, 16),
              fontWeight: el.isBold ? FontWeight.bold : FontWeight.normal)),
    );

    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(children: [
        Expanded(
          child: Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => buildAnimatedButton(el, _ctrl, btnChild),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            '${el.animationType.label}  ·  delay ${el.animationDelay.toStringAsFixed(1)}s  ·  duration ${el.animationDuration.toStringAsFixed(1)}s',
            style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 10),
          ),
        ),
      ]),
    );
  }
}

// ── Animation builder (shared with code generator) ─────────────────
Widget buildAnimatedButton(ButtonElement el, AnimationController ctrl, Widget child) {
  switch (el.animationType) {
    case ButtonAnimationType.fadeIn:
      return FadeTransition(
        opacity: CurvedAnimation(parent: ctrl, curve: Curves.easeIn),
        child: child,
      );
    case ButtonAnimationType.fadeOut:
      return FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.0)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ButtonAnimationType.slideInLeft:
      return SlideTransition(
        position: Tween(begin: const Offset(-1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ButtonAnimationType.slideInRight:
      return SlideTransition(
        position: Tween(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ButtonAnimationType.slideInUp:
      return SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ButtonAnimationType.slideInDown:
      return SlideTransition(
        position: Tween(begin: const Offset(0, -1), end: Offset.zero)
            .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
        child: child,
      );
    case ButtonAnimationType.popUp:
      return ScaleTransition(
        scale: CurvedAnimation(parent: ctrl, curve: Curves.elasticOut),
        child: child,
      );
    case ButtonAnimationType.zoomIn:
      return FadeTransition(
        opacity: CurvedAnimation(parent: ctrl, curve: Curves.easeIn),
        child: ScaleTransition(
          scale: Tween(begin: 0.5, end: 1.0)
              .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut)),
          child: child,
        ),
      );
    case ButtonAnimationType.bounce:
      return AnimatedBuilder(
        animation: ctrl,
        builder: (_, __) {
          final t = ctrl.value;
          final dy = t < 0.5
              ? -8 * t * 2
              : -8 * (1 - (t - 0.5) * 2);
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
      );
    case ButtonAnimationType.none:
      return child;
  }
}
