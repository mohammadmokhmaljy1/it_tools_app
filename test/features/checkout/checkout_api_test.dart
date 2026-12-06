import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:it_tools_app/features/checkout/data/repositories/api_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'reuses same Idempotency-Key on network retry and rotates after success',
    () async {
      final seenKeys = <String>[];
      int attempt = 0;

      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/orders' && options.method == 'POST') {
              attempt++;
              seenKeys.add(options.headers['Idempotency-Key'].toString());
              if (attempt == 1) {
                return handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.connectionError,
                  ),
                );
              }
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 201,
                  data: {
                    'data': {
                      'id': 'ord-900',
                      'orderNumber': 'IT-2026-900',
                      'deliveryMethod': 'PICKUP',
                      'paymentCurrency': 'USD',
                      'totals': {'subtotalUsd': 50, 'totalUsd': 50},
                    },
                  },
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final repo = ApiCheckoutRepository(
        remoteDataSource: CheckoutRemoteDataSourceImpl(dio),
      );
      final initialKey = repo.currentIdempotencyKey;
      const req = PlaceOrderRequest(
        deliveryMethod: DeliveryMethod.pickup,
        paymentCurrency: PaymentCurrency.usd,
      );

      await expectLater(
        repo.placeOrder(req),
        throwsA(isA<CheckoutApiException>()),
      );
      expect(repo.currentIdempotencyKey, initialKey);

      final order = await repo.placeOrder(req);
      expect(order.number, 'IT-2026-900');
      expect(seenKeys.length, 2);
      expect(seenKeys[0], initialKey);
      expect(seenKeys[1], initialKey);
      expect(repo.currentIdempotencyKey, isNot(initialKey));
    },
  );

  test(
    'handles PICKUP_ONLY and OPEN_ORDERS_LIMIT from server accurately',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/checkout/options') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': {
                      'pickupStore': 'الجميلية، حلب',
                      'pickupOnly': true,
                      'exchangeRate': 12000,
                      'governorates': [
                        {'id': 'aleppo', 'name': 'حلب', 'shippingFeeUsd': 3},
                      ],
                    },
                  },
                ),
              );
            }
            if (options.path == '/checkout/preview') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': {
                      'subtotalUsd': 40,
                      'shippingFeeUsd': 0,
                      'totalUsd': 40,
                      'exchangeRate': 12000,
                      'totalSyp': 480000,
                    },
                  },
                ),
              );
            }
            if (options.path == '/orders') {
              return handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: 422,
                    data: {
                      'error': {
                        'code': 'OPEN_ORDERS_LIMIT',
                        'message': 'تجاوزت الحد المسموح',
                      },
                    },
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final controller = CheckoutController(
        ApiCheckoutRepository(
          remoteDataSource: CheckoutRemoteDataSourceImpl(dio),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(controller.isPickupOnly, isTrue);
      expect(controller.deliveryMethod, DeliveryMethod.pickup);
      await controller.setDeliveryMethod(DeliveryMethod.shipping);
      expect(controller.deliveryMethod, DeliveryMethod.pickup);

      final result = await controller.placeOrder();
      expect(result, isNull);
      expect(
        controller.errorMessage,
        'عندك 3 طلبات مفتوحة، استلم أو ألغِ واحد منها أولاً',
      );
    },
  );

  test('flags shouldReturnToCart with alert message when server returns INSUFFICIENT_STOCK or CART_CHANGED', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path == '/checkout/options') {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': {
                    'pickupStore': 'الجميلية، حلب',
                    'pickupOnly': true,
                    'exchangeRate': 11500,
                    'governorates': [],
                  },
                },
              ),
            );
          }
          if (options.path == '/checkout/preview') {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': {
                    'subtotalUsd': 60,
                    'shippingFeeUsd': 0,
                    'totalUsd': 60,
                    'exchangeRate': 11500,
                    'totalSyp': 690000,
                  },
                },
              ),
            );
          }
          if (options.path == '/orders') {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 409,
                  data: {
                    'error': {
                      'code': 'INSUFFICIENT_STOCK',
                      'message': 'نفدت الكمية',
                    },
                  },
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          }
          return handler.next(options);
        },
      ),
    );

    final controller = CheckoutController(
      ApiCheckoutRepository(
        remoteDataSource: CheckoutRemoteDataSourceImpl(dio),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));

    final order = await controller.placeOrder();
    expect(order, isNull);
    expect(controller.shouldReturnToCart, isTrue);
    expect(
      controller.errorMessage,
      'نعتذر، تغيّرت الكمية المتوفرة لأحد المنتجات — يرجى مراجعة السلة',
    );
  });
}
