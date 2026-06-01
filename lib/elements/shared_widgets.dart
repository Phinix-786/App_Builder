// ─────────────────────────────────────────────────────────────
//  Shared property panel widgets used across all element editors
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../theme/app_theme.dart';

// ── Section divider ────────────────────────────────────────────────
class SectionDivider extends StatelessWidget {
  final String label;
  const SectionDivider({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 3, height: 14,
        decoration: BoxDecoration(
          color: const Color(0xFFFF9F5C),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 8),
      Text(label,
          style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textPri,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2)),
      const SizedBox(width: 10),
      Expanded(child: Container(height: 1, color: AppTheme.border)),
    ]);
  }
}

// ── Panel header ───────────────────────────────────────────────────
class PanelHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const PanelHeader({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, color: color, size: 15),
      ),
      const SizedBox(width: 8),
      Text(label,
          style: GoogleFonts.spaceGrotesk(
              color: AppTheme.textPri,
              fontSize: 14,
              fontWeight: FontWeight.w700)),
    ]);
  }
}

// ── Property label ─────────────────────────────────────────────────
class PropLabel extends StatelessWidget {
  final String text;
  const PropLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(text,
          style: GoogleFonts.inter(
              color: AppTheme.textSec,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4)),
    );
  }
}

// ── Style toggle (B / I / U) ───────────────────────────────────────
class StyleToggle extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool bold;
  final bool italic;
  final bool underline;
  const StyleToggle({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.bold = false,
    this.italic = false,
    this.underline = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 32, height: 36,
        decoration: BoxDecoration(
          color: active ? AppTheme.accentGlow : AppTheme.surfaceAlt,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: active ? AppTheme.accent : AppTheme.border),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: GoogleFonts.inter(
                color: active ? AppTheme.accent : AppTheme.textSec,
                fontSize: 13,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                fontStyle: italic ? FontStyle.italic : FontStyle.normal,
                decoration: underline
                    ? TextDecoration.underline
                    : TextDecoration.none,
                decorationColor:
                    active ? AppTheme.accent : AppTheme.textSec)),
      ),
    );
  }
}

// ── Text alignment row ─────────────────────────────────────────────
class AlignRow extends StatelessWidget {
  final TextAlign current;
  final Function(TextAlign) onChanged;
  const AlignRow({super.key, required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final options = [
      (TextAlign.left, Icons.format_align_left_rounded),
      (TextAlign.center, Icons.format_align_center_rounded),
      (TextAlign.right, Icons.format_align_right_rounded),
      (TextAlign.justify, Icons.format_align_justify_rounded),
    ];
    return Row(
      children: options.map((opt) {
        final active = current == opt.$1;
        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: GestureDetector(
            onTap: () => onChanged(opt.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: active ? AppTheme.accentGlow : AppTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: active ? AppTheme.accent : AppTheme.border),
              ),
              alignment: Alignment.center,
              child: Icon(opt.$2,
                  color: active ? AppTheme.accent : AppTheme.textSec,
                  size: 16),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Color picker ───────────────────────────────────────────────────
class ColorPickerField extends StatelessWidget {
  final Color color;
  final Function(Color) onChanged;
  const ColorPickerField({
    super.key,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPicker(context),
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(children: [
          const SizedBox(width: 8),
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '#${color.value.toRadixString(16).toUpperCase().padLeft(8, '0').substring(2)}',
            style: GoogleFonts.sourceCodePro(
                color: AppTheme.textPri, fontSize: 12),
          ),
          const Spacer(),
          const Icon(Icons.colorize_rounded,
              color: AppTheme.textMuted, size: 14),
          const SizedBox(width: 8),
        ]),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    Color current = color;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppTheme.border)),
        title: Text('Pick a color',
            style: GoogleFonts.spaceGrotesk(
                color: AppTheme.textPri, fontSize: 16,
                fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: color,
            onColorChanged: (c) => current = c,
            enableAlpha: false,
            labelTypes: const [],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.inter(color: AppTheme.textSec)),
          ),
          ElevatedButton(
            onPressed: () {
              onChanged(current);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Apply',
                style: GoogleFonts.spaceGrotesk(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── Generic dropdown ───────────────────────────────────────────────
class PropDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final Function(T) onChanged;
  const PropDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        dropdownColor: AppTheme.surfaceAlt,
        style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 13),
        icon: const Icon(Icons.keyboard_arrow_down_rounded,
            color: AppTheme.textSec, size: 16),
        items: items
            .map((i) => DropdownMenuItem<T>(
                  value: i,
                  child: Text(itemLabel(i),
                      style: GoogleFonts.inter(
                          color: AppTheme.textPri, fontSize: 13)),
                ))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

// ── Numeric text field ─────────────────────────────────────────────
class NumField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final Function(double) onChanged;
  const NumField({
    super.key,
    required this.label,
    required this.ctrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 12),
      onChanged: (v) {
        final d = double.tryParse(v);
        if (d != null) onChanged(d);
      },
      decoration: InputDecoration(
        labelText: label,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
    );
  }
}
