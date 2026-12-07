import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

enum RatingStarsMode { display, interactive }

class RatingStars extends StatelessWidget {
  final RatingStarsMode mode;
  final double rating;
  final int? reviewCount;
  final ValueChanged<int>? onChanged;
  final double size;

  const RatingStars.display({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 16,
  }) : mode = RatingStarsMode.display,
       onChanged = null;

  const RatingStars.interactive({
    super.key,
    required int selectedRating,
    required this.onChanged,
    this.size = 32,
  }) : mode = RatingStarsMode.interactive,
       rating = selectedRating + 0.0,

       reviewCount = null;

  @override
  Widget build(BuildContext context) {
    if (mode == RatingStarsMode.display) {
      return _buildDisplayMode();
    }
    return _buildInteractiveMode();
  }

  Widget _buildDisplayMode() {
    final String formattedRating = rating.toStringAsFixed(1);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Iconsax.star1, size: size, color: AppColors.orange),
          const SizedBox(width: AppSpacing.xs),
          Text(
            formattedRating,
            style: AppTextStyles.bodyStrong.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          if (reviewCount != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Text(
              '($reviewCount)',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInteractiveMode() {
    final int selected = rating.round().clamp(0, 5);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.rtl,
        children: List.generate(5, (index) {
          final int starValue = index + 1;
          final bool isFilled = starValue <= selected;

          return GestureDetector(
            onTap: onChanged != null ? () => onChanged!(starValue) : null,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Icon(
                isFilled ? Iconsax.star1 : Iconsax.star,
                size: size,
                color: isFilled ? AppColors.orange : AppColors.borderStrong,
              ),
            ),
          );
        }),
      ),
    );
  }
}
