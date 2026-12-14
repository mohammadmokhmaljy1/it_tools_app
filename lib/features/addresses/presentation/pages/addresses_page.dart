import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';
import 'package:it_tools_app/features/addresses/data/repositories/fake_addresses_repository.dart';
import 'package:it_tools_app/features/addresses/presentation/pages/address_form_page.dart';
import 'package:it_tools_app/features/addresses/presentation/widgets/address_card.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

class AddressesPage extends ConsumerWidget {
  const AddressesPage({super.key});

  Future<void> _openForm(BuildContext context, {Address? initial}) async {
    await Navigator.of(context).push<Address>(
      MaterialPageRoute(
        builder: (_) => AddressFormPage(initialAddress: initial),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Address address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف العنوان'),
          content: Text('هل أنت متأكد من حذف عنوان «${address.label}»؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: Colors.white,
              ),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await ref.read(addressesControllerProvider.notifier).remove(address.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final addressesAsync = ref.watch(addressesControllerProvider);

    return Scaffold(
      backgroundColor: colors.bgPage,
      appBar: AppBar(
        backgroundColor: colors.bgPage,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'عناويني',
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.borderDefault),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: colors.textPrimary,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: addressesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('تعذّر تحميل العناوين، حاول مرة أخرى')),
          data: (addresses) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (addresses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        children: [
                          Icon(
                            Icons.location_off_outlined,
                            size: 52,
                            color: colors.brandBlue,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ما في عناوين بعد',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...addresses.map(
                      (addr) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AddressCard(
                          address: addr,
                          onEdit: () => _openForm(context, initial: addr),
                          onSetDefault: () => ref
                              .read(addressesControllerProvider.notifier)
                              .setDefault(addr.id),
                          onDelete: () => _confirmDelete(context, ref, addr),
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: () => _openForm(context),
                    icon: Icon(Icons.add, color: colors.brandBlue, size: 20),
                    label: Text(
                      addresses.isEmpty ? 'أضف عنوان' : 'إضافة عنوان جديد',
                      style: TextStyle(
                        color: colors.brandBlue,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: colors.bgSubtle,
                      side: BorderSide(
                        color: colors.actionDisabled,
                        width: 1.2,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: colors.statusInfoBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'رسوم التوصيل تُحسب حسب المحافظة. الاستلام من المتجر في الجميلية مجاني دائماً.',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: colors.brandBlue,
                              fontSize: 12.5,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.local_shipping_outlined,
                          color: colors.brandBlue,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
