import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

enum BadgeType {
  primary,
  success,
  warning,
  error,
  neutral,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.type = BadgeType.primary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color text;

    switch (type) {
      case BadgeType.primary:
        bg = AppColors.primary.withOpacity(0.12);
        border = AppColors.primary.withOpacity(0.3);
        text = AppColors.primary;
        break;
      case BadgeType.success:
        bg = AppColors.success.withOpacity(0.12);
        border = AppColors.success.withOpacity(0.3);
        text = AppColors.success;
        break;
      case BadgeType.warning:
        bg = AppColors.warning.withOpacity(0.12);
        border = AppColors.warning.withOpacity(0.3);
        text = AppColors.warning;
        break;
      case BadgeType.error:
        bg = AppColors.error.withOpacity(0.12);
        border = AppColors.error.withOpacity(0.3);
        text = AppColors.error;
        break;
      case BadgeType.neutral:
        bg = AppColors.glassSurface;
        border = AppColors.glassBorder;
        text = AppColors.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: text),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
