// ─────────────────────────────────────────────────────────────
//  ImageProperties — properties panel for ImageElement.
//  Tabs: Solid colour | Gradient | Image
// ─────────────────────────────────────────────────────────────
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart';
import '../theme/app_theme.dart';
import '../elements/shared_widgets.dart';
import '../state/app_state.dart';
import '../elements/image_element.dart';
import 'canvas_widget.dart' show kPlatformCanvasSizes;

class ImageProperties extends StatelessWidget {
  final ImageElement el;
  const ImageProperties({super.key, required this.el});

  void _update(BuildContext context, ImageElement updated) {
    context.read<AppState>().updateElement(updated);
  }

  @override
  Widget build(BuildContext context) {
    // Tab is always driven from the element's actual fillType — no local state,
    // no didUpdateWidget, no setState — eliminates the _dependents.isEmpty crash.
    final tab = el.fillType;

    return Container(
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Row(
              children: [
                const Icon(Icons.wallpaper_rounded,
                    color: Color(0xFFFF9F5C), size: 15),
                const SizedBox(width: 8),
                Text('Background',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPri,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          const SizedBox(height: 10),

          // ── Fill-type tabs ───────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                _TabBtn(
                    label: 'Solid',
                    icon: Icons.circle,
                    active: tab == BgFillType.solid,
                    onTap: () => _update(context, el.copyWith(fillType: BgFillType.solid))),
                const SizedBox(width: 4),
                _TabBtn(
                    label: 'Gradient',
                    icon: Icons.gradient_rounded,
                    active: tab == BgFillType.gradient,
                    onTap: () => _update(context, el.copyWith(fillType: BgFillType.gradient))),
                const SizedBox(width: 4),
                _TabBtn(
                    label: 'Image',
                    icon: Icons.image_rounded,
                    active: tab == BgFillType.image,
                    onTap: () => _update(context, el.copyWith(fillType: BgFillType.image))),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppTheme.border),
          const SizedBox(height: 6),

          // ── Panel body ───────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: tab == BgFillType.solid
                  ? _SolidPanel(el: el, onUpdate: (u) => _update(context, u))
                  : tab == BgFillType.gradient
                      ? _GradientPanel(el: el, onUpdate: (u) => _update(context, u))
                      : _ImagePanel(el: el, onUpdate: (u) => _update(context, u)),
            ),
          ),

          // ── Fill Screen toggle ───────────────────────────
          const Divider(height: 1, color: AppTheme.border),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.fullscreen_rounded,
                    color: AppTheme.textSec, size: 15),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Fill Screen',
                      style: GoogleFonts.inter(
                          color: AppTheme.textPri,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                ),
                Transform.scale(
                  scale: 0.75,
                  child: Switch(
                    value: el.fillScreen,
                    onChanged: (v) {
                      final platform = context.read<AppState>().activeProject?.platform ?? 'windows';
                      final cs = kPlatformCanvasSizes[platform] ?? kPlatformCanvasSizes['windows']!;
                      if (v) {
                        _update(context, el.copyWith(
                          fillScreen: true, x: 0, y: 0,
                          width: cs.width, height: cs.height,
                        ));
                      } else {
                        final newW = cs.width * 0.6;
                        final newH = cs.height * 0.6;
                        _update(context, el.copyWith(
                          fillScreen: false,
                          x: (cs.width - newW) / 2,
                          y: (cs.height - newH) / 2,
                          width: newW, height: newH,
                        ));
                      }
                    },
                    activeColor: AppTheme.accent,
                    trackColor: WidgetStateProperty.resolveWith((states) =>
                        states.contains(WidgetState.selected)
                            ? AppTheme.accent.withOpacity(0.3)
                            : AppTheme.surfaceAlt),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tab button ────────────────────────────────────────────────────
class _TabBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _TabBtn(
      {required this.label,
      required this.icon,
      required this.active,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: active ? AppTheme.accent.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
                color: active ? AppTheme.accent : AppTheme.border, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 12,
                  color: active ? AppTheme.accent : AppTheme.textMuted),
              const SizedBox(width: 4),
              Text(label,
                  style: GoogleFonts.inter(
                      color: active ? AppTheme.accent : AppTheme.textMuted,
                      fontSize: 11,
                      fontWeight:
                          active ? FontWeight.w600 : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Solid panel ───────────────────────────────────────────────────
class _SolidPanel extends StatelessWidget {
  final ImageElement el;
  final void Function(ImageElement) onUpdate;
  const _SolidPanel({required this.el, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Label('Colour'),
        const SizedBox(height: 6),
        ColorPickerField(
          color: el.solidColor,
          onChanged: (c) => onUpdate(el.copyWith(solidColor: c)),
        ),
      ],
    );
  }
}

// ── Gradient panel ────────────────────────────────────────────────
class _GradientPanel extends StatelessWidget {
  final ImageElement el;
  final void Function(ImageElement) onUpdate;
  const _GradientPanel({required this.el, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Color list
        _Label('Colours'),
        const SizedBox(height: 6),
        ...el.gradientColors.asMap().entries.map((entry) {
          final i = entry.key;
          final c = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: ColorPickerField(
                    color: c,
                    onChanged: (newC) {
                      final updated = List<Color>.from(el.gradientColors);
                      updated[i] = newC;
                      onUpdate(el.copyWith(gradientColors: updated));
                    },
                  ),
                ),
                if (el.gradientColors.length > 2)
                  GestureDetector(
                    onTap: () {
                      final updated = List<Color>.from(el.gradientColors)
                        ..removeAt(i);
                      onUpdate(el.copyWith(gradientColors: updated));
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.remove_circle_outline,
                          color: Colors.redAccent, size: 16),
                    ),
                  ),
              ],
            ),
          );
        }),
        // Add colour button
        GestureDetector(
          onTap: () {
            final updated = List<Color>.from(el.gradientColors)
              ..add(const Color(0xFF6C63FF));
            onUpdate(el.copyWith(gradientColors: updated));
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
              border: Border.all(
                  color: AppTheme.border, style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, color: AppTheme.textSec, size: 14),
                const SizedBox(width: 4),
                Text('Add colour',
                    style: GoogleFonts.inter(
                        color: AppTheme.textSec, fontSize: 12)),
              ],
            ),
          ),
        ),

