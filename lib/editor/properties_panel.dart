// ─────────────────────────────────────────────────────────────
//  Properties Panel — routes to the correct element panel
//  based on which element is selected on the canvas.
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../elements/text_element.dart';
import '../elements/button_element.dart';
import '../elements/image_element.dart';
import 'image_properties.dart';
import '../elements/container_element.dart';
import '../elements/google_login_element.dart';

class PropertiesPanel extends StatelessWidget {
  const PropertiesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final el = state.selectedElement;

    if (el == null) return const _NoSelection();
    if (el is TextElement)   return TextProperties(el: el);
    if (el is ButtonElement) return ButtonProperties(el: el);
    if (el is ImageElement)  return ImageProperties(el: el);
    if (el is ContainerElement) return ContainerProperties(el: el);
    if (el is GoogleLoginElement) return GoogleLoginProperties(el: el);
    return const _NoSelection();
  }
}

// ── Empty state ────────────────────────────────────────────────────
class _NoSelection extends StatelessWidget {
  const _NoSelection();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.touch_app_rounded,
                color: AppTheme.textMuted, size: 32),
            const SizedBox(height: 12),
            Text('Select an element',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textMuted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
