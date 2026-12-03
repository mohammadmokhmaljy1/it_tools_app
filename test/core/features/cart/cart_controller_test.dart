import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:it_tools_app/features/cart/data/models/cart_models.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';

class _MockCartRemoteDataSource implements CartRemoteDataSource {
  List<Map<String, dynamic>> _lastItems = const [];
  String? _couponCode;

  CartModel _buildQuotedModel() {
    const unitPrice = 42.0;
    const finalUnitPrice = 33.6;
    const maxStock = 5;

    final lines = <CartLineModel>[];
    double subtotal = 0;
    double afterOffers = 0;

    for (final raw in _lastItems) {
      final variantId = raw['variantId'].toString();
      final requestedQty = (raw['quantity'] as num).toInt();
      final qty = requestedQty.clamp(1, maxStock);
      lines.add(
        CartLineModel(
          itemId: variantId,
          variantId: variantId,
          product: {'id': 'p1', 'name': 'كيبورد ميكانيكي'},
          variantLabel: 'أزرق',
          unitPrice: unitPrice,
          finalUnitPrice: finalUnitPrice,
          quantity: qty,
          availableStock: maxStock,
        ),
      );
      subtotal += unitPrice * qty;
      afterOffers += finalUnitPrice * qty;
    }

    final offersDiscount = subtotal - afterOffers;
    final couponDiscount = _couponCode == 'UNI15' && afterOffers > 0
        ? double.parse((afterOffers * 0.15).toStringAsFixed(2))
        : 0.0;

    return CartModel(
      items: lines,
      coupon: _couponCode == 'UNI15' && afterOffers > 0
          ? AppliedCouponModel(
              code: 'UNI15',
              description: 'خصم 15%',
              discount: couponDiscount,
            )
          : null,
      totals: CartTotalsModel(
        subtotal: subtotal,
        offersDiscount: offersDiscount,
        couponDiscount: couponDiscount,
        total: double.parse((afterOffers - couponDiscount).toStringAsFixed(2)),
      ),
    );
  }

  @override
  Future<CartModel> quoteGuestCart(List<Map<String, dynamic>> items) async {
    _lastItems = items;
    return _buildQuotedModel();
  }

  @override
  Future<CartModel> applyCoupon(String code) async {
    _couponCode = code.trim().toUpperCase();
    return _buildQuotedModel();
  }

  @override
  Future<CartModel> removeCoupon() async {
    _couponCode = null;
    return _buildQuotedModel();
  }

  @override
  Future<CartModel> getCart() async => _buildQuotedModel();

  @override
  Future<CartModel> addItem({
    required String variantId,
    required int quantity,
  }) async => _buildQuotedModel();

  @override
  Future<CartModel> updateItemQuantity({
    required String itemId,
    required int quantity,
  }) async => _buildQuotedModel();

  @override
  Future<CartModel> removeItem(String itemId) async => _buildQuotedModel();

  @override
  Future<CartModel> clearCart() async {
    _lastItems = const [];
    _couponCode = null;
    return _buildQuotedModel();
  }

  @override
  Future<CartModel> mergeGuestCart(List<Map<String, dynamic>> items) async =>
      _buildQuotedModel();

  @override
  Future<List<CouponInfoModel>> getMyCoupons() => throw UnimplementedError();
}

void main() {
  group('CartController & LocalCartStore', () {
    Future<ProviderContainer> createContainer() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final mockRemote = _MockCartRemoteDataSource();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          cartRemoteDataSourceProvider.overrideWithValue(mockRemote),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test(
      'adds items, persists locally, and updates cartCountProvider',
      () async {
        final container = await createContainer();
        final controller = container.read(cartControllerProvider);
        await controller.loadCart();

        expect(container.read(cartCountProvider), 0);

        await controller.addItem('v1', 2);
        expect(controller.cart.items.length, 1);
        expect(controller.cart.items.first.quantity, 2);
        expect(container.read(cartCountProvider), 2);
      },
    );

    test(
      'merges duplicate variant additions and clamps to availableStock',
      () async {
        final container = await createContainer();
        final controller = container.read(cartControllerProvider);
        await controller.loadCart();

        await controller.addItem('v1', 3);
        await controller.addItem('v1', 4);

        expect(controller.cart.items.length, 1);
        expect(controller.cart.items.first.quantity, 5);
        expect(container.read(cartCountProvider), 5);
      },
    );

    test(
      'updates quantity, removes item, and applies/removes coupon',
      () async {
        final container = await createContainer();
        final controller = container.read(cartControllerProvider);
        await controller.loadCart();

        await controller.addItem('v1', 2);
        final applied = await controller.applyCoupon('UNI15');
        expect(applied, isTrue);
        expect(controller.cart.coupon?.code, 'UNI15');
        expect(controller.cart.totals.couponDiscount, greaterThan(0));

        await controller.removeCoupon();
        expect(controller.cart.coupon, isNull);

        await controller.updateQuantity('v1', 1);
        expect(container.read(cartCountProvider), 1);

        await controller.removeItem('v1');
        expect(controller.cart.isEmpty, isTrue);
        expect(container.read(cartCountProvider), 0);
      },
    );
  });
}
