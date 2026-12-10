import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_controller.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/checkout/presentation/widgets/checkout/checkout_address_form.dart';
import 'package:it_tools_app/features/checkout/presentation/widgets/checkout/checkout_delivery_method_section.dart';
import 'package:it_tools_app/features/checkout/presentation/widgets/checkout/checkout_payment_and_summary.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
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

  @override
  void dispose() {
    _areaController.dispose();
    _streetController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder(
    CheckoutController controller,
    CartController cartController,
  ) async {
    final createdOrder = await controller.placeOrder(
      notes: _notesController.text.trim(),
    );
    if (!mounted) return;

    if (createdOrder == null) {
      final message =
          controller.errorMessage ??
          'تعذّر تأكيد الطلب، يرجى المحاولة مرة أخرى';
      if (controller.shouldReturnToCart) {
        controller.onCartChanged();
        await cartController.loadCart();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(message), backgroundColor: AppColors.danger),
          );
        context.go(AppRouter.cart);
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(message), backgroundColor: AppColors.danger),
        );
      return;
    }

    ref.invalidate(ordersRepositoryProvider);

    await cartController.clear();
    if (!mounted) return;

    final isPickup = createdOrder.deliveryMethod == DeliveryMethod.pickup;
    context.go(
      AppRouter.orderSuccess,
      extra: {
        'orderNumber': createdOrder.number,
        'isPickup': isPickup,
        'deliveryLabel': isPickup
            ? 'استلام من المتجر (${controller.pickupStore})'
            : 'توصيل إلى ${controller.activeGovernorate.name}',
        'totalAmount': createdOrder.totals.totalUsd,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(checkoutControllerProvider);
    final cartController = ref.watch(cartControllerProvider);

    return ListenableBuilder(
      listenable: Listenable.merge([controller, cartController]),
      builder: (context, _) {
        final Cart cart = cartController.cart;
        final preview = controller.preview;
        final isHomeDelivery =
            controller.deliveryMethod == DeliveryMethod.shipping;
        final int totalPieces = cart.totalItemsCount;
        final double subtotal = preview?.subtotal ?? cart.totals.subtotal;
        final double totalDiscount = preview != null
            ? (preview.offersDiscount + preview.couponDiscount)
            : (cart.totals.offersDiscount + cart.totals.couponDiscount);
        final double deliveryFee = cart.isEmpty
            ? 0.0
            : (preview?.shippingFee ??
                  (isHomeDelivery
                      ? controller.activeGovernorate.shippingFee
                      : 0.0));
        final double finalTotal = cart.isEmpty
            ? 0.0
            : (preview?.totalUsd ?? (cart.totals.total + deliveryFee));
        final double exchangeRate = preview?.exchangeRate ?? 11500.0;
        final double totalSyp =
            preview?.totalSyp ?? (finalTotal * exchangeRate);
        final bool canConfirmOrder =
            !cart.isEmpty &&
            cart.warnings.isEmpty &&
            !cartController.isLoading &&
            !controller.isPlacing;

        return Scaffold(
          backgroundColor: AppColors.pageBg,
          body: SafeArea(
            child: Column(
              children: [
                // 1. الشريط العلوي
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

                // 2. المحتوى القابل للتمرير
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
                      : controller.isLoading && preview == null
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CheckoutDeliveryMethodSection(
                                deliveryMethod: controller.deliveryMethod,
                                onChanged: controller.setDeliveryMethod,
                                pickupStore: controller.pickupStore,
                                shippingFee:
                                    controller.activeGovernorate.shippingFee,
                                pickupOnly: controller.isPickupOnly,
                              ),
                              if (isHomeDelivery) ...[
                                const SizedBox(height: 22),
                                CheckoutAddressForm(
                                  selectedAddress: controller.selectedAddress,
                                  savedAddresses: controller.savedAddresses,
                                  governorates: controller.governorates,
                                  onAddressSelected: controller.selectAddress,
                                  onAddAddress: controller.addNewAddress,
                                  onCityChanged: (city) {
                                    if (city != null) {
                                      controller.selectGovernorateByName(city);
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
                                paymentCurrency: controller.paymentCurrency,
                                onCurrencyChanged:
                                    controller.setPaymentCurrency,
                                totalPieces: totalPieces,
                                subtotal: subtotal,
                                totalDiscount: totalDiscount,
                                isHomeDelivery: isHomeDelivery,
                                selectedCity: controller.activeGovernorate.name,
                                deliveryFee: deliveryFee,
                                finalTotal: finalTotal,
                                totalSyp: totalSyp,
                                exchangeRate: exchangeRate,
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          // 3. الشريط السفلي الثابت (نص سياسة الإلغاء + الإجمالي + زر تأكيد الطلب)
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.borderDefault, width: 0.8),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'يمكنك إلغاء الطلب مجاناً طالما حالته «جديد»',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الإجمالي', style: AppTextStyles.caption),
                          Text(
                            finalTotal.toStringAsFixed(2),
                            style: AppTextStyles.priceLarge,
                          ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: InkWell(
                          onTap: canConfirmOrder
                              ? () => _confirmOrder(controller, cartController)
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
                            child: controller.isPlacing
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.onBrand,
                                    ),
                                  )
                                : Text(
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
