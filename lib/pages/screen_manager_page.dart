import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../state/app_state.dart';
import '../../models/models.dart';
import '../editor/screen_editor_page.dart';
import 'compile_page.dart';

class ScreenManagerPage extends StatefulWidget {
  const ScreenManagerPage({super.key});

  @override
  State<ScreenManagerPage> createState() => _ScreenManagerPageState();
}

class _ScreenManagerPageState extends State<ScreenManagerPage> {
  void _addScreen() {
    showDialog(
      context: context,
      builder: (_) => _AddScreenDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final project = state.activeProject;
    if (project == null) return const SizedBox();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(
        children: [
          // ── Top bar ───────────────────────────────────────────
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppTheme.textSec, size: 16),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.name,
                      style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textPri,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                  Text(
                    '${project.screens.length} screen${project.screens.length == 1 ? '' : 's'}',
                    style: GoogleFonts.inter(
                        color: AppTheme.textSec, fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              // Compile button
              _OutlineButton(
                label: 'Compile',
                icon: Icons.rocket_launch_rounded,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CompilePage())),
              ),
              const SizedBox(width: 12),
              // Add screen button
              _GlowButton(
                label: '+ Add Screen',
                onTap: _addScreen,
              ),
            ]),
          ),

          // ── Screen grid ───────────────────────────────────────
          Expanded(
            child: project.screens.isEmpty
                ? _EmptyScreens(onAdd: _addScreen)
                : _ScreenGrid(screens: project.screens),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────
class _EmptyScreens extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyScreens({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: AppTheme.surfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Icon(Icons.phone_android_rounded,
                color: AppTheme.textMuted, size: 32),
          ),
          const SizedBox(height: 20),
          Text('No screens yet',
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.textPri,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Add your first screen to start designing.',
              style: GoogleFonts.inter(
                  color: AppTheme.textSec, fontSize: 14)),
          const SizedBox(height: 24),
          _GlowButton(label: '+ Add Screen', onTap: onAdd),
        ],
      ),
    );
  }
}

// ── Screen grid ───────────────────────────────────────────────────
class _ScreenGrid extends StatelessWidget {
  final List<AppScreen> screens;
  const _ScreenGrid({required this.screens});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(28),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 0.6,
      ),
      itemCount: screens.length,
      itemBuilder: (ctx, i) => _ScreenCard(screen: screens[i], index: i),
    );
  }
}

class _ScreenCard extends StatefulWidget {
  final AppScreen screen;
  final int index;
  const _ScreenCard({required this.screen, required this.index});

  @override
  State<_ScreenCard> createState() => _ScreenCardState();
}

