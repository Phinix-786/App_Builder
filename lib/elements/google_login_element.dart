// ─────────────────────────────────────────────────────────────
//  Google Login Element — model + properties panel
//  Generates a Firebase Google Sign-In button that opens the
//  browser OAuth flow, then navigates or runs custom code.
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/base_element.dart';
import 'shared_widgets.dart';

// ── Post-login action ──────────────────────────────────────────────
enum GoogleLoginActionType { navigate, customCode }

class GoogleLoginAction {
  GoogleLoginActionType type;
  String? targetScreenId;
  String customCode;

  GoogleLoginAction({
    this.type = GoogleLoginActionType.navigate,
    this.targetScreenId,
    this.customCode = '',
  });

  GoogleLoginAction copyWith({
    GoogleLoginActionType? type,
    String? targetScreenId,
    String? customCode,
  }) => GoogleLoginAction(
        type: type ?? this.type,
        targetScreenId: targetScreenId ?? this.targetScreenId,
        customCode: customCode ?? this.customCode,
      );

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'targetScreenId': targetScreenId,
        'customCode': customCode,
      };

  factory GoogleLoginAction.fromJson(Map<String, dynamic> j) => GoogleLoginAction(
        type: GoogleLoginActionType.values.firstWhere(
            (e) => e.name == (j['type'] ?? 'navigate'),
            orElse: () => GoogleLoginActionType.navigate),
        targetScreenId: j['targetScreenId'],
        customCode: j['customCode'] ?? '',
      );
}

// ── Element model ──────────────────────────────────────────────────
class GoogleLoginElement extends CanvasElement {
  // Firebase / Google config
  String webClientId;      // OAuth 2.0 web client ID from Firebase console
  String firebaseProjectId;

  // Visual
  String buttonText;
  Color backgroundColor;
  Color textColor;
  double borderRadius;
  double fontSize;

  // Post-login action
  GoogleLoginAction action;

  GoogleLoginElement({
    super.id,
    required super.x,
    required super.y,
    super.width = 280,
    super.height = 52,
    this.webClientId = '',
    this.firebaseProjectId = '',
    this.buttonText = 'Sign in with Google',
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.textColor = const Color(0xFF1F1F1F),
    this.borderRadius = 8,
    this.fontSize = 15,
    GoogleLoginAction? action,
  }) : action = action ?? GoogleLoginAction();

  @override
  ElementType get type => ElementType.googleLogin;

  @override
  GoogleLoginElement copyWith({
    double? x, double? y, double? width, double? height,
    String? webClientId, String? firebaseProjectId,
    String? buttonText, Color? backgroundColor, Color? textColor,
    double? borderRadius, double? fontSize,
    GoogleLoginAction? action,
  }) => GoogleLoginElement(
        id: id,
        x: x ?? this.x, y: y ?? this.y,
        width: width ?? this.width, height: height ?? this.height,
        webClientId: webClientId ?? this.webClientId,
        firebaseProjectId: firebaseProjectId ?? this.firebaseProjectId,
        buttonText: buttonText ?? this.buttonText,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        textColor: textColor ?? this.textColor,
        borderRadius: borderRadius ?? this.borderRadius,
        fontSize: fontSize ?? this.fontSize,
        action: action ?? this.action,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id, 'type': 'googleLogin',
        'x': x, 'y': y, 'width': width, 'height': height,
        'webClientId': webClientId,
        'firebaseProjectId': firebaseProjectId,
        'buttonText': buttonText,
        'backgroundColor': backgroundColor.value,
        'textColor': textColor.value,
        'borderRadius': borderRadius,
        'fontSize': fontSize,
        'action': action.toJson(),
      };

  factory GoogleLoginElement.fromJson(Map<String, dynamic> j) => GoogleLoginElement(
        id: j['id'],
        x: (j['x'] as num).toDouble(), y: (j['y'] as num).toDouble(),
        width: (j['width'] as num).toDouble(), height: (j['height'] as num).toDouble(),
        webClientId: j['webClientId'] ?? '',
        firebaseProjectId: j['firebaseProjectId'] ?? '',
        buttonText: j['buttonText'] ?? 'Sign in with Google',
        backgroundColor: Color(j['backgroundColor'] ?? 0xFFFFFFFF),
        textColor: Color(j['textColor'] ?? 0xFF1F1F1F),
        borderRadius: (j['borderRadius'] as num?)?.toDouble() ?? 8,
        fontSize: (j['fontSize'] as num?)?.toDouble() ?? 15,
        action: GoogleLoginAction.fromJson(j['action'] ?? {}),
      );
}

