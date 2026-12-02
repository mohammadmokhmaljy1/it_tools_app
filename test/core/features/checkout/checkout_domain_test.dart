import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';
import 'package:it_tools_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

/// سلة ثابتة للاختبار: قطعة واحدة بسعر 42 بعد عرض إلى 33.60
class _StubCartRepository implements CartRepository {
  Cart _cart = const Cart(
    items: [
      CartLine(
        variantId: 'v-kb-blue',
        product: {
          'id': 'p-kb',
          'name': 'كيبورد ميكانيكي 75%',
          'image': 'assets/images/products/keyboard_mech.png',
        },
        variantLabel: 'اللون: أزرق · السويتش: Blue',
        unitPrice: 42.00,
        finalUnitPrice: 33.60,
        quantity: 1,
        availableStock: 5,
      ),
    ],
    totals: CartTotals(subtotal: 42.00, offersDiscount: 8.40, total: 33.60),
  );

  @override
  Future<Cart> getCart() async => _cart;

  @override
  Future<Cart> clear() async => _cart = const Cart();

  @override
  Future<Cart> addItem(String variantId, int quantity) async => _cart;

  @override
  Future<Cart> updateQuantity(String variantId, int quantity) async => _cart;

  @override
  Future<Cart> removeItem(String variantId) async => _cart;

  @override
  Future<Cart> applyCoupon(String code) async => _cart;

  @override
  Future<Cart> removeCoupon() async => _cart;
}

ProviderContainer _container() => ProviderContainer(
  overrides: [cartRepositoryProvider.overrideWithValue(_StubCartRepository())],
);

void main() {
  group('Checkout & Orders Domain Repositories', () {
    test(
      'FakeCheckoutRepository returns 14 governorates and pickup store',
      () async {
        final container = _container();
        addTearDown(container.dispose);

        final options = await container
            .read(checkoutRepositoryProvider)
            .getOptions();
        expect(options.pickupStore, 'الجميلية، حلب');
        expect(options.governorates.length, 14);
        expect(
          options.governorates.firstWhere((g) => g.id == 'aleppo').shippingFee,
          3.0,
        );
      },
    );

    test('preview calculates shipping and SYP total accurately', () async {
      final container = _container();
      addTearDown(container.dispose);

      final checkoutRepo = container.read(checkoutRepositoryProvider);

      final pickupPreview = await checkoutRepo.preview(
        deliveryMethod: DeliveryMethod.pickup,
      );
      expect(pickupPreview.shippingFee, 0.0);
      expect(pickupPreview.totalUsd, 33.60);

      final shippingPreview = await checkoutRepo.preview(
        deliveryMethod: DeliveryMethod.shipping,
        governorateId: 'aleppo',
      );
      expect(shippingPreview.shippingFee, 3.0);
      expect(shippingPreview.totalUsd, 36.60);
      expect(shippingPreview.totalSyp, 36.60 * shippingPreview.exchangeRate);
    });

    test('placeOrder creates new Order, adds it to OrdersRepository, from the real cart', () async {
      final container = _container();
      addTearDown(container.dispose);

      final checkoutRepo = container.read(checkoutRepositoryProvider);
      final ordersRepo = container.read(ordersRepositoryProvider);

      final order = await checkoutRepo.placeOrder(
        const PlaceOrderRequest(
          deliveryMethod: DeliveryMethod.shipping,
          addressId: 'addr-1',
          paymentCurrency: PaymentCurrency.syp,
        ),
      );

      expect(order.status, OrderStatus.newOrder);
      expect(order.canCancel, isTrue);
      expect(order.paymentCurrency, PaymentCurrency.syp);

      final fetched = await ordersRepo.getOrderById(order.id);
      expect(fetched.number, order.number);
      expect(order.items.single.variantId, 'v-kb-blue');
      expect(order.totals.totalUsd, 36.60);
    });
  });
}
