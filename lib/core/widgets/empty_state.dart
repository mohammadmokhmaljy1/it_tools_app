import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/core/widgets/app_button.dart';

class EmptyState extends StatelessWidget {
  final String? svgAsset;
  final String? imageAsset;
  final IconData fallbackIcon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double illustrationSize;

  const EmptyState({
    super.key,
    this.svgAsset,
    this.imageAsset,
    this.fallbackIcon = Iconsax.box_remove,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.illustrationSize = 140,
  });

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
              _buildIllustration(),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.headingH3.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                description,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              if (actionLabel != null &&
                  actionLabel!.trim().isNotEmpty &&
                  onAction != null) ...[
                const SizedBox(height: AppSpacing.xl),
                AppButton(label: actionLabel!, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    if (svgAsset != null && svgAsset!.trim().isNotEmpty) {
      return SvgPicture.asset(
        svgAsset!,
        width: illustrationSize,
        height: illustrationSize,
        placeholderBuilder: (_) => _buildIconBadge(),
      );
    }
    if (imageAsset != null && imageAsset!.trim().isNotEmpty) {
      return Image.asset(
        imageAsset!,
        width: illustrationSize,
        height: illustrationSize,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildIconBadge(),
      );
    }
    return _buildIconBadge();
  }

  Widget _buildIconBadge() {
    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        color: AppColors.subtle,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(fallbackIcon, size: 40, color: AppColors.blue),
    );
  }
}
