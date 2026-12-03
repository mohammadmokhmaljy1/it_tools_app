import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/core/widgets/select_card.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

class CheckoutPaymentAndSummary extends StatelessWidget {
  final TextEditingController notesController;
  final PaymentCurrency paymentCurrency;
  final ValueChanged<PaymentCurrency> onCurrencyChanged;
  final int totalPieces;
  final double subtotal;
  final double totalDiscount;
  final bool isHomeDelivery;
  final String selectedCity;
  final double deliveryFee;
  final double finalTotal;
  final double totalSyp;
  final double exchangeRate;

  const CheckoutPaymentAndSummary({
    super.key,
    required this.notesController,
    required this.paymentCurrency,
    required this.onCurrencyChanged,
    required this.totalPieces,
    required this.subtotal,
    required this.totalDiscount,
    required this.isHomeDelivery,
    required this.selectedCity,
    required this.deliveryFee,
    required this.finalTotal,
    required this.totalSyp,
    required this.exchangeRate,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSyp = paymentCurrency == PaymentCurrency.syp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. قسم طريقة الدفع باستخدام SelectCard (BR-12 + اختيار العملة USD / SYP)
        Text('طريقة الدفع', style: AppTextStyles.headingH3),
        const SizedBox(height: 12),
        SelectCard(
          selected: true,
          icon: Icons.payments_outlined,
          title: 'الدفع نقداً عند الاستلام',
          subtitle: 'اختر عملة الدفع عند الاستلام (USD أو SYP)',
          onTap: () {},
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _currencyChip(
                label: 'دولار أمريكي (USD)',
                isSelected: !isSyp,
                onTap: () => onCurrencyChanged(PaymentCurrency.usd),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _currencyChip(
                label: 'ليرة سورية (SYP)',
                isSelected: isSyp,
                onTap: () => onCurrencyChanged(PaymentCurrency.syp),
              ),
            ),
          ],
        ),
        if (isSyp) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المبلغ التقريبي بالليرة:',
                      style: AppTextStyles.captionStrong,
                    ),
                    Text(
                      '${totalSyp.toStringAsFixed(0)} ل.س',
                      style: AppTextStyles.bodyStrong.copyWith(
                        color: AppColors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'المبلغ التقريبي بالليرة بسعر الصرف الحالي، ويتثبّت لحظة تأكيد الطلب',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),

        // 2. حقل ملاحظات للطلب (اختياري)
        Text('ملاحظات للطلب (اختياري)', style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: notesController,
          style: AppTextStyles.bodyMedium,
          decoration: const InputDecoration(
            hintText: 'الرجاء الاتصال قبل التوصيل',
            prefixIcon: Icon(
              Icons.receipt_long_outlined,
              size: 20,
              color: AppColors.textTertiary,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 3. بطاقة ملخص الطلب
        Text('ملخص الطلب', style: AppTextStyles.headingH3),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Column(
            children: [
              _summaryRow(
                label: 'المجموع الفرعي ($totalPieces قطع)',
                value: '\$${subtotal.toStringAsFixed(2)}',
              ),
              const SizedBox(height: 10),
              _summaryRow(
                label: 'الخصومات',
                value: '-\$${totalDiscount.toStringAsFixed(2)}',
                valueColor: AppColors.success,
              ),
              const SizedBox(height: 10),
              _summaryRow(
                label: isHomeDelivery
                    ? 'رسوم التوصيل ($selectedCity)'
                    : 'رسوم التوصيل (استلام من المتجر)',
                value: isHomeDelivery
                    ? '\$${deliveryFee.toStringAsFixed(2)}'
                    : 'مجاناً',
                valueColor: isHomeDelivery
                    ? AppColors.textPrimary
                    : AppColors.success,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: AppColors.borderDefault, height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('الإجمالي', style: AppTextStyles.titleLarge),
                  Text(
                    '\$${finalTotal.toStringAsFixed(2)}',
                    style: AppTextStyles.headingH3.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _currencyChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blue : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.blue : AppColors.borderDefault,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.captionStrong.copyWith(
            color: isSelected ? AppColors.onBrand : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _summaryRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.bodyStrong.copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
