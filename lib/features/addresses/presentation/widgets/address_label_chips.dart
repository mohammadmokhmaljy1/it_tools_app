import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';

class AddressLabelChips extends StatelessWidget {
  static const List<String> presets = [
    'المنزل',
    'السكن الجامعي',
    'العمل',
    'بيت العائلة',
  ];

  final String selectedLabel;
  final ValueChanged<String> onSelected;

  const AddressLabelChips({
    super.key,
    required this.selectedLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: presets.map((preset) {
          final isSelected = selectedLabel.trim() == preset;
          return ChoiceChip(
            label: Text(preset),
            selected: isSelected,
            selectedColor: colors.statusInfoBg,
            backgroundColor: colors.bgSubtle,
            side: BorderSide(
              color: isSelected ? colors.brandBlue : colors.borderDefault,
            ),
            labelStyle: TextStyle(
              fontSize: 12.5,
              color: isSelected ? colors.brandBlue : colors.textPrimary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            onSelected: (_) => onSelected(preset),
          );
        }).toList(),
      ),
    );
  }
}
