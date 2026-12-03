import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

class CheckoutAddressForm extends StatelessWidget {
  final Address? selectedAddress;
  final List<Address> savedAddresses;
  final List<Governorate> governorates;
  final ValueChanged<Address> onAddressSelected;
  final ValueChanged<Address> onAddAddress;
  final ValueChanged<String?> onCityChanged;
  final TextEditingController areaController;
  final TextEditingController streetController;
  final TextEditingController phoneController;

  const CheckoutAddressForm({
    super.key,
    required this.selectedAddress,
    required this.savedAddresses,
    required this.governorates,
    required this.onAddressSelected,
    required this.onAddAddress,
    required this.onCityChanged,
    required this.areaController,
    required this.streetController,
    required this.phoneController,
  });

  void _showAddressPickerSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('اختر عنوان التوصيل', style: AppTextStyles.headingH3),
              const SizedBox(height: 12),
              ...savedAddresses.map((addr) {
                final isSelected = addr.id == selectedAddress?.id;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  leading: Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected ? AppColors.blue : AppColors.textTertiary,
                  ),
                  title: Text(
                    '${addr.label} · ${addr.governorateName}',
                    style: AppTextStyles.bodyStrong,
                  ),
                  subtitle: Text(
                    '${addr.details} (${addr.phone})',
                    style: AppTextStyles.caption,
                  ),
                  onTap: () {
                    onAddressSelected(addr);
                    Navigator.of(ctx).pop();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddAddressDialog(BuildContext context) {
    Governorate chosenGov = governorates.first;
    final detailsCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('إضافة عنوان جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Governorate>(
                initialValue: chosenGov,
                items: governorates
                    .map(
                      (g) => DropdownMenuItem(
                        value: g,
                        child: Text('${g.name} (\$${g.shippingFee})'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => chosenGov = val);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detailsCtrl,
                decoration: const InputDecoration(hintText: 'الحي والشارع'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: 'رقم الموبايل'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                onAddAddress(
                  Address(
                    id: 'addr-${DateTime.now().millisecondsSinceEpoch}',
                    label: 'عنوان جديد',
                    governorateId: chosenGov.id,
                    governorateName: chosenGov.name,
                    details: detailsCtrl.text.trim().isEmpty
                        ? 'المركز'
                        : detailsCtrl.text.trim(),
                    phone: phoneCtrl.text.trim().isEmpty
                        ? '0933000000'
                        : phoneCtrl.text.trim(),
                  ),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCity = selectedAddress?.governorateName ?? 'حلب';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('عنوان التوصيل', style: AppTextStyles.headingH3),
            if (savedAddresses.isNotEmpty)
              TextButton.icon(
                onPressed: () => _showAddressPickerSheet(context),
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: const Text('تغيير'),
              )
            else
              TextButton.icon(
                onPressed: () => _showAddAddressDialog(context),
                icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                label: const Text('أضف عنوان'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (selectedAddress != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.blue.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.blue,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${selectedAddress!.label} · ${selectedAddress!.governorateName}',
                        style: AppTextStyles.bodyStrong,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${selectedAddress!.details} · ${selectedAddress!.phone}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text('المحافظة', style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        PopupMenuButton<String>(
          initialValue: selectedCity,
          onSelected: onCityChanged,
          color: AppColors.surface,
          elevation: 6,
          offset: const Offset(0, 52),
          constraints: const BoxConstraints(
            minWidth: 180,
            maxWidth: 220,
            maxHeight: 280,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.borderDefault),
          ),
          itemBuilder: (context) => governorates.map((gov) {
            final isSelected = gov.name == selectedCity;
            return PopupMenuItem<String>(
              value: gov.name,
              height: 42,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${gov.name} (\$${gov.shippingFee.toStringAsFixed(1)})',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? AppColors.blue
                          : AppColors.textPrimary,
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: AppColors.blue,
                    ),
                ],
              ),
            );
          }).toList(),
          child: Container(
            width: double.infinity,
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(selectedCity, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _inputField(
          label: 'المنطقة / الحي',
          controller: areaController,
          icon: Icons.location_on_outlined,
          hint: 'مثال: الفرقان',
        ),
        const SizedBox(height: 14),
        _inputField(
          label: 'العنوان التفصيلي',
          controller: streetController,
          icon: Icons.edit_location_alt_outlined,
          hint: 'الشارع، البناء، الطابق...',
        ),
        const SizedBox(height: 14),
        _inputField(
          label: 'رقم الموبايل للتواصل',
          controller: phoneController,
          icon: Icons.phone_outlined,
          hint: '09XX XXX XXX',
          keyboardType: TextInputType.phone,
          isLtrText: true,
        ),
      ],
    );
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool isLtrText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textDirection: isLtrText ? TextDirection.ltr : TextDirection.rtl,
          textAlign: TextAlign.right,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20, color: AppColors.textTertiary),
          ),
        ),
      ],
    );
  }
}
