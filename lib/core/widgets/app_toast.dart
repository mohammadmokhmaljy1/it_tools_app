import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_radius.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

enum AppToastTone { success, error }

void showAppToast(
  BuildContext context,
  String message, {
  AppToastTone tone = AppToastTone.success,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final bool isSuccess = tone == AppToastTone.success;
  final Color bgColor = isSuccess ? AppColors.successBg : AppColors.dangerBg;
  final Color accentColor = isSuccess ? AppColors.success : AppColors.danger;
  final IconData icon = isSuccess ? Iconsax.tick_circle : Iconsax.close_circle;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        padding: EdgeInsets.zero,
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: AppRadius.borderLg,
              border: Border.all(
                color: accentColor.withValues(alpha: 0.45),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy900.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: accentColor, size: 22),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}
