import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class CartCheckoutBar extends StatelessWidget {
  final bool hasStockIssue;
  final VoidCallback onCheckoutPressed;

  const CartCheckoutBar({
    super.key,
    required this.hasStockIssue,
    required this.onCheckoutPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderDefault)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasStockIssue)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'يرجى تعديل الكمية لتتوافق مع المخزون المتوفر قبل إتمام الطلب',
                textAlign: TextAlign.center,
                style: AppTextStyles.captionStrong.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: hasStockIssue ? null : onCheckoutPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.actionPrimary,
                disabledBackgroundColor: AppColors.borderDefault,
                foregroundColor: AppColors.onBrand,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'إتمام الطلب',
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onBrand,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
