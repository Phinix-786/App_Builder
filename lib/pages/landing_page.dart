import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../state/app_state.dart';
import '../../models/models.dart';
import 'create_app_page.dart';
import 'screen_manager_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: FadeTransition(
        opacity: _fade,
        child: Column(
          children: [
            _TopBar(),
            Expanded(
              child: state.projects.isEmpty
                  ? _EmptyState()
                  : _ProjectGrid(projects: state.projects),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Top bar ──────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          // Logo
          Row(children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accent, AppTheme.accentHot],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.bolt, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Text('FlutterForge',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPri,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5)),
          ]),
          const Spacer(),
          Text('v1.0.0',
              style: GoogleFonts.inter(
                  color: AppTheme.textMuted, fontSize: 12)),
          const SizedBox(width: 20),
          _GradientButton(
            label: '+ New App',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreateAppPage())),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              color: AppTheme.surfaceAlt,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.border, width: 1.5),
            ),
            child: const Icon(Icons.apps_rounded,
                color: AppTheme.textMuted, size: 40),
          ),
          const SizedBox(height: 24),
          Text('No apps yet',
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.textPri,
                  fontSize: 22,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Create your first Flutter app — no code needed.',
              style: GoogleFonts.inter(
                  color: AppTheme.textSec, fontSize: 14)),
          const SizedBox(height: 28),
          _GradientButton(
            label: 'Create App',
            large: true,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreateAppPage())),
          ),
        ],
      ),
    );
  }
}

// ── Project grid ──────────────────────────────────────────────────
class _ProjectGrid extends StatelessWidget {
  final List<AppProject> projects;
  const _ProjectGrid({required this.projects});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(28),
          sliver: SliverToBoxAdapter(
            child: Text('Your Apps',
                style: GoogleFonts.spaceGrotesk(
                    color: AppTheme.textPri,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 280,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.4,
            ),
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _ProjectCard(project: projects[i]),
              childCount: projects.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final AppProject project;
  const _ProjectCard({required this.project});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovered ? AppTheme.surfaceAlt : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: _hovered ? AppTheme.accent : AppTheme.border,
              width: _hovered ? 1.5 : 1),
          boxShadow: _hovered
              ? [BoxShadow(
                  color: AppTheme.accentGlow,
                  blurRadius: 20, spreadRadius: 0)]
              : [],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            state.openProject(widget.project);
            Navigator.push(context, MaterialPageRoute(
                builder: (_) => const ScreenManagerPage()));
          },
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.accent, AppTheme.accentHot],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        widget.project.name.isNotEmpty
                            ? widget.project.name[0].toUpperCase() : '?',
                        style: GoogleFonts.spaceGrotesk(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _CardMenu(projectId: widget.project.id),
                ]),
                const Spacer(),
                Text(widget.project.name,
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPri,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  '${widget.project.screens.length} screen${widget.project.screens.length == 1 ? '' : 's'}',
                  style: GoogleFonts.inter(
                      color: AppTheme.textSec, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardMenu extends StatelessWidget {
  final String projectId;
  const _CardMenu({required this.projectId});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: AppTheme.surfaceAlt,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppTheme.border)),
      icon: const Icon(Icons.more_vert, color: AppTheme.textSec, size: 18),
      onSelected: (v) {
        if (v == 'delete') {
          context.read<AppState>().deleteProject(projectId);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'delete',
          child: Row(children: [
            const Icon(Icons.delete_outline, color: AppTheme.error, size: 16),
            const SizedBox(width: 8),
            Text('Delete', style: GoogleFonts.inter(
                color: AppTheme.error, fontSize: 13)),
          ]),
        ),
      ],
    );
  }
}

// ── Reusable gradient button ──────────────────────────────────────
class _GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool large;
  const _GradientButton({
    required this.label,
    required this.onTap,
    this.large = false,
  });

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hovered ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: widget.large ? 28 : 18,
                vertical: widget.large ? 14 : 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.accent, AppTheme.accentHot],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: _hovered
                  ? [BoxShadow(
                      color: AppTheme.accentGlow,
                      blurRadius: 16, spreadRadius: 0)]
                  : [],
            ),
            child: Text(widget.label,
                style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: widget.large ? 15 : 13,
                    fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}
