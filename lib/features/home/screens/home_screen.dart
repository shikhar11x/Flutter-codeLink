import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/recent_pads_service.dart';
import '../../auth/widgets/auth_sheet.dart';
import '../../editor/screens/editor_screen.dart';
import '../widgets/open_pad_dialog.dart';
import '../widgets/pad_input_box.dart';
import '../widgets/recent_pads_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  List<Map<String, dynamic>> _recentPads = [];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _loadRecentPads();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _openEditor(String slug) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(padSlug: slug)),
    );
  }

  Future<void> _openExisting() async {
    final slug = await OpenPadDialog.show(context);
    if (slug != null && mounted) _openEditor(slug);
  }

  Future<void> _loadRecentPads() async {
    if (!AuthService.isLoggedIn) return;
    final pads = await RecentPadsService.getRecentPads();
    if (mounted) setState(() => _recentPads = pads);
  }

  Future<void> _handleAuthTap() async {
    if (AuthService.isLoggedIn) {
      await AuthService.logout();
      if (mounted) setState(() => _recentPads = []);
    } else {
      final loggedIn = await AuthSheet.show(context);
      if (loggedIn == true) await _loadRecentPads();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final headlineSize = isWide ? 58.0 : 38.0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: _Backdrop()),
          SafeArea(
            child: Column(
              children: [
                _TopBar(onAuthTap: _handleAuthTap),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const _Badge(),
                                const SizedBox(height: 24),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      const TextSpan(
                                        text: 'Code together,\n',
                                        style:
                                            TextStyle(color: AppColors.white),
                                      ),
                                      TextSpan(
                                        text: 'in real time.',
                                        style: TextStyle(
                                          color: AppColors.white
                                              .withValues(alpha: 0.38),
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: headlineSize,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -1.6,
                                    height: 1.08,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'A shared editor for interviews, pair programming '
                                  'and quick debugging. Create a pad, send the link.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                    height: 1.6,
                                  ),
                                ),
                                const SizedBox(height: 36),
                                PadInputBox(onSubmit: _openEditor),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'Leave empty for a random name',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      '·',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _openExisting,
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        minimumSize: const Size(0, 32),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Open existing pad',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11.5,
                                          decoration: TextDecoration.underline,
                                          decorationColor:
                                              AppColors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 40),
                                const Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 22,
                                  runSpacing: 12,
                                  children: [
                                    _Feature(
                                      icon: Icons.bolt_rounded,
                                      label: 'Live sync',
                                    ),
                                    _Feature(
                                      icon: Icons.terminal_rounded,
                                      label: 'Run 5 languages',
                                    ),
                                    _Feature(
                                      icon: Icons.lock_open_rounded,
                                      label: 'No sign-up',
                                    ),
                                  ],
                                ),
                                if (_recentPads.isNotEmpty) ...[
                                  const SizedBox(height: 32),
                                  RecentPadsList(pads: _recentPads),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    'No account needed — just share the link',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      letterSpacing: 0.3,
                    ),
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

// ── Top bar ──
class _TopBar extends StatelessWidget {
  final VoidCallback onAuthTap;
  const _TopBar({required this.onAuthTap});

  @override
  Widget build(BuildContext context) {
    final loggedIn = AuthService.isLoggedIn;
    final name = (AuthService.user?['name'] ?? 'Account').toString();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 20, 0),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.whiteDim,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.code_rounded,
              color: Colors.black,
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'CodeLink',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: onAuthTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    loggedIn ? Icons.logout_rounded : Icons.person_outline,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Text(
                      loggedIn ? name : 'Log in',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small pill above the headline ──
class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.09)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.green.withValues(alpha: 0.6),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Real-time collaborative editor',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Feature item ──
class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Feature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}

// ── Background: soft glow + faded dot grid ──
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -1.15),
                radius: 1.0,
                colors: [Color(0x16FFFFFF), Color(0x00FFFFFF)],
              ),
            ),
          ),
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.transparent],
              stops: [0.0, 0.75],
            ).createShader(rect),
            child: CustomPaint(
              painter: _DotGridPainter(),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const gap = 28.0;
    final points = <Offset>[];
    for (double y = gap / 2; y < size.height; y += gap) {
      for (double x = gap / 2; x < size.width; x += gap) {
        points.add(Offset(x, y));
      }
    }
    canvas.drawPoints(ui.PointMode.points, points, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}