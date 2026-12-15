import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/features/checkout/presentation/widgets/order_success/order_success_details_card.dart';

class OrderSuccessPage extends StatelessWidget {
  final String orderNumber;
  final bool isPickup;
  final String deliveryLabel;
  final double totalAmount;

  const OrderSuccessPage({
    super.key,
    this.orderNumber = 'IT-2026-1048',
    this.isPickup = false,
    this.deliveryLabel = 'توصيل إلى حلب',
    this.totalAmount = 86.47,
  });

  void _copyOrderNumber(BuildContext context) {
    Clipboard.setData(ClipboardData(text: orderNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ رقم الطلب'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String guidanceText = isPickup
        ? 'منبلّغك لما يجهز، وعندك 3 أيام للاستلام'
        : 'سنراجع طلبك ونتواصل معك لتأكيده. يمكنك إلغاء الطلب مجاناً طالما حالته «جديد».';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. رسمة نجاح الطلب
                Image.asset(
                  'assets/images/empty_states/order_success.png',
                  width: 175,
                  height: 175,
                  fit: BoxFit.contain,
                  color: AppColors.surface,
                  colorBlendMode: BlendMode.multiply,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.check_circle_rounded,
                    size: 90,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(height: 20),

                // 2. العنوان الرئيسي
                Text(
                  'تم استلام طلبك بنجاح!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headingH2,
                ),
                const SizedBox(height: 10),

                // 3. رقم الطلب مع زر النسخ (Clipboard)
                InkWell(
                  onTap: () => _copyOrderNumber(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.blue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'رقم الطلب #$orderNumber',
                          style: AppTextStyles.bodyStrong.copyWith(
                            color: AppColors.blue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.copy_rounded,
                          size: 16,
                          color: AppColors.blue,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 4. النص التوضيحي المتغير حسب طريقة التسليم (BR-14)
                Text(
                  guidanceText,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),

                // 5. بطاقة تفاصيل الطلب
                OrderSuccessDetailsCard(
                  deliveryLabel: deliveryLabel,
                  totalAmount: totalAmount,
                ),
                const SizedBox(height: 28),

                // 6. زر «تتبع الطلب» (context.go حتى لا يرجع زر الجهاز لإتمام الطلب)
                InkWell(
                  onTap: () => context.go(AppRouter.orders),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.actionPrimary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'تتبع الطلب',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.onBrand,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 7. زر «متابعة التسوق» -> الرئيسية
                GestureDetector(
                  onTap: () => context.go(AppRouter.home),
                  child: Text(
                    'متابعة التسوق',
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: AppColors.link,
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
}
