import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/addresses/data/repositories/fake_addresses_repository.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/addresses/presentation/widgets/address_label_chips.dart';

class AddressFormPage extends ConsumerStatefulWidget {
  final Address? initialAddress;

  const AddressFormPage({super.key, this.initialAddress});

  @override
  ConsumerState<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends ConsumerState<AddressFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _labelController;
  late final TextEditingController _areaController;
  late final TextEditingController _streetController;
  late final TextEditingController _phoneController;

  late Governorate _selectedGovernorate;
  bool _isDefault = false;
  bool _isSaving = false;

  bool get _isEditing => widget.initialAddress != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAddress;
    final parsed = initial == null
        ? (area: '', streetDetails: '')
        : splitAddressDetails(initial.details);

    _labelController = TextEditingController(text: initial?.label ?? '');
    _areaController = TextEditingController(text: parsed.area);
    _streetController = TextEditingController(text: parsed.streetDetails);
    _phoneController = TextEditingController(text: initial?.phone ?? '');

    _selectedGovernorate = syrianGovernorates.firstWhere(
      (g) => g.id == initial?.governorateId,
      orElse: () => syrianGovernorates.first,
    );
    _isDefault = initial?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _areaController.dispose();
    _streetController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final repo = ref.read(addressesRepositoryProvider);

    final result = _isEditing
        ? await repo.update(
            id: widget.initialAddress!.id,
            label: _labelController.text,
            governorate: _selectedGovernorate,
            area: _areaController.text,
            streetDetails: _streetController.text,
            phone: _phoneController.text,
            isDefault: _isDefault,
          )
        : await repo.create(
            label: _labelController.text,
            governorate: _selectedGovernorate,
            area: _areaController.text,
            streetDetails: _streetController.text,
            phone: _phoneController.text,
            isDefault: _isDefault,
          );

    if (!mounted) return;
    setState(() => _isSaving = false);

    switch (result) {
      case Error<Address>(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: const Color(0xFFD32F2F),
          ),
        );
      case Success<Address>(:final data):
        await ref.read(addressesControllerProvider.notifier).reload();
        if (!mounted) return;
        // إرجاع العنوان الجديد للشاشة المستدعية (مثل إتمام الطلب)
        if (GoRouter.maybeOf(context) != null && context.canPop()) {
          context.pop(data);
        } else {
          Navigator.of(context).pop(data);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _isEditing ? 'تعديل العنوان' : 'إضافة عنوان جديد',
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2EEF5)),
                  ),
                  child: Column(
                    children: [
                      AddressLabelChips(
                        selectedLabel: _labelController.text,
                        onSelected: (preset) {
                          setState(() => _labelController.text = preset);
                        },
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _labelController,
                        decoration: _decoration('التسمية (البيت، الجامعة...)'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال تسمية العنوان';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<Governorate>(
                        initialValue: _selectedGovernorate,
                        isExpanded: true,
                        decoration: _decoration('المحافظة'),
                        items: [
                          for (final gov in syrianGovernorates)
                            DropdownMenuItem<Governorate>(
                              value: gov,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(gov.name),
                                  Text(
                                    '\$${gov.shippingFee.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0578B7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        onChanged: _isSaving
                            ? null
                            : (value) {
                                if (value != null) {
                                  setState(() => _selectedGovernorate = value);
                                }
                              },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _areaController,
                        decoration: _decoration('المدينة أو المنطقة'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال المدينة أو المنطقة';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _streetController,
                        maxLines: 2,
                        decoration: _decoration('العنوان التفصيلي'),
                        validator: (value) {
                          if (value == null || value.trim().length < 5) {
                            return 'يرجى إدخال تفاصيل أوضح للعنوان';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: _decoration('رقم هاتف المستلم (إجباري)'),
                        validator: (value) {
                          final clean = value?.trim() ?? '';
                          if (clean.length < 8) {
                            return 'رقم هاتف المستلم إجباري';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: const Color(0xFF0578B7),
                        title: const Text(
                          'عنوان افتراضي',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        value: _isDefault,
                        onChanged: _isSaving
                            ? null
                            : (val) => setState(() => _isDefault = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0578B7),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditing ? 'حفظ التعديلات' : 'حفظ العنوان',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF8F9FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD0E1ED)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD0E1ED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0578B7), width: 1.5),
      ),
    );
  }
}
