// ─────────────────────────────────────────────────────────────
//  Google Login Codegen — generates a StatefulWidget that
//  performs Firebase Google Sign-In (opens browser OAuth flow),
//  then navigates or runs custom code on success.
// ─────────────────────────────────────────────────────────────
import '../elements/google_login_element.dart';
import '../models/models.dart';
import 'codegen_helpers.dart';

// Returns the Positioned(...) snippet for use inside the screen's Stack.
String generateGoogleLoginWidget(
  GoogleLoginElement el,
  AppProject project, {
  double designW = 1280,
  double designH = 800,
}) {
  final className = '_GLogin_${el.id.replaceAll('-', '_')}';
  return '''
          Positioned(
            left: sw * ${(el.x / designW).toStringAsFixed(6)},
            top: sh * ${(el.y / designH).toStringAsFixed(6)},
            width: sw * ${(el.width / designW).toStringAsFixed(6)},
            height: sh * ${(el.height / designH).toStringAsFixed(6)},
            child: $className(sw: sw, sh: sh),
          ),''';
}

// Returns the private StatefulWidget class emitted at the bottom of the screen file.
String generateGoogleLoginClass(
  GoogleLoginElement el,
  AppProject project,
  AppScreen screen, {
  double designW = 1280,
  double designH = 800,
}) {
  final className = '_GLogin_${el.id.replaceAll('-', '_')}';
  final bgHex  = codegenColorToHex(el.backgroundColor);
  final fgHex  = codegenColorToHex(el.textColor);
  final label  = codegenEscapeString(el.buttonText);
  final radius = el.borderRadius.toStringAsFixed(1);
  final fsFrac = (el.fontSize / designW).toStringAsFixed(6);
  final webClientId = codegenEscapeString(el.webClientId);

  // Build post-login action code
  final String actionCode;
  switch (el.action.type) {
    case GoogleLoginActionType.navigate:
      if (el.action.targetScreenId != null) {
        final targetScreen = project.screens
            .where((s) => s.id == el.action.targetScreenId)
            .cast<AppScreen?>()
            .firstWhere((_) => true, orElse: () => null);
        if (targetScreen != null) {
          final routeName = '/${codegenSnakeCase(targetScreen.name)}';
          actionCode = '''
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '$routeName');''';
        } else {
          actionCode = '// target screen not found';
        }
      } else {
        actionCode = '// no target screen selected';
      }
      break;
    case GoogleLoginActionType.customCode:
      actionCode = el.action.customCode.isEmpty
          ? '// custom code here'
          : el.action.customCode;
      break;
  }

  return '''

class $className extends StatefulWidget {
  final double sw, sh;
  const $className({super.key, required this.sw, required this.sh});
  @override
  State<$className> createState() => _${className}State();
}

class _${className}State extends State<$className> {
  bool _loading = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() { _loading = true; _error = null; });
    try {
      final googleSignInArgs = GoogleSignInArgs(
        clientId: '$webClientId',
        redirectUri: 'https://\${FirebaseAuth.instance.app.options.authDomain}/__/auth/handler',
        scope: 'email profile',
      );
      final result = await DesktopWebviewAuth.signIn(googleSignInArgs);
      if (result == null) {
        setState(() => _loading = false);
        return;
      }
      final credential = GoogleAuthProvider.credential(
        accessToken: result.accessToken,
        idToken: result.idToken,
      );
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        setState(() { _error = 'Sign-in failed.'; _loading = false; });
        return;
      }
      $actionCode
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sw = widget.sw;
    final sh = widget.sh;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: sw * ${(el.width / designW).toStringAsFixed(6)},
          height: sh * ${(el.height / designH).toStringAsFixed(6)},
          child: ElevatedButton(
            onPressed: _loading ? null : _signIn,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF$bgHex),
              foregroundColor: const Color(0xFF$fgHex),
              elevation: 2,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular($radius),
                side: const BorderSide(color: Color(0xFFDADADA)),
              ),
              padding: EdgeInsets.zero,
            ),
            child: _loading
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Row(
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
                              fontWeight: FontWeight.w700,
                            )),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$label',
                        style: TextStyle(
                          fontSize: sw * $fsFrac,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF$fgHex),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: sw * ${(11.0 / designW).toStringAsFixed(6)},
              ),
            ),
          ),
      ],
    );
  }
}
''';
}
