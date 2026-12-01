import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/presentation/widgets/checkout/checkout_address_form.dart';
import 'package:it_tools_app/features/checkout/presentation/widgets/checkout/checkout_delivery_method_section.dart';
import 'package:it_tools_app/features/checkout/presentation/widgets/checkout/checkout_payment_and_summary.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  bool _isHomeDelivery = true;
  String _selectedCity = 'حلب';

  final TextEditingController _areaController = TextEditingController(
    text: 'الفرقان',
  );
  final TextEditingController _streetController = TextEditingController(
    text: 'شارع الجامعة، بناء 12، الطابق 3',
  );
  final TextEditingController _phoneController = TextEditingController(
    text: '0944 123 456',
  );
  final TextEditingController _notesController = TextEditingController();

  double get _deliveryFee => _isHomeDelivery ? 3.00 : 0.00;

  @override
  void dispose() {
    _areaController.dispose();
    _streetController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartController = ref.watch(cartControllerProvider);

    return ListenableBuilder(
      listenable: cartController,
      builder: (context, _) {
        final Cart cart = cartController.cart;
        final int totalPieces = cart.totalItemsCount;
        final double subtotal = cart.totals.subtotal;
        final double totalDiscount =
            cart.totals.offersDiscount + cart.totals.couponDiscount;
        final double finalTotal = cart.isEmpty
            ? 0.0
            : cart.totals.total + _deliveryFee;
        final bool canConfirmOrder =
            !cart.isEmpty && cart.warnings.isEmpty && !cartController.isLoading;

        return Scaffold(
          backgroundColor: AppColors.pageBg,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (context.canPop()) context.pop();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderDefault),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'إتمام الطلب',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headingH3,
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: cart.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 48,
                                  color: AppColors.textTertiary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'السلة فارغة — لا يمكن إتمام الطلب',
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CheckoutDeliveryMethodSection(
                                isHomeDelivery: _isHomeDelivery,
                                onChanged: (val) =>
                                    setState(() => _isHomeDelivery = val),
                              ),
                              if (_isHomeDelivery) ...[
                                const SizedBox(height: 22),
                                CheckoutAddressForm(
                                  selectedCity: _selectedCity,
                                  onCityChanged: (city) {
                                    if (city != null) {
                                      setState(() => _selectedCity = city);
                                    }
                                  },
                                  areaController: _areaController,
                                  streetController: _streetController,
                                  phoneController: _phoneController,
                                ),
                              ],
                              const SizedBox(height: 22),
                              CheckoutPaymentAndSummary(
                                notesController: _notesController,
                                totalPieces: totalPieces,
                                subtotal: subtotal,
                                totalDiscount: totalDiscount,
                                isHomeDelivery: _isHomeDelivery,
                                selectedCity: _selectedCity,
                                deliveryFee: _deliveryFee,
                                finalTotal: finalTotal,
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.borderDefault, width: 0.8),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الإجمالي', style: AppTextStyles.caption),
                      Text(
                        '\$${finalTotal.toStringAsFixed(2)}',
                        style: AppTextStyles.priceLarge,
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: InkWell(
                      onTap: canConfirmOrder
                          ? () {
                              context.push(
                                AppRouter.orderSuccess,
                                extra: {
                                  'deliveryLabel': _isHomeDelivery
                                      ? 'توصيل إلى $_selectedCity'
                                      : 'استلام من المتجر',
                                  'totalAmount': finalTotal,
                                },
                              );
                            }
                          : null,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: canConfirmOrder
                              ? AppColors.actionPrimary
                              : AppColors.borderDefault,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'تأكيد الطلب',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: canConfirmOrder
                                ? AppColors.onBrand
                                : AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
