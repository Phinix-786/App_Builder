import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../models/models.dart';

class ElementPanel extends StatelessWidget {
  final AppScreen screen;
  const ElementPanel({super.key, required this.screen});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Text('Elements',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textSec,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8)),
          ),
          const Divider(height: 1, color: AppTheme.border),
          const SizedBox(height: 8),
          _Section(
            label: 'Basic',
            items: [
              _ElementItem(
                type: ElementType.text,
                icon: Icons.text_fields_rounded,
                label: 'Text',
                color: const Color(0xFF5C9EFF),
              ),
              _ElementItem(
                type: ElementType.button,
                icon: Icons.smart_button_rounded,
                label: 'Button',
                color: const Color(0xFF5CFFB4),
              ),
              _ElementItem(
                type: ElementType.image,
                icon: Icons.wallpaper_rounded,
                label: 'Background',
                color: const Color(0xFFFF9F5C),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Section(
            label: 'Layout',
            items: [
              _ElementItem(
                type: ElementType.container,
                icon: Icons.view_agenda_rounded,
                label: 'Container',
                color: const Color(0xFFB47CFF),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Section(
            label: 'Authentication',
            items: [
              _ElementItem(
                type: ElementType.googleLogin,
                icon: Icons.login_rounded,
                label: 'Google Login',
                color: const Color(0xFF4285F4),
                badge: 'G',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String label;
  final List<_ElementItem> items;
  const _Section({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
          child: Text(label,
              style: GoogleFonts.inter(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                  letterSpacing: 0.8)),
        ),
        ...items,
      ],
    );
  }
}

class _ElementItem extends StatefulWidget {
  final ElementType type;
  final IconData icon;
  final String label;
  final Color color;
  final String? badge;
  const _ElementItem({
    required this.type,
    required this.icon,
    required this.label,
    required this.color,
    this.badge,
  });

  @override
  State<_ElementItem> createState() => _ElementItemState();
}

class _ElementItemState extends State<_ElementItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Draggable<ElementType>(
      data: widget.type,
      feedback: Material(
        color: Colors.transparent,
        child: _DragFeedback(icon: widget.icon, label: widget.label,
            color: widget.color),
      ),
      childWhenDragging: _buildTile(dimmed: true),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: _buildTile(dimmed: false),
      ),
    );
  }

  Widget _buildTile({required bool dimmed}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: dimmed
            ? Colors.transparent
            : (_hovered ? AppTheme.surfaceAlt : Colors.transparent),
        borderRadius: BorderRadius.circular(8),
        border: _hovered && !dimmed
            ? Border.all(color: AppTheme.border)
            : null,
      ),
      child: Opacity(
        opacity: dimmed ? 0.3 : 1.0,
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: widget.badge != null
                  ? Center(
                      child: Text(widget.badge!,
                          style: TextStyle(
                              color: widget.color,
                              fontSize: 14,
                              fontWeight: FontWeight.w800)),
                    )
                  : Icon(widget.icon, color: widget.color, size: 16),
            ),
            const SizedBox(width: 10),
            Text(widget.label,
                style: GoogleFonts.inter(
                    color: AppTheme.textPri, fontSize: 13)),
            const Spacer(),
            Icon(Icons.drag_indicator_rounded,
                color: AppTheme.textMuted, size: 14),
          ],
        ),
      ),
    );
  }
}

class _DragFeedback extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _DragFeedback({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.accent),
        boxShadow: [
          BoxShadow(
              color: AppTheme.accentGlow, blurRadius: 16, spreadRadius: 0)
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(label,
              style: GoogleFonts.inter(
                  color: AppTheme.textPri, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ComingSoonItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ComingSoonItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppTheme.surfaceAlt,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: AppTheme.textMuted, size: 16),
          ),
          const SizedBox(width: 10),
          Text(label,
              style: GoogleFonts.inter(
                  color: AppTheme.textMuted, fontSize: 13)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.surfaceAlt,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.border),
            ),
            child: Text('Soon',
                style: GoogleFonts.inter(
                    color: AppTheme.textMuted, fontSize: 9)),
          ),
        ],
      ),
    );
  }
}
