import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:it_tools_app/features/cart/presentation/widgets/cart_items/cart_mock_data.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

void main() {
  group('Checkout & Orders Domain Repositories', () {
    setUp(() {
      CartMockData.items
        ..clear()
        ..add({
          'name': 'كيبورد ميكانيكي 75%',
          'variant': 'اللون: أزرق · السويتش: Blue',
          'price': 33.60,
          'oldPrice': 42.00,
          'image': 'assets/images/products/keyboard_mech.png',
          'quantity': 1,
        });
    });

    test(
      'FakeCheckoutRepository returns 14 governorates and pickup store',
      () async {
        final container = ProviderContainer();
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
      final container = ProviderContainer();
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

    test('placeOrder creates new Order, adds it to OrdersRepository, and clears cart', () async {
      final container = ProviderContainer();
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
      expect(CartMockData.items, isEmpty);
    });
  });
}
