import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import 'glass_container.dart';

/// Circular or rounded glowing icon button
class NeonIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? iconColor;
  final Color? glowColor;
  final bool hasGlow;
  final String? tooltip;

  const NeonIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 44,
    this.iconSize = 22,
    this.color,
    this.iconColor,
    this.glowColor,
    this.hasGlow = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGlowColor = glowColor ?? AppColors.primary;

    Widget button = GlassContainer(
      width: size,
      height: size,
      borderRadius: size / 2,
      padding: EdgeInsets.zero,
      color: color ?? AppColors.glassSurface,
      borderColor: hasGlow ? effectiveGlowColor.withOpacity(0.5) : AppColors.glassBorder,
      boxShadow: hasGlow
          ? [
              BoxShadow(
                color: effectiveGlowColor.withOpacity(0.35),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ]
          : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(size / 2),
          splashColor: effectiveGlowColor.withOpacity(0.2),
          child: Center(
            child: Icon(
              icon,
              size: iconSize,
              color: iconColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }

    return button;
  }
}
