import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../state/app_state.dart';
import '../../../models/models.dart';
import 'canvas_widget.dart';
import 'element_panel.dart';
import 'properties_panel.dart';

class ScreenEditorPage extends StatefulWidget {
  const ScreenEditorPage({super.key});

  @override
  State<ScreenEditorPage> createState() => _ScreenEditorPageState();
}

class _ScreenEditorPageState extends State<ScreenEditorPage> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final screen = state.activeScreen;
    if (screen == null) return const SizedBox();

    final isDesktop = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(
        children: [
          _EditorTopBar(screen: screen),
          Expanded(
            child: isDesktop
                ? _DesktopLayout(screen: screen)
                : _MobileLayout(screen: screen),
          ),
        ],
      ),
    );
  }
}

// ── Top bar ───────────────────────────────────────────────────────
class _EditorTopBar extends StatelessWidget {
  final AppScreen screen;
  const _EditorTopBar({required this.screen});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final project = state.activeProject;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppTheme.textSec, size: 15),
            onPressed: () {
              Navigator.pop(context);
              // Deselect after pop to avoid notifyListeners during dispose
              Future.microtask(() => state.selectElement(null));
            },
          ),
          // Breadcrumb
          Text(project?.name ?? '',
              style: GoogleFonts.inter(
                  color: AppTheme.textSec, fontSize: 13)),
          const Icon(Icons.chevron_right_rounded,
              color: AppTheme.textMuted, size: 16),
          Text(screen.name,
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.textPri,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const Spacer(),

          // Zoom controls
          _ZoomControl(),

          const SizedBox(width: 8),

          // Grid toggle
          _ToggleIconButton(
            icon: Icons.grid_4x4_rounded,
            active: state.showGrid,
            tooltip: 'Toggle grid',
            onTap: () => state.toggleGrid(),
          ),
          const SizedBox(width: 4),

          // Delete selected
          if (state.selectedElement != null)
            _ToggleIconButton(
              icon: Icons.delete_outline_rounded,
              active: false,
              tooltip: 'Delete element',
              onTap: () =>
                  state.deleteElement(state.selectedElement!.id),
              color: AppTheme.error,
            ),

          const SizedBox(width: 8),
          // Screen tabs
          if (project != null) _ScreenTabs(project: project),
        ],
      ),
    );
  }
}

class _ZoomControl extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomBtn(
            icon: Icons.remove_rounded,
            onTap: () =>
                state.setCanvasScale(state.canvasScale - 0.1),
          ),
          Container(
            width: 48,
            alignment: Alignment.center,
            child: Text(
              '${(state.canvasScale * 100).round()}%',
              style: GoogleFonts.inter(
                  color: AppTheme.textSec, fontSize: 11),
            ),
          ),
          _ZoomBtn(
            icon: Icons.add_rounded,
            onTap: () =>
                state.setCanvasScale(state.canvasScale + 0.1),
          ),
        ],
      ),
    );
  }
}

class _ZoomBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ZoomBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Icon(icon, color: AppTheme.textSec, size: 14),
      ),
    );
  }
}

class _ToggleIconButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;
  const _ToggleIconButton({
    required this.icon,
    required this.active,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: active ? AppTheme.accentGlow : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon,
              color: color ??
                  (active ? AppTheme.accent : AppTheme.textSec),
              size: 16),
        ),
      ),
    );
  }
}

class _ScreenTabs extends StatelessWidget {
  final AppProject project;
  const _ScreenTabs({required this.project});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: project.screens.map((s) {
          final active = state.activeScreen?.id == s.id;
          return GestureDetector(
            onTap: () => state.selectScreen(s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(left: 4),
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: active
                    ? AppTheme.accentGlow
                    : AppTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: active
                        ? AppTheme.accent
                        : AppTheme.border),
              ),
              child: Text(s.name,
                  style: GoogleFonts.inter(
                      color: active
                          ? AppTheme.accent
                          : AppTheme.textSec,
                      fontSize: 12,
                      fontWeight: active
                          ? FontWeight.w600
                          : FontWeight.w400)),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Desktop layout: left panel | canvas | right panel ─────────────
class _DesktopLayout extends StatelessWidget {
  final AppScreen screen;
  const _DesktopLayout({required this.screen});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left: element palette
        SizedBox(
          width: 200,
          child: ElementPanel(screen: screen),
        ),
        const VerticalDivider(
            width: 1, color: AppTheme.border),

        // Center: canvas
        Expanded(child: EditorCanvas(screen: screen, platform: context.read<AppState>().activeProject?.platform ?? 'windows')),

        const VerticalDivider(
            width: 1, color: AppTheme.border),

        // Right: properties
        SizedBox(
          width: 260,
          child: PropertiesPanel(),
        ),
      ],
    );
  }
}

// ── Mobile layout: bottom sheet panels ────────────────────────────
class _MobileLayout extends StatelessWidget {
  final AppScreen screen;
  const _MobileLayout({required this.screen});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: EditorCanvas(screen: screen, platform: context.read<AppState>().activeProject?.platform ?? 'windows')),
        Container(
          height: 56,
          color: AppTheme.surface,
          child: Row(
            children: [
              Expanded(
                child: _MobileTab(
                  label: 'Elements',
                  icon: Icons.widgets_rounded,
                  onTap: () => showModalBottomSheet(
                    context: context,
                    backgroundColor: AppTheme.surface,
                    builder: (_) => SizedBox(
                        height: 300,
                        child: ElementPanel(screen: screen)),
                  ),
                ),
              ),
              const VerticalDivider(
                  width: 1, color: AppTheme.border),
              Expanded(
                child: _MobileTab(
                  label: 'Properties',
                  icon: Icons.tune_rounded,
                  onTap: () => showModalBottomSheet(
                    context: context,
                    backgroundColor: AppTheme.surface,
                    isScrollControlled: true,
                    builder: (_) => SizedBox(
                        height: 400,
                        child: PropertiesPanel()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _MobileTab({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.textSec, size: 20),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.inter(
                  color: AppTheme.textSec, fontSize: 11)),
        ],
      ),
    );
  }
}