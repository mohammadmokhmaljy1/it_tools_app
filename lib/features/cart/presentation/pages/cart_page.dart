import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/core/widgets/custom_bottom_nav_bar.dart';
import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/cart_items/cart_checkout_bar.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/cart_items/cart_coupon_section.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/cart_items/cart_item_card.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/cart_items/cart_summary_card.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/cart_items/my_coupons_sheet.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/empty_cart/empty_cart_view.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/guest_gate/guest_checkout_gate_sheet.dart';

class CartPage extends ConsumerStatefulWidget {
  final bool showBottomNav;
  const CartPage({super.key, this.showBottomNav = true});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _handleRemoveLine(
    CartController controller,
    CartLine line,
  ) async {
    await controller.removeItem(line.variantId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تم حذف "${line.product['name']}" من السلة'),
          backgroundColor: AppColors.navy900,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'تراجع',
            textColor: AppColors.orange,
            onPressed: () => controller.addItem(line.variantId, line.quantity),
          ),
        ),
      );
  }

  void _openLoginGate({String resumePath = AppRouter.cart}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => GuestCheckoutGateSheet(
        onCreateAccount: () {
          Navigator.pop(sheetContext);
          context.push(
            Uri(
              path: AppRouter.register,
              queryParameters: {'from': resumePath},
            ).toString(),
          );
        },
        onLogin: () {
          Navigator.pop(sheetContext);
          context.push(
            Uri(
              path: AppRouter.login,
              queryParameters: {'from': resumePath},
            ).toString(),
          );
        },
      ),
    );
  }

  Future<void> _handleApplyCoupon(
    CartController controller,
    String code,
  ) async {
    final outcome = await controller.applyCouponWithAuthCheck(code);
    if (!mounted) return;
    if (outcome == CouponApplyOutcome.applied) {
      _couponController.clear();
      return;
    }
    if (outcome == CouponApplyOutcome.requiresLogin) {
      _openLoginGate(resumePath: AppRouter.cart);
    }
  }

  Future<void> _handleOpenMyCoupons(CartController controller) async {
    final auth = ref.read(authStatusProvider);
    await auth.initialized;
    if (!mounted) return;
    if (!auth.isAuthenticated) {
      _openLoginGate(resumePath: AppRouter.cart);
      return;
    }
    await showMyCouponsSheet(
      context,
      onSelectCoupon: (code) => _handleApplyCoupon(controller, code),
    );
  }

  Future<void> _onCheckoutPressed() async {
    final auth = ref.read(authStatusProvider);
    await auth.initialized;
    if (!mounted) return;
    if (auth.isAuthenticated) {
      context.push(AppRouter.checkout);
      return;
    }
    _openLoginGate(resumePath: AppRouter.checkout);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(cartControllerProvider);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final cart = controller.cart;
        final items = cart.items;
        final hasStockIssue = items.any((line) => line.exceedsStock);

        return Scaffold(
          backgroundColor: items.isEmpty ? AppColors.surface : AppColors.pageBg,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'السلة',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (items.isNotEmpty)
                        Text(
                          '${cart.totalItemsCount} منتجات',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontSize: 13,
                            color: AppColors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? const EmptyCartView()
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          children: [
                            ...items.map(
                              (line) => _buildDismissibleItem(controller, line),
                            ),
                            const SizedBox(height: 6),
                            CartCouponSection(
                              couponController: _couponController,
                              isCouponApplied: cart.coupon != null,
                              appliedCouponCode: cart.coupon?.code ?? '',
                              appliedCouponDescription:
                                  cart.coupon?.description,
                              errorCode: controller.errorMessage,
                              onApplyCoupon: () => _handleApplyCoupon(
                                controller,
                                _couponController.text,
                              ),
                              onRemoveCoupon: controller.removeCoupon,
                              onOpenMyCoupons: () =>
                                  _handleOpenMyCoupons(controller),
                            ),
                            const SizedBox(height: 16),
                            CartSummaryCard(
                              isCouponApplied: cart.coupon != null,
                              appliedCouponCode: cart.coupon?.code ?? '',
                              subtotal: cart.totals.subtotal,
                              offersDiscount: cart.totals.offersDiscount,
                              couponDiscount: cart.totals.couponDiscount,
                              total: cart.totals.total,
                            ),
                          ],
                        ),
                ),
                if (items.isNotEmpty)
                  CartCheckoutBar(
                    hasStockIssue: hasStockIssue,
                    onCheckoutPressed: _onCheckoutPressed,
                  ),
              ],
            ),
          ),
          bottomNavigationBar: widget.showBottomNav
              ? CustomBottomNavBar(
                  currentIndex: 2,
                  onTap: (index) {
                    if (index == 0) context.go(AppRouter.home);
                    if (index == 1) context.go(AppRouter.categories);
                    if (index == 2) context.go(AppRouter.cart);
                    if (index == 3) context.go(AppRouter.favorites);
                    if (index == 4) context.go(AppRouter.profile);
                  },
                )
              : null,
        );
      },
    );
  }

  Widget _buildDismissibleItem(CartController controller, CartLine line) {
    final itemMap = <String, dynamic>{
      'name': line.product['name'] ?? '',
      'category': line.product['category'] ?? '',
      'variant': line.variantLabel,
      'price': line.finalUnitPrice,
      'oldPrice': line.unitPrice,
      'image': line.product['image'] ?? 'assets/images/products/keyboard.png',
      'quantity': line.quantity,
      'availableStock': line.availableStock,
    };

    return Dismissible(
      key: ValueKey(line.variantId),
      direction: DismissDirection.horizontal,
      onDismissed: (_) => _handleRemoveLine(controller, line),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
      child: CartItemCard(
        item: itemMap,
        onIncrement: () =>
            controller.updateQuantity(line.variantId, line.quantity + 1),
        onDecrement: () => line.quantity > 1
            ? controller.updateQuantity(line.variantId, line.quantity - 1)
            : _handleRemoveLine(controller, line),
        onRemove: () => _handleRemoveLine(controller, line),
      ),
    );
  }
}
