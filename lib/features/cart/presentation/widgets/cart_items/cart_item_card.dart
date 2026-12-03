import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class CartItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final double price = (item['price'] as num).toDouble();
    final int quantity = item['quantity'] as int;
    final int availableStock = (item['availableStock'] as num?)?.toInt() ?? 99;
    final bool isOutOfStock = availableStock <= 0;

    return InkWell(
      onTap: () {
        context.push(
          AppRouter.productDetails,
          extra: {
            'name': item['name'],
            'category': item['category'] ?? 'إكسسوارات',
            'price': item['price'],
            'oldPrice': item['oldPrice'] ?? item['price'],
            'image': item['image'],
          },
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOutOfStock
                ? AppColors.danger.withValues(alpha: 0.45)
                : AppColors.borderDefault,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. اليمين: صورة المنتج داخل خلفية زرقاء فاتحة
            Container(
              width: 78,
              height: 78,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.subtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(
                item['image'] as String,
                fit: FitFitContainFallback.contain,
              ),
            ),
            const SizedBox(width: 12),

            // 2. الوسط: اسم المنتج + المتغير (اللون) + السعر + تنبيه نفاد المخزون إن وجد
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['variant'] as String,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${price.toStringAsFixed(2)}',
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (isOutOfStock) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.dangerBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'غير متوفر حالياً',
                        style: AppTextStyles.captionStrong.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),

            // 3. اليسار: أيقونة سلة الحذف الحمراء في الأعلى + أزرار (+ 1 -) في الأسفل
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: onRemove,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _qtyButton(
                      icon: Icons.add_rounded,
                      isPrimary: !isOutOfStock,
                      onTap: isOutOfStock ? null : onIncrement,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '$quantity',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    _qtyButton(
                      icon: Icons.remove_rounded,
                      isPrimary: false,
                      onTap: onDecrement,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyButton({
    required IconData icon,
    required bool isPrimary,
    required VoidCallback? onTap,
  }) {
    final bool isDisabled = onTap == null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: isDisabled
              ? AppColors.subtle
              : (isPrimary ? AppColors.blue : AppColors.surface),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDisabled
                ? AppColors.borderDefault
                : (isPrimary ? AppColors.blue : AppColors.borderDefault),
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isDisabled
              ? AppColors.textTertiary
              : (isPrimary ? AppColors.onBrand : AppColors.textPrimary),
        ),
      ),
    );
  }
}

typedef FitFitContainFallback = BoxFit;
