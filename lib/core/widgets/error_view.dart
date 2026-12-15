import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/core/widgets/app_button.dart';

class ErrorView extends StatelessWidget {
  final Object? error;
  final String? title;
  final VoidCallback? onRetry;
  final String retryLabel;

  const ErrorView({
    super.key,
    this.error,
    this.title,
    this.onRetry,
    this.retryLabel = 'إعادة المحاولة',
  });

  String _resolveMessage() {
    final err = error;
    if (err is Failure) {
      return err.message;
    }
    if (err is String && err.trim().isNotEmpty) {
      return err;
    }
    return 'حدث خطأ أثناء تحميل البيانات، يرجى المحاولة مرة أخرى.';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: AppColors.dangerBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Iconsax.warning_2,
                  size: 36,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title ?? 'تعذّر إتمام العملية',
                textAlign: TextAlign.center,
                style: AppTextStyles.headingH3.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _resolveMessage(),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.xl),
                AppButton(label: retryLabel, onPressed: onRetry),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
