import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_radius.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/core/widgets/quantity_stepper.dart';

class CartItemTile extends StatelessWidget {
  final String title;
  final String? variantLabel;
  final String imageUrl;
  final double unitPrice;
  final double? oldPrice;
  final int quantity;
  final int availableStock;
  final ValueChanged<int>? onQuantityChanged;
  final VoidCallback? onDelete;

  const CartItemTile({
    super.key,
    required this.title,
    this.variantLabel,
    required this.imageUrl,
    required this.unitPrice,
    this.oldPrice,
    required this.quantity,
    required this.availableStock,
    this.onQuantityChanged,
    this.onDelete,
  });

  String _formatUsd(double price) {
    return price % 1 == 0
        ? '\$${price.toInt()}'
        : '\$${price.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final bool isOutOfStock = availableStock <= 0;
    final bool exceedsAvailableStock =
        !isOutOfStock && quantity > availableStock;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.borderLg,
          border: Border.all(
            color: (isOutOfStock || exceedsAvailableStock)
                ? AppColors.warning
                : AppColors.borderDefault,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductThumbnail(imageUrl: imageUrl),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyStrong.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (onDelete != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            InkWell(
                              onTap: onDelete,
                              borderRadius: AppRadius.borderSm,
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Iconsax.trash,
                                  size: 18,
                                  color: AppColors.danger,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (variantLabel != null &&
                          variantLabel!.trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          variantLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Text(
                            _formatUsd(unitPrice),
                            style: AppTextStyles.priceMedium.copyWith(
                              color: AppColors.blue,
                            ),
                          ),
                          if (oldPrice != null && oldPrice! > unitPrice) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              _formatUsd(oldPrice!),
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textTertiary,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                          const Spacer(),
                          QuantityStepper(
                            value: quantity,
                            max: availableStock,
                            onChanged: onQuantityChanged,
                            onDelete: onDelete,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isOutOfStock || exceedsAvailableStock) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: AppRadius.borderMd,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Iconsax.warning_2,
                      size: 16,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Expanded(
                      child: Text(
                        isOutOfStock
                            ? 'نفدت الكمية المتوفرة من هذا المنتج'
                            : 'الكمية المتوفرة $availableStock فقط',
                        style: AppTextStyles.captionStrong.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  final String imageUrl;

  const _ProductThumbnail({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final bool isNetwork =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    return ClipRRect(
      borderRadius: AppRadius.borderMd,
      child: Container(
        width: 72,
        height: 72,
        color: AppColors.subtle,
        child: imageUrl.trim().isEmpty
            ? const Icon(Iconsax.box, color: AppColors.textTertiary, size: 28)
            : isNetwork
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Iconsax.box,
                  color: AppColors.textTertiary,
                  size: 28,
                ),
              )
            : Image.asset(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Iconsax.box,
                  color: AppColors.textTertiary,
                  size: 28,
                ),
              ),
      ),
    );
  }
}
