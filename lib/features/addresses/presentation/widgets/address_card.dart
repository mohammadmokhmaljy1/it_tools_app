import 'package:flutter/material.dart';
import 'package:it_tools_app/features/addresses/data/repositories/fake_addresses_repository.dart';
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

  @override
  Widget build(BuildContext context) {
    final parsed = splitAddressDetails(address.details);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: address.isDefault
              ? const Color(0xFF0578B7)
              : const Color(0xFFE2EEF5),
          width: address.isDefault ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Color(0xFF0578B7),
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                address.label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              if (address.isDefault) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'افتراضي',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0578B7),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              PopupMenuButton<AddressCardAction>(
                icon: const Icon(Icons.more_vert, color: Color(0xFF64748B)),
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
                  if (!address.isDefault)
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
            ],
          ),
          const SizedBox(height: 6),
          Text(
            parsed.area.isNotEmpty
                ? '${address.governorateName} · ${parsed.area}'
                : address.governorateName,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            parsed.streetDetails,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 6),
          Text(
            'هاتف المستلم: ${address.phone}',
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
          ),
        ],
      ),
    );
  }
}
