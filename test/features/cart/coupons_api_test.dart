import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/storage/token_storage.dart';
import 'package:it_tools_app/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/presentation/pages/cart_page.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/cart/presentation/widgets/guest_gate/guest_checkout_gate_sheet.dart';
import 'package:it_tools_app/features/home/presentation/widgets/banners/university_offer_banner.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test('guest coupon attempt stores pendingCouponCode and auto-applies after login & merge', () async {
    final prefs = await SharedPreferences.getInstance();
    final localStore = LocalCartStore(prefs);
    await localStore.writeItems([
      const LocalCartEntry(variantId: 'var-1', quantity: 1),
    ]);

    final appliedCodes = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path == '/cart/quote' && options.method == 'POST') {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': {
                    'items': [
                      {
                        'id': 'line-1',
                        'variantId': 'var-1',
                        'product': {'id': 'p-1', 'name': 'ماوس'},
                        'unitPriceUsd': 40,
                        'finalUnitPriceUsd': 40,
                        'quantity': 1,
                        'availableStock': 5,
                      },
                    ],
                    'totals': {'subtotalUsd': 40, 'totalUsd': 40},
                  },
                },
              ),
            );
          }
          if (options.path == '/cart/merge' && options.method == 'POST') {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': {
                    'items': [
                      {
                        'id': 'item-1',
                        'variantId': 'var-1',
                        'product': {'id': 'p-1', 'name': 'ماوس'},
                        'unitPriceUsd': 40,
                        'finalUnitPriceUsd': 40,
                        'quantity': 1,
                        'availableStock': 5,
                      },
                    ],
                    'totals': {'subtotalUsd': 40, 'totalUsd': 40},
                  },
                },
              ),
            );
          }
          if (options.path == '/cart/coupon' && options.method == 'PUT') {
            final code = options.data['code'].toString();
            appliedCodes.add(code);
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': {
                    'items': [
                      {
                        'id': 'item-1',
                        'variantId': 'var-1',
                        'product': {'id': 'p-1', 'name': 'ماوس'},
                        'unitPriceUsd': 40,
                        'finalUnitPriceUsd': 40,
                        'quantity': 1,
                        'availableStock': 5,
                      },
                    ],
                    'coupon': {
                      'code': code,
                      'description': 'خصم 15%',
                      'discountUsd': 6,
                    },
                    'totals': {
                      'subtotalUsd': 40,
                      'couponDiscountUsd': 6,
                      'totalUsd': 34,
                    },
                  },
                },
              ),
            );
          }
          return handler.next(options);
        },
      ),
    );

    final auth = AuthStatusNotifier(TokenStorage());
    await auth.initialized;
    final remote = CartRemoteDataSourceImpl(dio);

    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWith((ref) => auth),
        sharedPreferencesProvider.overrideWithValue(prefs),
        cartRemoteDataSourceProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(cartControllerProvider);
    await controller.loadCart();

    // 1. محاولة الزائر تطبيق كوبون -> يحفظ الكوبون المعلّق ويطلب تسجيل الدخول
    final outcome = await controller.applyCouponWithAuthCheck('UNI15');
    expect(outcome, CouponApplyOutcome.requiresLogin);
    expect(controller.pendingCouponCode, 'UNI15');

    // 2. بعد تسجيل الدخول والدمج -> يُطبّق الكوبون تلقائياً
    await auth.setAuthenticated(accessToken: 'acc', refreshToken: 'ref');
    await Future<void>.delayed(const Duration(milliseconds: 60));

    expect(appliedCodes, ['UNI15']);
    expect(controller.cart.coupon?.code, 'UNI15');
    expect(controller.cart.totals.total, 34.0);
  });

  testWidgets(
    'displays COUPON_EXPIRED inline error and opens MyCouponsSheet to apply org coupon',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/cart' && options.method == 'GET') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': {
                      'items': [
                        {
                          'id': 'item-1',
                          'variantId': 'var-1',
                          'product': {
                            'id': 'p-1',
                            'name': 'كيبورد ميكانيكي',
                            'image': 'assets/images/products/keyboard_mech.png',
                          },

                          'unitPriceUsd': 50,
                          'finalUnitPriceUsd': 50,
                          'quantity': 1,
                          'availableStock': 5,
                        },
                      ],
                      'totals': {'subtotalUsd': 50, 'totalUsd': 50},
                    },
                  },
                ),
              );
            }
            if (options.path == '/coupons' && options.method == 'GET') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': [
                      {
                        'id': 'c-1',
                        'code': 'UNI15',
                        'description': 'خصم 15% لطلاب المعلوماتية',
                        'minOrderUsd': 20,
                        'expiresAt': '2026-12-30T00:00:00Z',
                        'organization': {'name': 'جامعة حلب'},
                      },
                    ],
                  },
                ),
              );
            }
            if (options.path == '/cart/coupon' && options.method == 'PUT') {
              final code = options.data['code'].toString();
              if (code == 'OLD10') {
                return handler.reject(
                  DioException(
                    requestOptions: options,
                    response: Response(
                      requestOptions: options,
                      statusCode: 422,
                      data: {
                        'error': {
                          'code': 'COUPON_EXPIRED',
                          'message': 'انتهت صلاحية هذا الكوبون',
                        },
                      },
                    ),
                    type: DioExceptionType.badResponse,
                  ),
                );
              }
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': {
                      'items': [
                        {
                          'id': 'item-1',
                          'variantId': 'var-1',
                          'product': {
                            'id': 'p-1',
                            'name': 'كيبورد ميكانيكي',
                            'image': 'assets/images/products/keyboard_mech.png',
                          },

                          'unitPriceUsd': 50,
                          'finalUnitPriceUsd': 50,
                          'quantity': 1,
                          'availableStock': 5,
                        },
                      ],
                      'coupon': {
                        'code': code,
                        'description': 'خصم 15%',
                        'discountUsd': 7.5,
                      },
                      'totals': {
                        'subtotalUsd': 50,
                        'couponDiscountUsd': 7.5,
                        'totalUsd': 42.5,
                      },
                    },
                  },
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );
      final auth = AuthStatusNotifier(TokenStorage());
      await auth.setAuthenticated(accessToken: 'acc', refreshToken: 'ref');
      final remote = CartRemoteDataSourceImpl(dio);
      final container = ProviderContainer(
        overrides: [
          authStatusProvider.overrideWith((ref) => auth),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cartRemoteDataSourceProvider.overrideWithValue(remote),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: CartPage()),
        ),
      );
      await tester.pumpAndSettle();
      // 1. إدخال كوبون منتهي الصلاحية -> تظهر رسالة COUPON_EXPIRED تحت الحقل
      await tester.enterText(find.byType(TextField), 'OLD10');
      await tester.tap(find.text('تطبيق'));
      await tester.pumpAndSettle();
      expect(find.text('انتهت صلاحية هذا الكوبون'), findsOneWidget);
      // 2. فتح نافذة «كوبوناتي» -> يظهر كوبون جامعة حلب وتطبيقه بنقرة
      await tester.tap(find.text('كوبوناتي'));
      await tester.pumpAndSettle();
      expect(find.text('UNI15'), findsOneWidget);
      expect(find.text('خاص بـ جامعة حلب'), findsOneWidget);
      await tester.tap(find.text('تطبيق').last);
      await tester.pumpAndSettle();
      expect(find.text('تم تطبيق كوبون UNI15 — خصم 15%'), findsOneWidget);
      expect(find.text('\$42.50'), findsOneWidget);
    },
  );

  testWidgets(
    'UniversityOfferBanner opens guest gate when guest taps استخدمه',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      final auth = AuthStatusNotifier(TokenStorage());
      await auth.initialized;
      final container = ProviderContainer(
        overrides: [
          authStatusProvider.overrideWith((ref) => auth),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cartRemoteDataSourceProvider.overrideWithValue(
            CartRemoteDataSourceImpl(dio),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: UniversityOfferBanner()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('استخدمه'));
      await tester.pumpAndSettle();
      expect(find.byType(GuestCheckoutGateSheet), findsOneWidget);
      expect(container.read(cartControllerProvider).pendingCouponCode, 'UNI15');
    },
  );
}
