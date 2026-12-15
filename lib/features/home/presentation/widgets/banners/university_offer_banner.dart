import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/guest_gate/guest_checkout_gate_sheet.dart';

class UniversityOfferBanner extends ConsumerWidget {
  final String couponCode;

  const UniversityOfferBanner({super.key, this.couponCode = 'UNI15'});

  Future<void> _onUseCouponPressed(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(cartControllerProvider);
    final outcome = await controller.applyCouponWithAuthCheck(couponCode);
    if (!context.mounted) return;

    if (outcome == CouponApplyOutcome.requiresLogin) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => GuestCheckoutGateSheet(
          onCreateAccount: () {
            Navigator.pop(sheetContext);
            context.push(
              Uri(
                path: AppRouter.register,
                queryParameters: {'from': AppRouter.cart},
              ).toString(),
            );
          },
          onLogin: () {
            Navigator.pop(sheetContext);
            context.push(
              Uri(
                path: AppRouter.login,
                queryParameters: {'from': AppRouter.cart},
              ).toString(),
            );
          },
        ),
      );
      return;
    }

    final rawError = controller.errorMessage;
    final message = outcome == CouponApplyOutcome.applied
        ? 'تم تطبيق كوبون $couponCode على السلة بنجاح'
        : (rawError != null && rawError.contains('|')
              ? rawError.split('|').last
              : 'تعذّر تطبيق كوبون $couponCode حالياً');

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.right,
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.navy900, // #02112C الخلفية الكحلية الداكنة
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. أقصى اليمين: مربع أيقونة الهدية الذهبية
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                color: AppColors.orange, // #E39F25
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // 2. المنتصف: النصوص التوضيحية للعرض
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'عرض طلاب كلية المعلوماتية - جامعة حلب',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onBrand, // أبيض
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'خصم 15% على طلبك بالكوبون ($couponCode) · حتى 30 تشرين الثاني',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textTertiary, // #7D96AD
                      height: 1.4,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // 3. أقصى اليسار: زر «استخدمه» يطبّق الكوبون مباشرةً على السلة
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _onUseCouponPressed(context, ref),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orange, // #E39F25
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'استخدمه',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.navy900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.local_offer_rounded,
                        size: 15,
                        color: AppColors.navy900,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
