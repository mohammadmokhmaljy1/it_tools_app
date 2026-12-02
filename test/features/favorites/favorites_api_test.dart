import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/storage/token_storage.dart';
import 'package:it_tools_app/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:it_tools_app/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:it_tools_app/features/favorites/presentation/providers/favorites_controller.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    'loads paginated favorites on login and clears on logout (BR-01)',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/favorites' && options.method == 'GET') {
              final page = options.queryParameters['page'] ?? 1;
              if (page == 1) {
                return handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'data': [
                        {
                          'id': 'prod-1',
                          'slug': 'mouse-1',
                          'name': 'ماوس لاسلكي',
                          'priceUsd': 25,
                          'finalPriceUsd': 20,
                          'discountPercent': 20,
                        },
                      ],
                      'meta': {'page': 1, 'totalPages': 2, 'hasNext': true},
                    },
                  ),
                );
              }
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': [
                      {
                        'product': {
                          'id': 'prod-2',
                          'slug': 'keyboard-2',
                          'name': 'لوحة مفاتيح ميكانيكية',
                          'priceUsd': 60,
                          'finalPriceUsd': 60,
                        },
                      },
                    ],
                    'meta': {'page': 2, 'totalPages': 2, 'hasNext': false},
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

      final repo = FavoritesRepositoryImpl(
        remoteDataSource: FavoritesRemoteDataSourceImpl(dio),
      );
      final controller = FavoritesController(repo, auth: auth);

      // زائر: المفضلة فارغة ولا يوجد اتصال بالسيرفر
      expect(controller.ids, isEmpty);

      // تسجيل الدخول: يحمّل كل الصفحات تلقائياً
      await auth.setAuthenticated(
        accessToken: 'access-123',
        refreshToken: 'refresh-123',
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(controller.ids, {'prod-1', 'prod-2'});
      expect(controller.products.length, 2);
      expect(controller.isFavorite('prod-2'), isTrue);

      // تسجيل الخروج: تُفرّغ المفضلة فوراً
      await auth.setGuest();
      expect(controller.ids, isEmpty);
      expect(controller.products, isEmpty);
    },
  );

  test(
    'optimistically toggles favorite and rolls back with error on failure',
    () async {
      bool shouldFail = false;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/favorites' && options.method == 'GET') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': [],
                    'meta': {'page': 1, 'totalPages': 1, 'hasNext': false},
                  },
                ),
              );
            }
            if (options.path == '/favorites/prod-9' &&
                options.method == 'POST') {
              if (shouldFail) {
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
                  data: {'success': true},
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final auth = AuthStatusNotifier(TokenStorage());
      await auth.setAuthenticated(
        accessToken: 'access-123',
        refreshToken: 'refresh-123',
      );

      final repo = FavoritesRepositoryImpl(
        remoteDataSource: FavoritesRemoteDataSourceImpl(dio),
      );
      final controller = FavoritesController(repo, auth: auth);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // نجاح الإضافة
      await controller.toggle('prod-9');
      expect(controller.isFavorite('prod-9'), isTrue);
      expect(controller.errorMessage, isNull);

      // فشل الحذف: يتراجع القلب وتظهر رسالة الخطأ
      shouldFail = true;
      await controller.toggle('prod-9');
      expect(controller.isFavorite('prod-9'), isTrue);
      expect(controller.errorMessage, isNotNull);
    },
  );

  test('ignores late load/toggle responses that arrive after logout or account switch', () async {
    final loadCompleter = Completer<Response<dynamic>>();
    final toggleCompleter = Completer<Response<dynamic>>();
    bool isSecondSession = false;

    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.path == '/favorites' && options.method == 'GET') {
            if (!isSecondSession) {
              final response = await loadCompleter.future;
              return handler.resolve(response);
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': [
                    {
                      'id': 'prod-account-b',
                      'slug': 'monitor-b',
                      'name': 'شاشة الحساب الثاني',
                      'priceUsd': 150,
                      'finalPriceUsd': 150,
                    },
                  ],
                  'meta': {'page': 1, 'totalPages': 1, 'hasNext': false},
                },
              ),
            );
          }
          if (options.path == '/favorites/prod-late' &&
              options.method == 'POST') {
            final response = await toggleCompleter.future;
            return handler.resolve(response);
          }
          return handler.next(options);
        },
      ),
    );

    final auth = AuthStatusNotifier(TokenStorage());
    await auth.setAuthenticated(
      accessToken: 'token-account-a',
      refreshToken: 'refresh-account-a',
    );

    final repo = FavoritesRepositoryImpl(
      remoteDataSource: FavoritesRemoteDataSourceImpl(dio),
    );
    final controller = FavoritesController(repo, auth: auth);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    // بدء toggle بطيء في الجلسة الأولى
    final pendingToggle = controller.toggle('prod-late');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    // تسجيل الخروج قبل وصول ردود السيرفر
    await auth.setGuest();
    expect(controller.ids, isEmpty);
    expect(controller.products, isEmpty);

    // وصول الردود المتأخرة من الجلسة الأولى بعد الخروج -> يجب تجاهلها بالكامل
    loadCompleter.complete(
      Response(
        requestOptions: RequestOptions(path: '/favorites'),
        statusCode: 200,
        data: {
          'data': [
            {
              'id': 'prod-account-a',
              'slug': 'mouse-a',
              'name': 'منتج الحساب الأول',
              'priceUsd': 25,
              'finalPriceUsd': 25,
            },
          ],
          'meta': {'page': 1, 'totalPages': 1, 'hasNext': false},
        },
      ),
    );
    toggleCompleter.complete(
      Response(
        requestOptions: RequestOptions(path: '/favorites/prod-late'),
        statusCode: 201,
        data: {'success': true},
      ),
    );
    await pendingToggle;
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(controller.ids, isEmpty);
    expect(controller.products, isEmpty);

    // تسجيل الدخول بحساب جديد -> يحمّل بيانات الحساب الثاني فقط
    isSecondSession = true;
    await auth.setAuthenticated(
      accessToken: 'token-account-b',
      refreshToken: 'refresh-account-b',
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(controller.ids, {'prod-account-b'});
    expect(controller.products.single.id, 'prod-account-b');
  });
}
