import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../features/music_player/providers/music_player_provider.dart';
import '../../features/music_player/widgets/radial_progress_painter.dart';

class FloatingBottomBar extends ConsumerWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onCenterButtonTap;
  final VoidCallback onCenterButtonLongPress;

  const FloatingBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onCenterButtonTap,
    required this.onCenterButtonLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(musicPlayerProvider);
    final isPlaying = playerState.isPlaying;
    final progress = playerState.progress;

    return Container(
      height: 94,
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 18),
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Glass Bar Body
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.navBarBackground,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppColors.glassBorder,
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Tab 0: Home
                    Expanded(
                      child: _NavBarItem(
                        icon: Icons.grid_view_rounded,
                        label: 'Home',
                        isSelected: selectedIndex == 0,
                        onTap: () => onItemSelected(0),
                      ),
                    ),
                    // Tab 1: Downloader
                    Expanded(
                      child: _NavBarItem(
                        icon: Icons.download_rounded,
                        label: 'Download',
                        isSelected: selectedIndex == 1,
                        onTap: () => onItemSelected(1),
                      ),
                    ),
                    // Space for Central Button
                    const SizedBox(width: 72),
                    // Tab 2: Converter
                    Expanded(
                      child: _NavBarItem(
                        icon: Icons.transform_rounded,
                        label: 'Convert',
                        isSelected: selectedIndex == 2,
                        onTap: () => onItemSelected(2),
                      ),
                    ),
                    // Tab 3: Library / Downloads
                    Expanded(
                      child: _NavBarItem(
                        icon: Icons.library_music_rounded,
                        label: 'Library',
                        isSelected: selectedIndex == 3,
                        onTap: () => onItemSelected(3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Central Elevated 3D Music Button with Radial Progress Ring
          Positioned(
            top: -14,
            child: GestureDetector(
              onTap: onCenterButtonTap,
              onLongPress: onCenterButtonLongPress,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Circular Progress Indicator Ring
                  CustomPaint(
                    size: const Size(66, 66),
                    painter: RadialProgressPainter(
                      progress: progress,
                      progressColor: AppColors.primary,
                      strokeWidth: 3.5,
                      trackColor: AppColors.glassBorder.withOpacity(0.5),
                    ),
                  ),

                  // 3D Elevated Center Button
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [
                          Color(0xFF2A3D63),
                          Color(0xFF131B2D),
                          Color(0xFF090D16),
                        ],
                        center: Alignment(-0.2, -0.3),
                        radius: 0.9,
                      ),
                      border: Border.all(
                        color: isPlaying ? AppColors.primary : AppColors.glassBorder,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isPlaying ? AppColors.primary : Colors.black).withOpacity(0.4),
                          blurRadius: isPlaying ? 16 : 10,
                          offset: const Offset(0, 4),
                          spreadRadius: isPlaying ? 2 : 0,
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                        child: Icon(
                          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          key: ValueKey(isPlaying),
                          color: isPlaying ? AppColors.primary : Colors.white,
                          size: 30,
                        ),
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

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: isSelected ? Border.all(color: AppColors.primary.withOpacity(0.35), width: 1) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.navBarUnselected,
                size: 22,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.navBarUnselected,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
