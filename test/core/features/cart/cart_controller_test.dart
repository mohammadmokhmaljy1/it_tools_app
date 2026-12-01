import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';

void main() {
  group('CartController & LocalCartStore', () {
    Future<ProviderContainer> createContainer() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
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