// ── Properties Panel ───────────────────────────────────────────────
class GoogleLoginProperties extends StatefulWidget {
  final GoogleLoginElement el;
  const GoogleLoginProperties({super.key, required this.el});

  @override
  State<GoogleLoginProperties> createState() => _GoogleLoginPropertiesState();
}

class _GoogleLoginPropertiesState extends State<GoogleLoginProperties>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  late TextEditingController _clientIdCtrl;
  late TextEditingController _projectIdCtrl;
  late TextEditingController _buttonTextCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _widthCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _radiusCtrl;
  late TextEditingController _fontSizeCtrl;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _clientIdCtrl    = TextEditingController(text: widget.el.webClientId);
    _projectIdCtrl   = TextEditingController(text: widget.el.firebaseProjectId);
    _buttonTextCtrl  = TextEditingController(text: widget.el.buttonText);
    _codeCtrl        = TextEditingController(text: widget.el.action.customCode);
    _widthCtrl       = TextEditingController(text: widget.el.width.toStringAsFixed(0));
    _heightCtrl      = TextEditingController(text: widget.el.height.toStringAsFixed(0));
    _radiusCtrl      = TextEditingController(text: widget.el.borderRadius.toStringAsFixed(0));
    _fontSizeCtrl    = TextEditingController(text: widget.el.fontSize.toStringAsFixed(0));
  }

  @override
  void didUpdateWidget(GoogleLoginProperties old) {
    super.didUpdateWidget(old);
    if (old.el.id != widget.el.id) {
      _clientIdCtrl.text   = widget.el.webClientId;
      _projectIdCtrl.text  = widget.el.firebaseProjectId;
      _buttonTextCtrl.text = widget.el.buttonText;
      _codeCtrl.text       = widget.el.action.customCode;
      _widthCtrl.text      = widget.el.width.toStringAsFixed(0);
      _heightCtrl.text     = widget.el.height.toStringAsFixed(0);
      _radiusCtrl.text     = widget.el.borderRadius.toStringAsFixed(0);
      _fontSizeCtrl.text   = widget.el.fontSize.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    _clientIdCtrl.dispose(); _projectIdCtrl.dispose();
    _buttonTextCtrl.dispose(); _codeCtrl.dispose();
    _widthCtrl.dispose(); _heightCtrl.dispose();
    _radiusCtrl.dispose(); _fontSizeCtrl.dispose();
    super.dispose();
  }

  void _update(GoogleLoginElement updated) =>
      context.read<AppState>().updateElement(updated);

  @override
  Widget build(BuildContext context) {
    final el = widget.el;
    final state = context.watch<AppState>();
    final screens = state.activeProject?.screens ?? [];

    return Container(
      color: AppTheme.surface,
      child: Column(
        children: [
          // Tab bar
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
              tabs: const [
                Tab(text: 'Firebase'),
                Tab(text: 'Style'),
                Tab(text: 'Function'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                // ── Firebase tab ────────────────────────────────
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    PanelHeader(
                      label: 'Google Sign-In',
                      icon: Icons.login_rounded,
                      color: const Color(0xFF4285F4),
                    ),
                    const SizedBox(height: 4),
                    _InfoBox(
                      icon: Icons.info_outline_rounded,
                      color: const Color(0xFF4285F4),
                      text: 'Get these values from Firebase Console → '
                          'Project Settings → General.',
                    ),
                    const SizedBox(height: 16),

                    const PropLabel('Web Client ID'),
                    _HintField(
                      ctrl: _clientIdCtrl,
                      hint: '123456789-xxxx.apps.googleusercontent.com',
                      onChanged: (v) => _update(el.copyWith(webClientId: v)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Firebase Console → Authentication → Sign-in method → '
                      'Google → Web SDK configuration',
                      style: GoogleFonts.inter(
                          color: AppTheme.textMuted, fontSize: 10),
                    ),
                    const SizedBox(height: 16),

                    const PropLabel('Firebase Project ID'),
                    _HintField(
                      ctrl: _projectIdCtrl,
                      hint: 'my-app-12345',
                      onChanged: (v) => _update(el.copyWith(firebaseProjectId: v)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Firebase Console → Project Settings → Project ID',
                      style: GoogleFonts.inter(
                          color: AppTheme.textMuted, fontSize: 10),
                    ),
                    const SizedBox(height: 16),

                    _InfoBox(
                      icon: Icons.checklist_rounded,
                      color: Colors.greenAccent,
                      text: 'Also add firebase_auth, google_sign_in to '
                          'pubspec.yaml and enable Google sign-in in Firebase '
                          'Authentication console.',
                    ),
                  ],
                ),

                // ── Style tab ───────────────────────────────────
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    const PropLabel('Button Text'),
                    TextField(
                      controller: _buttonTextCtrl,
                      style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                      onChanged: (v) => _update(el.copyWith(buttonText: v)),
                      decoration: const InputDecoration(hintText: 'Sign in with Google'),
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
                    TextField(
                      controller: _fontSizeCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
                      onChanged: (v) {
                        final d = double.tryParse(v);
                        if (d != null) _update(el.copyWith(fontSize: d));
                      },
                      decoration: const InputDecoration(hintText: 'px'),
                    ),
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
                            if (d != null && d >= 80) _update(el.copyWith(width: d));
                          },
                          decoration: const InputDecoration(hintText: 'W'),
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
                            if (d != null && d >= 32) _update(el.copyWith(height: d));
                          },
                          decoration: const InputDecoration(hintText: 'H'),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // Live preview
                    const PropLabel('Preview'),
                    _GoogleButtonPreview(el: el),
                  ],
                ),

                // ── Function tab ─────────────────────────────────
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    PanelHeader(
                      label: 'After Login',
                      icon: Icons.account_tree_rounded,
                      color: const Color(0xFF5CFFB4),
                    ),
                    const SizedBox(height: 12),

                    const PropLabel('On Success'),
                    PropDropdown<GoogleLoginActionType>(
                      value: el.action.type,
                      items: GoogleLoginActionType.values,
                      itemLabel: (t) {
                        switch (t) {
                          case GoogleLoginActionType.navigate:   return 'Navigate to screen';
                          case GoogleLoginActionType.customCode: return 'Custom code';
                        }
                      },
                      onChanged: (t) =>
                          _update(el.copyWith(action: el.action.copyWith(type: t))),
                    ),
                    const SizedBox(height: 16),

                    if (el.action.type == GoogleLoginActionType.navigate) ...[
                      const PropLabel('Target Screen'),
                      PropDropdown<String?>(
                        value: el.action.targetScreenId,
                        items: [
                          null,
                          ...screens
                              .where((s) => s.id != state.activeScreen?.id)
                              .map((s) => s.id),
                        ],
                        itemLabel: (id) {
                          if (id == null) return '— Select screen —';
                          final s = screens.firstWhere((s) => s.id == id,
                              orElse: () => screens.first);
                          return s.name;
                        },
                        onChanged: (id) => _update(
                            el.copyWith(action: el.action.copyWith(targetScreenId: id))),
                      ),
                      const SizedBox(height: 10),
                      _InfoBox(
                        icon: Icons.bolt_rounded,
                        color: AppTheme.textMuted,
                        text:
                            'User will be pushed to the selected screen after '
                            'successful Google authentication.',
                      ),
                    ],

                    if (el.action.type == GoogleLoginActionType.customCode) ...[
                      const PropLabel('Dart Code  (runs after login)'),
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
                          onChanged: (v) => _update(
                              el.copyWith(action: el.action.copyWith(customCode: v))),
                          decoration: const InputDecoration(
                            hintText:
                                '// user is a firebase User object\n'
                                'print(user.email);\n',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You have access to context, Navigator, and user '
                        '(firebase_auth User).',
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

// ── Helpers ────────────────────────────────────────────────────────
class _HintField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final ValueChanged<String> onChanged;
  const _HintField({required this.ctrl, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      style: GoogleFonts.sourceCodePro(color: AppTheme.textPri, fontSize: 12),
      onChanged: onChanged,
      decoration: InputDecoration(hintText: hint),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _InfoBox({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 11)),
        ),
      ]),
    );
  }
}

class _GoogleButtonPreview extends StatelessWidget {
  final GoogleLoginElement el;
  const _GoogleButtonPreview({required this.el});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Center(
        child: Container(
          width: el.width.clamp(100, 320),
          height: el.height.clamp(36, 64),
          decoration: BoxDecoration(
            color: el.backgroundColor,
            borderRadius: BorderRadius.circular(el.borderRadius),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Google "G" logo mark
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
        ),
      ),
    );
  }
}
