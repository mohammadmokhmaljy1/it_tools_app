import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/features/cart/data/local/catalog_variant_seeds.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/data/repositories/fake_cart_repository.dart';
import 'package:it_tools_app/features/cart/presentation/pages/cart_page.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/presentation/pages/checkout_page.dart';

void main() {
  group('Cart & Checkout Shared State Synchronization', () {
    testWidgets(
      'syncs items, quantities, coupon, and totals between CartPage and CheckoutPage, preserves state on back, and blocks empty checkout',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final router = GoRouter(
          initialLocation: '/cart',
          routes: [
            GoRoute(path: '/cart', builder: (_, _) => const CartPage()),
            GoRoute(path: '/checkout', builder: (_, _) => const CheckoutPage()),
          ],
        );

        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        final cartCtrl = container.read(cartControllerProvider);
        cartCtrl.registerVariantSeed(
          const CatalogVariantSeed(
            variantId: 'var-live-1',
            product: {
              'id': 'prod-live-1',
              'name': 'كيبورد ميكانيكي لاسلكي',
              'image': 'assets/images/products/keyboard_mech.png',
            },
            variantLabel: 'السويتش: Red',
            unitPrice: 50.0,
            finalUnitPrice: 40.0,
            availableStock: 5,
          ),
        );
        await cartCtrl.addItem('var-live-1', 2);
        await cartCtrl.applyCoupon('UNI15');
        await tester.pumpAndSettle();

        expect(cartCtrl.cart.totalItemsCount, 2);
        expect(cartCtrl.cart.totals.total, 68.00);

        router.push('/checkout');
        await tester.pumpAndSettle();

        expect(find.text('إتمام الطلب'), findsOneWidget);
        expect(find.text('\$71.00'), findsNWidgets(2));

        router.pop();
        await tester.pumpAndSettle();
        expect(cartCtrl.cart.totalItemsCount, 2);
        expect(cartCtrl.cart.coupon?.code, 'UNI15');

        await cartCtrl.clear();
        await tester.pumpAndSettle();
        router.push('/checkout');
        await tester.pumpAndSettle();

        expect(find.text('السلة فارغة — لا يمكن إتمام الطلب'), findsOneWidget);
        expect(find.text('\$0.00'), findsOneWidget);
      },
    );

    test('restores live product variant and quantity in a new repository instance after app restart', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      // 1. الجلسة الأولى: تسجيل متغير حي وإضافته للسلة
      final firstRepo = FakeCartRepository(localStore: LocalCartStore(prefs));
      await firstRepo.registerVariantSeed(
        const CatalogVariantSeed(
          variantId: 'var-restart-99',
          product: {
            'id': 'prod-restart-99',
            'name': 'سماعة رأس لاسلكية احترافية',
            'image': 'assets/images/products/keyboard_mech.png',
          },
          variantLabel: 'اللون: أسود',
          unitPrice: 60.0,
          finalUnitPrice: 48.0,
          availableStock: 4,
        ),
      );
      await firstRepo.addItem('var-restart-99', 3);

      // 2. محاكاة إعادة تشغيل التطبيق بإنشاء مستودع جديد على التخزين نفسه
      final restartedRepo = FakeCartRepository(
        localStore: LocalCartStore(prefs),
      );
      final restoredCart = await restartedRepo.getCart();

      expect(restoredCart.items.length, 1);
      expect(restoredCart.items.first.variantId, 'var-restart-99');
      expect(restoredCart.items.first.quantity, 3);
      expect(
        restoredCart.items.first.product['name'],
        'سماعة رأس لاسلكية احترافية',
      );
      expect(restoredCart.totals.total, 144.0);
    });
  });
}
