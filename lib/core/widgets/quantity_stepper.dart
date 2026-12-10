import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_radius.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class QuantityStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;
  final VoidCallback? onDelete;

  const QuantityStepper({
    super.key,
    required this.value,
    this.min = 1,
    required this.max,
    this.onChanged,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool canIncrement = onChanged != null && max > 0 && value < max;
    final bool isAtMin = value <= min;
    final bool canDecrementOrDelete = isAtMin
        ? (onDelete != null || (onChanged != null && min > 0))
        : (onChanged != null);

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.subtle,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperActionButton(
            icon: isAtMin ? Iconsax.trash : Iconsax.minus,
            color: !canDecrementOrDelete
                ? AppColors.textTertiary
                : (isAtMin ? AppColors.danger : AppColors.textPrimary),
            tooltip: isAtMin ? 'حذف العنصر' : 'إنقاص الكمية',
            onTap: !canDecrementOrDelete
                ? null
                : () {
                    if (isAtMin) {
                      if (onDelete != null) {
                        onDelete!();
                      } else {
                        onChanged?.call(0);
                      }
                    } else {
                      onChanged?.call(value - 1);
                    }
                  },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              '$value',
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _StepperActionButton(
            icon: Iconsax.add,
            color: canIncrement
                ? AppColors.textPrimary
                : AppColors.textTertiary,
            tooltip: 'زيادة الكمية',
            onTap: canIncrement ? () => onChanged?.call(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepperActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback? onTap;

  const _StepperActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderSm,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