class _ScreenCardState extends State<_ScreenCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          state.selectScreen(widget.screen);
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ScreenEditorPage()));
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: _hovered ? AppTheme.accent : AppTheme.border,
                width: _hovered ? 1.5 : 1),
            boxShadow: _hovered
                ? [BoxShadow(
                    color: AppTheme.accentGlow,
                    blurRadius: 16, spreadRadius: 0)]
                : [],
          ),
          child: Column(
            children: [
              // Phone preview thumbnail
              Expanded(
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(11)),
                  child: Container(
                    color: widget.screen.backgroundColor,
                    child: Stack(
                      children: [
                        // Grid dots
                        CustomPaint(
                          painter: _DotGridPainter(),
                          child: const SizedBox.expand(),
                        ),
                        // Mini element previews
                        ...widget.screen.elements.take(5).map((el) {
                          return Positioned(
                            left: el.x * 0.25,
                            top: el.y * 0.25,
                            width: el.width * 0.25,
                            height: el.height * 0.25,
                            child: Container(
                              decoration: BoxDecoration(
                                color: el is ButtonElement
                                    ? el.backgroundColor.withOpacity(0.8)
                                    : AppTheme.accent.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              // Label
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(11)),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.screen.name,
                            style: GoogleFonts.spaceGrotesk(
                                color: AppTheme.textPri,
                                fontSize: 13,
                                fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        Text(
                          '${widget.screen.elements.length} element${widget.screen.elements.length == 1 ? '' : 's'}',
                          style: GoogleFonts.inter(
                              color: AppTheme.textSec, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  _ScreenMenu(screenId: widget.screen.id,
                      screenName: widget.screen.name),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScreenMenu extends StatelessWidget {
  final String screenId;
  final String screenName;
  const _ScreenMenu({required this.screenId, required this.screenName});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: AppTheme.surfaceAlt,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppTheme.border)),
      icon: const Icon(Icons.more_vert, color: AppTheme.textSec, size: 16),
      onSelected: (v) {
        if (v == 'rename') {
          _showRenameDialog(context, screenId, screenName);
        } else if (v == 'delete') {
          context.read<AppState>().deleteScreen(screenId);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'rename',
          child: Row(children: [
            const Icon(Icons.edit_rounded, color: AppTheme.textSec, size: 14),
            const SizedBox(width: 8),
            Text('Rename', style: GoogleFonts.inter(
                color: AppTheme.textPri, fontSize: 13)),
          ]),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(children: [
            const Icon(Icons.delete_outline, color: AppTheme.error, size: 14),
            const SizedBox(width: 8),
            Text('Delete', style: GoogleFonts.inter(
                color: AppTheme.error, fontSize: 13)),
          ]),
        ),
      ],
    );
  }

  void _showRenameDialog(
      BuildContext context, String screenId, String currentName) {
    showDialog(
      context: context,
      builder: (_) => _RenameDialog(screenId: screenId, current: currentName),
    );
  }
}

// ── Dialogs ───────────────────────────────────────────────────────
class _AddScreenDialog extends StatefulWidget {
  @override
  State<_AddScreenDialog> createState() => _AddScreenDialogState();
}

class _AddScreenDialogState extends State<_AddScreenDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: 'New Screen',
      child: TextField(
        controller: _ctrl,
        autofocus: true,
        style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 14),
        decoration: const InputDecoration(hintText: 'Screen name...'),
        onSubmitted: (_) => _submit(context),
      ),
      onConfirm: () => _submit(context),
    );
  }

  void _submit(BuildContext context) {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    context.read<AppState>().addScreen(name);
    Navigator.pop(context);
  }
}

class _RenameDialog extends StatefulWidget {
  final String screenId;
  final String current;
  const _RenameDialog({required this.screenId, required this.current});

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.current);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: 'Rename Screen',
      child: TextField(
        controller: _ctrl,
        autofocus: true,
        style: GoogleFonts.inter(color: AppTheme.textPri, fontSize: 14),
        decoration: const InputDecoration(hintText: 'Screen name...'),
        onSubmitted: (_) => _submit(context),
      ),
      onConfirm: () => _submit(context),
    );
  }

  void _submit(BuildContext context) {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    context.read<AppState>().renameScreen(widget.screenId, name);
    Navigator.pop(context);
  }
}

class _BaseDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback onConfirm;
  const _BaseDialog({
    required this.title,
    required this.child,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppTheme.border)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textPri,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              child,
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel',
                        style: GoogleFonts.inter(
                            color: AppTheme.textSec, fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                    ),
                    child: Text('Confirm',
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared buttons ────────────────────────────────────────────────
class _GlowButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _GlowButton({required this.label, required this.onTap});

  @override
  State<_GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<_GlowButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.accent, AppTheme.accentHot],
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: _hovered
                ? [BoxShadow(color: AppTheme.accentGlow, blurRadius: 16)]
                : [],
          ),
          child: Text(widget.label,
              style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _OutlineButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_OutlineButton> createState() => _OutlineButtonState();
}

class _OutlineButtonState extends State<_OutlineButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: _hovered
                ? AppTheme.surfaceAlt
                : AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: _hovered ? AppTheme.accent : AppTheme.border),
          ),
          child: Row(children: [
            Icon(widget.icon,
                color: _hovered ? AppTheme.accent : AppTheme.textSec,
                size: 15),
            const SizedBox(width: 7),
            Text(widget.label,
                style: GoogleFonts.spaceGrotesk(
                    color: _hovered ? AppTheme.accent : AppTheme.textSec,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

// ── Dot grid painter ──────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1;
    const spacing = 16.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
