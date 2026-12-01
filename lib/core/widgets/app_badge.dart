import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

enum BadgeType { discount, newItem, success, warning, info, danger, neutral }

class AppBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final IconData? icon;

  const AppBadge({
    super.key,
    required this.label,
    this.type = BadgeType.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bgColor, Color fgColor) = switch (type) {
      BadgeType.discount => (AppColors.dangerBg, AppColors.danger),
      BadgeType.newItem => (AppColors.successBg, AppColors.success),
      BadgeType.success => (AppColors.successBg, AppColors.success),
      BadgeType.warning => (AppColors.warningBg, AppColors.warning),
      BadgeType.info => (AppColors.infoBg, AppColors.info),
      BadgeType.danger => (AppColors.dangerBg, AppColors.danger),
      BadgeType.neutral => (AppColors.subtle, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fgColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.captionStrong.copyWith(
              color: fgColor,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
