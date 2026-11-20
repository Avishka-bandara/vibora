import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/routes/route_paths.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/glass_container.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  int _activePillarIndex = 0;

  final List<({String title, IconData icon, Color color})> _pillars = [
    (title: 'Download Videos', icon: Icons.download_rounded, color: AppColors.primary),
    (title: 'Listen to Music', icon: Icons.music_note_rounded, color: AppColors.accentPurple),
    (title: 'Watch Videos', icon: Icons.play_circle_fill_rounded, color: AppColors.secondary),
    (title: 'Convert Video to Audio', icon: Icons.transform_rounded, color: AppColors.accent),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeIn)),
    );

    _controller.forward();

    // Rotate through pillars
    Future.delayed(const Duration(milliseconds: 600), () => _nextPillar(1));
    Future.delayed(const Duration(milliseconds: 1200), () => _nextPillar(2));
    Future.delayed(const Duration(milliseconds: 1800), () => _nextPillar(3));

    // Navigate to Home
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) {
        context.go(RoutePaths.home);
      }
    });
  }

  void _nextPillar(int index) {
    if (mounted) {
      setState(() {
        _activePillarIndex = index;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activePillar = _pillars[_activePillarIndex];

    return Scaffold(
      body: GradientBackground(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // App Brand Logo with Neon Pulsing Aura
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: activePillar.color.withOpacity(0.35),
                                    blurRadius: 36,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            GlassContainer(
                              width: 100,
                              height: 100,
                              borderRadius: 50,
                              color: AppColors.surfaceElevated.withOpacity(0.8),
                              borderColor: activePillar.color.withOpacity(0.6),
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 350),
                                  transitionBuilder: (child, animation) =>
                                      ScaleTransition(scale: animation, child: child),
                                  child: Icon(
                                    activePillar.icon,
                                    key: ValueKey(activePillar.icon),
                                    size: 46,
                                    color: activePillar.color,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // App Name
                        Text(
                          'VIBORA',
                          style: AppTypography.displayLarge.copyWith(
                            letterSpacing: 4,
                            fontWeight: FontWeight.w800,
                            foreground: Paint()
                              ..shader = AppColors.primaryGradient.createShader(
                                const Rect.fromLTWH(0, 0, 200, 70),
                              ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Pillar Tagline with smooth transition
                        SizedBox(
                          height: 24,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              activePillar.title,
                              key: ValueKey(activePillar.title),
                              style: AppTypography.bodyMedium.copyWith(
                                color: activePillar.color,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),

                        // Animated Dots / Pillar indicators
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _pillars.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: _activePillarIndex == index ? 22 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _activePillarIndex == index
                                    ? activePillar.color
                                    : AppColors.glassBorder,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
