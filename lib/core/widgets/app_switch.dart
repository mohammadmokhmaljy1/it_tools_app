import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';

class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: Switch(
        value: value,
        onChanged: onChanged,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        activeThumbColor: AppColors.surface,
        activeTrackColor: AppColors.actionPrimary,
        inactiveThumbColor: AppColors.surface,
        inactiveTrackColor: AppColors.actionDisabled,
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.actionPrimary;
          }
          return AppColors.borderDefault;
        }),
      ),
    );
  }
}
