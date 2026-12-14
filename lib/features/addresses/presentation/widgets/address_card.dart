import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

enum AddressCardAction { edit, setDefault, delete }

class AddressCard extends StatelessWidget {
  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onSetDefault,
    required this.onDelete,
  });

  String get _formattedSummary {
    final parts = <String>[
      if (address.governorateName.trim().isNotEmpty)
        address.governorateName.trim(),
      if (address.details.trim().isNotEmpty) address.details.trim(),
      if (address.phone.trim().isNotEmpty) address.phone.trim(),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDefault = address.isDefault;

    return InkWell(
      onTap: onSetDefault,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDefault ? colors.bgSubtle : colors.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDefault ? colors.brandBlue : colors.borderDefault,
            width: isDefault ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            PopupMenuButton<AddressCardAction>(
              icon: Icon(Icons.more_vert, color: colors.textTertiary, size: 20),
              onSelected: (action) {
                switch (action) {
                  case AddressCardAction.edit:
                    onEdit();
                  case AddressCardAction.setDefault:
                    onSetDefault();
                  case AddressCardAction.delete:
                    onDelete();
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: AddressCardAction.edit,
                  child: Text('تعديل'),
                ),
                if (!isDefault)
                  const PopupMenuItem(
                    value: AddressCardAction.setDefault,
                    child: Text('جعله افتراضياً'),
                  ),
                const PopupMenuItem(
                  value: AddressCardAction.delete,
                  child: Text(
                    'حذف',
                    style: TextStyle(color: Color(0xFFD32F2F)),
                  ),
                ),
              ],
            ),
            if (isDefault) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.statusInfoBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'افتراضي',
                  style: TextStyle(
                    color: colors.brandBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    address.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formattedSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textSecondary),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDefault ? colors.bgSurface : colors.bgSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: isDefault ? colors.brandBlue : colors.textSecondary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDefault ? colors.brandBlue : colors.actionDisabled,
                  width: 1.8,
                ),
              ),
              child: isDefault
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.brandBlue,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
