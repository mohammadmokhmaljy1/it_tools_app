import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/features/cart/data/local/catalog_variant_seeds.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/data/repositories/fake_cart_repository.dart';
import 'package:it_tools_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/data/repositories/fake_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/data/repositories/fake_orders_repository.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

void main() {
  group('Checkout & Orders Domain Repositories', () {
    Future<(ProviderContainer, CartRepository, String)>
    createTestContainer() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final defaultVariantId = CatalogVariantSeed.defaults.first.variantId;
      final cartRepo = FakeCartRepository(localStore: LocalCartStore(prefs));
      await cartRepo.addItem(defaultVariantId, 2);
      final ordersRepo = FakeOrdersRepository();

      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(cartRepo),
          fakeOrdersRepositoryProvider.overrideWithValue(ordersRepo),
          checkoutRepositoryProvider.overrideWithValue(
            FakeCheckoutRepository(
              ordersRepository: ordersRepo,
              cartRepository: cartRepo,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      return (container, cartRepo, defaultVariantId);
    }

    test(
      'FakeCheckoutRepository returns 14 governorates and pickup store',
      () async {
        final (container, _, _) = await createTestContainer();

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

    test(
      'preview calculates shipping and SYP total from CartRepository',
      () async {
        final (container, cartRepo, _) = await createTestContainer();
        final cart = await cartRepo.getCart();
        final checkoutRepo = container.read(checkoutRepositoryProvider);

        final pickupPreview = await checkoutRepo.preview(
          deliveryMethod: DeliveryMethod.pickup,
        );
        expect(pickupPreview.shippingFee, 0.0);
        expect(pickupPreview.totalUsd, cart.totals.total);

        final shippingPreview = await checkoutRepo.preview(
          deliveryMethod: DeliveryMethod.shipping,
          governorateId: 'aleppo',
        );
        expect(shippingPreview.shippingFee, 3.0);
        expect(shippingPreview.totalUsd, cart.totals.total + 3.0);
        expect(
          shippingPreview.totalSyp,
          (cart.totals.total + 3.0) * shippingPreview.exchangeRate,
        );
      },
    );

    test('placeOrder matches CartRepository items and totals and supports subsequent orders', () async {
      final (container, cartRepo, variantId) = await createTestContainer();
      final cartBeforeOrder = await cartRepo.getCart();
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
      expect(order.items.length, cartBeforeOrder.items.length);
      expect(
        order.items.first.variantId,
        cartBeforeOrder.items.first.variantId,
      );
      expect(order.items.first.quantity, cartBeforeOrder.items.first.quantity);
      expect(order.totals.totalUsd, cartBeforeOrder.totals.total + 3.0);

      expect((await cartRepo.getCart()).isEmpty, isFalse);

      final fetched = await ordersRepo.getOrderById(order.id);
      expect(fetched.number, order.number);

      await cartRepo.clear();
      await cartRepo.addItem(variantId, 1);

      final secondOrder = await checkoutRepo.placeOrder(
        const PlaceOrderRequest(
          deliveryMethod: DeliveryMethod.pickup,
          paymentCurrency: PaymentCurrency.usd,
        ),
      );
      expect(secondOrder.items.length, 1);
      expect(secondOrder.items.first.quantity, 1);
    });
  });
}
