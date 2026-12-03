import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:it_tools_app/features/cart/presentation/pages/cart_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/storage/token_storage.dart';
import 'package:it_tools_app/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/data/repositories/api_cart_repositories.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';

Map<String, dynamic> _cartPayload({
  required List<Map<String, dynamic>> items,
  required double subtotal,
  double offersDiscount = 0,
  double couponDiscount = 0,
}) {
  return {
    'data': {
      'items': items,
      'totals': {
        'subtotalUsd': subtotal,
        'offersDiscountUsd': offersDiscount,
        'couponDiscountUsd': couponDiscount,
        'totalUsd': subtotal - offersDiscount - couponDiscount,
      },
    },
  };
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test('GuestCartRepository quotes items from POST /cart/quote', () async {
    final prefs = await SharedPreferences.getInstance();
    final localStore = LocalCartStore(prefs);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path == '/cart/quote' && options.method == 'POST') {
            final reqItems = (options.data['items'] as List).cast<Map>();
            final qty = (reqItems.first['quantity'] as num).toInt();
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: _cartPayload(
                  items: [
                    {
                      'id': 'line-1',
                      'variantId': 'var-1',
                      'product': {'id': 'p-1', 'name': 'ماوس قيمنق'},
                      'unitPriceUsd': 30,
                      'finalUnitPriceUsd': 25,
                      'quantity': qty,
                      'availableStock': 10,
                    },
                  ],
                  subtotal: 30.0 * qty,
                  offersDiscount: 5.0 * qty,
                ),
              ),
            );
          }
          return handler.next(options);
        },
      ),
    );

    final repo = GuestCartRepository(
      localStore: localStore,
      remoteDataSource: CartRemoteDataSourceImpl(dio),
    );

    final cart = await repo.addItem('var-1', 2);
    expect(cart.items.length, 1);
    expect(cart.items.first.quantity, 2);
    expect(cart.totals.subtotal, 60.0);
    expect(cart.totals.offersDiscount, 10.0);
    expect(cart.totals.total, 50.0);
    expect(localStore.readItems().single.quantity, 2);
  });

  test(
    'merges guest cart on login via POST /cart/merge and clears local store',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final localStore = LocalCartStore(prefs);
      await localStore.writeItems([
        const LocalCartEntry(variantId: 'var-guest', quantity: 2),
      ]);

      bool mergeCalled = false;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/cart/merge' && options.method == 'POST') {
              mergeCalled = true;
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: _cartPayload(
                    items: [
                      {
                        'id': 'item-merged',
                        'variantId': 'var-guest',
                        'product': {'id': 'p-1', 'name': 'كيبورد ميكانيكي'},
                        'unitPriceUsd': 50,
                        'finalUnitPriceUsd': 50,
                        'quantity': 2,
                        'availableStock': 5,
                      },
                    ],
                    subtotal: 100.0,
                  ),
                ),
              );
            }
            if (options.path == '/cart' && options.method == 'GET') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: _cartPayload(items: const [], subtotal: 0),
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
      final controller = CartController(
        RemoteCartRepository(remoteDataSource: remote),
        auth: auth,
        localStore: localStore,
        remoteDataSource: remote,
      );

      await auth.setAuthenticated(accessToken: 'acc', refreshToken: 'ref');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(mergeCalled, isTrue);
      expect(localStore.readItems(), isEmpty);
      expect(controller.cart.items.single.variantId, 'var-guest');
      expect(controller.cart.totals.total, 100.0);

      // تسجيل الخروج يُفرّغ السلة المعروضة فوراً
      await auth.setGuest();
      expect(controller.cart.isEmpty, isTrue);
    },
  );

  test(
    'adjusts quantity automatically to maxQty on INSUFFICIENT_STOCK',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/cart' && options.method == 'GET') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: _cartPayload(items: const [], subtotal: 0),
                ),
              );
            }
            if (options.path == '/cart/items' && options.method == 'POST') {
              return handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: 409,
                    data: {
                      'error': {
                        'code': 'INSUFFICIENT_STOCK',
                        'message': 'الكمية المطلوبة غير متوفرة',
                        'details': {'maxQty': 2},
                      },
                    },
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
            }
            if (options.path == '/cart/items/var-stock' &&
                options.method == 'PATCH') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: _cartPayload(
                    items: [
                      {
                        'id': 'item-stock',
                        'variantId': 'var-stock',
                        'product': {'id': 'p-2', 'name': 'سماعة'},
                        'unitPriceUsd': 40,
                        'finalUnitPriceUsd': 40,
                        'quantity': 2,
                        'availableStock': 2,
                      },
                    ],
                    subtotal: 80.0,
                  ),
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final controller = CartController(
        RemoteCartRepository(remoteDataSource: CartRemoteDataSourceImpl(dio)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      await controller.addItem('var-stock', 5);
      expect(controller.cart.items.single.quantity, 2);
      expect(controller.errorMessage, contains('2'));
    },
  );
  testWidgets(
    'displays غير متوفر حالياً on CartItemCard when availableStock <= 0',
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
                          'id': 'item-oos',
                          'variantId': 'var-oos',
                          'product': {
                            'id': 'p-oos',
                            'name': 'سماعة رأس نفد مخزونها',
                            'image': 'assets/images/products/keyboard_mech.png',
                          },
                          'unitPriceUsd': 45,
                          'finalUnitPriceUsd': 45,
                          'quantity': 1,
                          'inStock': false,
                          'availableStock': 0,
                        },
                      ],
                      'totals': {'subtotalUsd': 45, 'totalUsd': 45},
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
          child: const MaterialApp(home: CartPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('سماعة رأس نفد مخزونها'), findsOneWidget);
      expect(find.text('غير متوفر حالياً'), findsOneWidget);
    },
  );
}
