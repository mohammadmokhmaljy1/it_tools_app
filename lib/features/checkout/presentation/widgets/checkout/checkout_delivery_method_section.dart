import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/core/widgets/select_card.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

class CheckoutDeliveryMethodSection extends StatelessWidget {
  final DeliveryMethod deliveryMethod;
  final ValueChanged<DeliveryMethod> onChanged;
  final String pickupStore;
  final double shippingFee;
  final bool pickupOnly;

  const CheckoutDeliveryMethodSection({
    super.key,
    required this.deliveryMethod,
    required this.onChanged,
    this.pickupStore = 'الجميلية، حلب',
    this.shippingFee = 3.0,
    this.pickupOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPickup = deliveryMethod == DeliveryMethod.pickup;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('طريقة الاستلام', style: AppTextStyles.headingH3),
        const SizedBox(height: 12),

        // الخيار 1: استلام مجاني من المتجر باستخدام SelectCard
        SelectCard(
          selected: isPickup,
          icon: Icons.storefront_outlined,
          title: 'استلام من المتجر',
          subtitle: '$pickupStore · جاهز خلال يوم عمل',
          trailing: Text(
            'مجاناً',
            style: AppTextStyles.bodyStrong.copyWith(color: AppColors.success),
          ),
          onTap: () => onChanged(DeliveryMethod.pickup),
        ),
        const SizedBox(height: 10),

        // الخيار 2: شحن للعنوان بـ SelectCard أو تنبيه BR-20 عند pickupOnly
        if (pickupOnly)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'حسابك مقيّد بالاستلام من المتجر',
                    style: AppTextStyles.captionStrong.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          SelectCard(
            selected: !isPickup,
            icon: Icons.local_shipping_outlined,
            title: 'شحن للعنوان',
            subtitle: 'لكل المحافظات السورية · 2-4 أيام عمل',
            trailing: Text(
              '\$${shippingFee.toStringAsFixed(2)}',
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            onTap: () => onChanged(DeliveryMethod.shipping),
          ),
      ],
    );
  }
}
