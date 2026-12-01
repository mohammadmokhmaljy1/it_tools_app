import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class CartCouponSection extends StatelessWidget {
  final TextEditingController couponController;
  final bool isCouponApplied;
  final String appliedCouponCode;
  final String? errorCode;
  final VoidCallback onApplyCoupon;
  final VoidCallback onRemoveCoupon;

  const CartCouponSection({
    super.key,
    required this.couponController,
    required this.isCouponApplied,
    required this.appliedCouponCode,
    this.errorCode,
    required this.onApplyCoupon,
    required this.onRemoveCoupon,
  });

  String? _mapCouponError(String? code) {
    if (code == null || !code.startsWith('COUPON_')) return null;
    switch (code) {
      case 'COUPON_EMPTY':
        return 'يرجى إدخال رمز الكوبون أولاً';
      case 'COUPON_INVALID':
        return 'رمز الكوبون غير صالح أو منتهي الصلاحية';
      case 'COUPON_MIN_AMOUNT':
        return 'قيمة السلة أقل من الحد الأدنى لتطبيق الكوبون';
      default:
        return 'تعذّر تطبيق الكوبون، يرجى المحاولة مجدداً';
    }
  }

  @override
  Widget build(BuildContext context) {
    final mappedError = _mapCouponError(errorCode);

    // قاعدة BR-16: كوبون واحد فقط لكل طلب — عند التطبيق يظهر الشريط الأخضر مع زر إزالة
    if (isCouponApplied) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.successBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 18,
              color: AppColors.success,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'تم تطبيق كوبون $appliedCouponCode — خصم 15%',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 13,
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: onRemoveCoupon,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'إزالة',
                style: AppTextStyles.captionStrong.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: mappedError != null
                        ? AppColors.danger
                        : AppColors.borderDefault,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 20,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: couponController,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'أدخل كود الخصم',
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: onApplyCoupon,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  color: AppColors.ice,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  'تطبيق',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.royal,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (mappedError != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Text(
              mappedError,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
