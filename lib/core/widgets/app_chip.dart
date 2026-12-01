import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool disabled;

  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = !disabled && onTap != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: ChoiceChip(
        label: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: disabled
                ? AppColors.textTertiary
                : (selected ? AppColors.blue : AppColors.textPrimary),
            fontWeight: selected && !disabled
                ? FontWeight.w700
                : FontWeight.w500,
            decoration: disabled ? TextDecoration.lineThrough : null,
            decorationColor: AppColors.textTertiary,
          ),
        ),
        selected: selected && !disabled,
        onSelected: isEnabled ? (_) => onTap?.call() : null,
        showCheckmark: false,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        backgroundColor: disabled ? AppColors.subtle : AppColors.surface,
        disabledColor: AppColors.subtle,
        selectedColor: AppColors.infoBg,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: disabled
                ? AppColors.borderDefault
                : (selected ? AppColors.blue : AppColors.borderDefault),
            width: selected && !disabled ? 1.5 : 1,
          ),
        ),
      ),
    );
  }
}
