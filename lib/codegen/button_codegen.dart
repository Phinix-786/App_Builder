// Button Codegen — generates Dart widget code for ButtonElement,
// including animations, all action types (navigate, custom code, none).
import '../elements/button_element.dart';
import '../models/models.dart' show AppProject;
import 'codegen_helpers.dart';

// Returns the Positioned(...) snippet for use inside the screen's Stack.
String generateButtonWidget(ButtonElement el, AppProject project,
    {double designW = 1280, double designH = 800}) {
  final bgHex = codegenColorToHex(el.backgroundColor);
  final fgHex = codegenColorToHex(el.textColor);
  final label = codegenEscapeString(el.label);
  final onPressed = generateButtonAction(el, project);
  final hasAnim = el.animationType != ButtonAnimationType.none;
  final className = '_AnimBtn_${el.id.replaceAll('-', '_')}';

  final String childWidget;
  if (hasAnim) {
    childWidget = '$className()';
  } else {
    childWidget = '''ElevatedButton(
              onPressed: () {
                $onPressed
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF$bgHex),
                foregroundColor: const Color(0xFF$fgHex),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(${el.borderRadius}),
                ),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                '$label',
                style: TextStyle(
                  fontSize: sw * ${(el.fontSize / designW).toStringAsFixed(6)},
                  fontWeight: ${el.isBold ? 'FontWeight.bold' : 'FontWeight.normal'},
                ),
              ),
            )''';
  }

  return '''
          Positioned(
            left: sw * ${(el.x / designW).toStringAsFixed(6)},
            top: sh * ${(el.y / designH).toStringAsFixed(6)},
            width: sw * ${(el.width / designW).toStringAsFixed(6)},
            height: sh * ${(el.height / designH).toStringAsFixed(6)},
            child: $childWidget,
          ),''';
}

// Returns a private StatefulWidget class that plays the entry animation.
// Returns empty string when animationType == none.
String generateButtonAnimationClass(ButtonElement el, AppProject project,
    {double designW = 1280, double designH = 800}) {
  if (el.animationType == ButtonAnimationType.none) return '';

  final bgHex = codegenColorToHex(el.backgroundColor);
  final fgHex = codegenColorToHex(el.textColor);
  final label = codegenEscapeString(el.label);
  final onPressed = generateButtonAction(el, project);
  final durationMs = (el.animationDuration * 1000).round();
  final delayMs = (el.animationDelay * 1000).round();
  final className = '_AnimBtn_${el.id.replaceAll('-', '_')}';

  final String transitionCode;
  switch (el.animationType) {
    case ButtonAnimationType.fadeIn:
      transitionCode =
          'FadeTransition(opacity: CurvedAnimation(parent: _ctrl, curve: Curves.easeIn), child: _btn)';
      break;
    case ButtonAnimationType.fadeOut:
      transitionCode =
          'FadeTransition(opacity: Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)), child: _btn)';
      break;
    case ButtonAnimationType.slideInLeft:
      transitionCode =
          "SlideTransition(position: Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)), child: _btn)";
      break;
    case ButtonAnimationType.slideInRight:
      transitionCode =
          "SlideTransition(position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)), child: _btn)";
      break;
    case ButtonAnimationType.slideInUp:
      transitionCode =
          "SlideTransition(position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)), child: _btn)";
      break;
    case ButtonAnimationType.slideInDown:
      transitionCode =
          "SlideTransition(position: Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)), child: _btn)";
      break;
    case ButtonAnimationType.popUp:
      transitionCode =
          'ScaleTransition(scale: CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut), child: _btn)';
      break;
    case ButtonAnimationType.zoomIn:
      transitionCode =
          'FadeTransition(opacity: CurvedAnimation(parent: _ctrl, curve: Curves.easeIn), child: ScaleTransition(scale: Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)), child: _btn))';
      break;
    case ButtonAnimationType.bounce:
      transitionCode = '''AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          final t = _ctrl.value;
          final dy = t < 0.5 ? -8 * t * 2 : -8 * (1 - (t - 0.5) * 2);
          return Transform.translate(offset: Offset(0, dy), child: _btn);
        },
      )''';
      break;
    case ButtonAnimationType.none:
      return '';
  }

  return '''

class $className extends StatefulWidget {
  const $className({super.key});
  @override
  State<$className> createState() => _${className}State();
}

class _${className}State extends State<$className>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: $durationMs),
    );
    Future.delayed(const Duration(milliseconds: $delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _btn = ElevatedButton(
      onPressed: () {
        $onPressed
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF$bgHex),
        foregroundColor: const Color(0xFF$fgHex),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(${el.borderRadius}),
        ),
        padding: EdgeInsets.zero,
      ),
      child: const Text(
        '$label',
        style: TextStyle(
          fontWeight: ${el.isBold ? 'FontWeight.bold' : 'FontWeight.normal'},
        ),
      ),
    );
    return $transitionCode;
  }
}
''';
}

// Returns the Dart code that runs inside onPressed: () { ... }
String generateButtonAction(ButtonElement el, AppProject project) {
  switch (el.action.type) {
    case ButtonActionType.navigate:
      if (el.action.targetScreenId == null) return '// No target screen';
      final target = project.screens.firstWhere(
          (s) => s.id == el.action.targetScreenId,
          orElse: () => project.screens.first);
      final targetClass = '${codegenClassName(target.name)}Screen';
      return '''Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => $targetClass(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );''';
    case ButtonActionType.customCode:
      return el.action.customCode.isEmpty
          ? '// Custom code here'
          : el.action.customCode;
    case ButtonActionType.none:
      return '// No action';
  }
}
