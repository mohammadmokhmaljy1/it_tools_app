import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';

class AppCheckbox extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;

  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: Checkbox(
        value: value,
        onChanged: onChanged,
        tristate: tristate,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.actionDisabled;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.actionPrimary;
          }
          return AppColors.surface;
        }),
        checkColor: AppColors.onBrand,
      ),
    );
  }
}
