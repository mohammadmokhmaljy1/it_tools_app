import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/app/app.dart';
import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/features/auth/presentation/pages/login_page.dart';
import 'package:it_tools_app/features/auth/presentation/pages/register_page.dart';
import 'package:it_tools_app/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:it_tools_app/features/cart/data/local/catalog_variant_seeds.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/data/models/cart_models.dart';
import 'package:it_tools_app/features/cart/data/repositories/fake_cart_repository.dart';
import 'package:it_tools_app/features/cart/presentation/pages/cart_page.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/data/repositories/fake_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/presentation/pages/checkout_page.dart';
import 'package:it_tools_app/features/checkout/presentation/pages/guest_checkout_gate_page.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/home/presentation/pages/home_screen.dart';
import 'package:it_tools_app/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:it_tools_app/features/onboarding/presentation/providers/app_config_provider.dart';
import 'package:it_tools_app/features/orders/data/repositories/fake_orders_repository.dart';
import 'package:it_tools_app/features/orders/presentation/pages/my_orders_page.dart';

class _EmptyCartRemoteDataSource implements CartRemoteDataSource {
  CartModel get _empty => CartModel.fromJson(const {});

  @override
  Future<CartModel> addItem({
    required String variantId,
    required int quantity,
  }) async => _empty;

  @override
  Future<CartModel> applyCoupon(String code) async => _empty;

  @override
  Future<CartModel> clearCart() async => _empty;

  @override
  Future<CartModel> getCart() async => _empty;

  @override
  Future<CartModel> mergeGuestCart(List<Map<String, dynamic>> items) async =>
      _empty;

  @override
  Future<CartModel> quoteGuestCart(List<Map<String, dynamic>> items) async =>
      _empty;

  @override
  Future<CartModel> removeCoupon() async => _empty;

  @override
  Future<CartModel> removeItem(String itemId) async => _empty;

  @override
  Future<CartModel> updateItemQuantity({
    required String itemId,
    required int quantity,
  }) async => _empty;

  @override
  Future<List<CouponInfoModel>> getMyCoupons() => throw UnimplementedError();
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
  });

  for (final seenOnboarding in [false, true]) {
    testWidgets(
      'startup uses local onboarding state ($seenOnboarding) while config loads',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_seen': seenOnboarding,
        });
        final pendingConfig = Completer<Never>();
        final container = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWith((ref) => pendingConfig.future),
            cartRemoteDataSourceProvider.overrideWithValue(
              _EmptyCartRemoteDataSource(),
            ),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const ITToolsApp(),
          ),
        );

        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(
          find.byType(seenOnboarding ? HomeScreen : OnboardingScreen),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('ITToolsApp opens login and registration routes', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWith((ref) async => null),
        cartRemoteDataSourceProvider.overrideWithValue(
          _EmptyCartRemoteDataSource(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ITToolsApp(),
      ),
    );
    final router = container.read(storeRouterProvider);
    expect(find.byType(MaterialApp), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    router.go(AppRouter.checkout);
    await tester.pumpAndSettle();
    expect(find.byType(GuestCheckoutGatePage), findsOneWidget);

    router.go(AppRouter.register);
    await tester.pumpAndSettle();
    expect(find.byType(RegisterPage), findsOneWidget);

    router.go(AppRouter.cart);
    await tester.pumpAndSettle();
    final cartState = tester.state(find.byType(CartPage));

    router.push<void>(AppRouter.checkout);
    await tester.pumpAndSettle();
    expect(find.byType(GuestCheckoutGatePage), findsOneWidget);

    await container
        .read(authStatusProvider)
        .setAuthenticated(
          accessToken: 'test-access',
          refreshToken: 'test-refresh',
        );
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutPage), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(CartPage)), same(cartState));
  });

  testWidgets('orders require a session and open the selected details', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWith((ref) async => null),
        cartRemoteDataSourceProvider.overrideWithValue(
          _EmptyCartRemoteDataSource(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ITToolsApp(),
      ),
    );
    final router = container.read(storeRouterProvider);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    router.go(AppRouter.orders);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await container
        .read(authStatusProvider)
        .setAuthenticated(
          accessToken: 'test-access',
          refreshToken: 'test-refresh',
        );
    await tester.pumpAndSettle();
    expect(find.byType(MyOrdersPage), findsOneWidget);

    await tester.tap(find.text('التفاصيل').first);
    await tester.pumpAndSettle();
    expect(find.text('طلب #IT-2026-1001'), findsOneWidget);
    expect(tester.takeException(), isNull);

    router.go('${AppRouter.ratings}/ord-1001');
    await tester.pumpAndSettle();
    expect(find.text('التقييم متاح للطلبات المكتملة فقط'), findsOneWidget);

    router.go('${AppRouter.orders}/ord-1005');
    await tester.pumpAndSettle();
    final rateButton = find.text('قيّم المنتجات');

    await tester.ensureVisible(rateButton);
    await tester.tap(rateButton);
    await tester.pumpAndSettle();
    expect(find.text('كيبورد ميكانيكي 75% لاسلكي بإضاءة RGB'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'completes checkout, tracks order in /orders, and opens new order details',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final cartRepo = FakeCartRepository(localStore: LocalCartStore(prefs));
      await cartRepo.addItem(CatalogVariantSeed.defaults.first.variantId, 1);
      final ordersRepo = FakeOrdersRepository();

      final container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWith((ref) async => null),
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

      await container
          .read(authStatusProvider)
          .setAuthenticated(
            accessToken: 'test-access',
            refreshToken: 'test-refresh',
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ITToolsApp(),
        ),
      );
      final router = container.read(storeRouterProvider);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      router.go(AppRouter.checkout);
      await tester.pumpAndSettle();

      final confirmButton = find.text('تأكيد الطلب');
      await tester.ensureVisible(confirmButton);
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      final orders = await container.read(ordersRepositoryProvider).getOrders();
      final createdOrder = orders.first;
      expect(find.text('رقم الطلب #${createdOrder.number}'), findsOneWidget);

      final trackButton = find.text('تتبع الطلب');
      await tester.ensureVisible(trackButton);
      await tester.tap(trackButton);
      await tester.pumpAndSettle();

      expect(find.text('طلب #${createdOrder.number}'), findsOneWidget);

      await tester.tap(find.text('التفاصيل').first);
      await tester.pumpAndSettle();

      expect(find.text('طلب #${createdOrder.number}'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