        // Direction
        _Label('Direction'),
        const SizedBox(height: 6),
        _DirectionPicker(
          value: el.gradientDirection,
          onChanged: (d) => onUpdate(el.copyWith(gradientDirection: d)),
        ),
        const SizedBox(height: 12),

        // Animate toggle
        _ToggleRow(
          label: 'Animate gradient',
          value: el.animateGradient,
          onChanged: (v) => onUpdate(el.copyWith(animateGradient: v)),
        ),
      ],
    );
  }
}

// ── Image panel ───────────────────────────────────────────────────
class _ImagePanel extends StatelessWidget {
  final ImageElement el;
  final void Function(ImageElement) onUpdate;
  const _ImagePanel({required this.el, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (el.imagePath != null) ...[
          _Label('Current image'),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(el.imagePath!),
              height: 100,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 100,
                color: AppTheme.surfaceAlt,
                child: const Center(
                    child: Icon(Icons.broken_image,
                        color: Colors.white54)),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        _ActionButton(
          icon: Icons.upload_file_rounded,
          label: el.imagePath == null ? 'Choose image' : 'Replace image',
          color: AppTheme.accent,
          onTap: () async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.image,
              allowMultiple: false,
            );
            if (result != null && result.files.single.path != null) {
              final srcPath = result.files.single.path!;
              // Try to copy image into project's assets/images/ immediately
              String finalPath = srcPath;
              try {
                final state = context.read<AppState>();
                final proj = state.activeProject;
                if (proj != null) {
                  final assetsPath = await state.ensureAssetsDir(proj);
                  if (assetsPath != null) {
                    final fileName = p.basename(srcPath);
                    final dest = p.join(assetsPath, fileName);
                    await File(srcPath).copy(dest);
                    finalPath = dest;
                  }
                }
              } catch (_) {}
              onUpdate(el.copyWith(imagePath: finalPath));
            }
          },
        ),
        if (el.imagePath != null) ...[
          const SizedBox(height: 6),
          _ActionButton(
            icon: Icons.delete_outline_rounded,
            label: 'Remove image',
            color: Colors.redAccent,
            onTap: () => onUpdate(el.copyWith(clearImage: true)),
          ),
        ],
      ],
    );
  }
}

// ── Direction picker ──────────────────────────────────────────────
class _DirectionPicker extends StatelessWidget {
  final GradientDirection value;
  final void Function(GradientDirection) onChanged;
  const _DirectionPicker({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const dirs = [
      (GradientDirection.toUp, Icons.arrow_upward_rounded, 'Up'),
      (GradientDirection.toDown, Icons.arrow_downward_rounded, 'Down'),
      (GradientDirection.toLeft, Icons.arrow_back_rounded, 'Left'),
      (GradientDirection.toRight, Icons.arrow_forward_rounded, 'Right'),
    ];
    return Row(
      children: dirs.map((d) {
        final active = value == d.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(d.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: active
                    ? AppTheme.accent.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: active ? AppTheme.accent : AppTheme.border),
              ),
              child: Column(
                children: [
                  Icon(d.$2,
                      size: 14,
                      color: active ? AppTheme.accent : AppTheme.textMuted),
                  const SizedBox(height: 2),
                  Text(d.$3,
                      style: GoogleFonts.inter(
                          color:
                              active ? AppTheme.accent : AppTheme.textMuted,
                          fontSize: 9)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}


// ── Helpers ───────────────────────────────────────────────────────
class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.inter(
          color: AppTheme.textSec,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4));
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final void Function(bool) onChanged;
  const _ToggleRow(
      {required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: Text(label,
                style: GoogleFonts.inter(
                    color: AppTheme.textPri, fontSize: 13))),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.accent,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.inter(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}