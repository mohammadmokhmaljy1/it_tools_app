import 'package:dio/dio.dart';

import 'package:it_tools_app/features/cart/data/models/cart_models.dart';

class CartApiException implements Exception {
  final String code;
  final String message;
  final int? maxQty;

  const CartApiException({
    required this.code,
    required this.message,
    this.maxQty,
  });

  @override
  String toString() => message;
}

abstract interface class CartRemoteDataSource {
  Future<CartModel> quoteGuestCart(List<Map<String, dynamic>> items);
  Future<CartModel> getCart();
  Future<CartModel> addItem({required String variantId, required int quantity});
  Future<CartModel> updateItemQuantity({
    required String itemId,
    required int quantity,
  });
  Future<CartModel> removeItem(String itemId);
  Future<CartModel> clearCart();
  Future<CartModel> mergeGuestCart(List<Map<String, dynamic>> items);
  Future<CartModel> applyCoupon(String code);
  Future<CartModel> removeCoupon();
  Future<List<CouponInfoModel>> getMyCoupons();
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final Dio _dio;

  const CartRemoteDataSourceImpl(this._dio);

  @override
  Future<CartModel> quoteGuestCart(List<Map<String, dynamic>> items) {
    return _execute(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/cart/quote',
        data: {'items': items},
      );
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> getCart() {
    return _execute(() async {
      final response = await _dio.get<Map<String, dynamic>>('/cart');
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> addItem({
    required String variantId,
    required int quantity,
  }) {
    return _execute(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/cart/items',
        data: {'variantId': variantId, 'quantity': quantity},
      );
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> updateItemQuantity({
    required String itemId,
    required int quantity,
  }) {
    return _execute(() async {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/cart/items/$itemId',
        data: {'quantity': quantity},
      );
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> removeItem(String itemId) {
    return _execute(() async {
      final response = await _dio.delete<Map<String, dynamic>>(
        '/cart/items/$itemId',
      );
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> clearCart() {
    return _execute(() async {
      final response = await _dio.delete<Map<String, dynamic>>('/cart');
      if (response.data == null || response.data!['data'] == null) {
        return CartModel.fromJson(const {});
      }
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> mergeGuestCart(List<Map<String, dynamic>> items) {
    return _execute(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/cart/merge',
        data: {'items': items},
      );
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> applyCoupon(String code) {
    return _execute(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/cart/coupon',
        data: {'code': code.trim()},
      );
      return _parseCart(response.data);
    });
  }

  @override
  Future<CartModel> removeCoupon() {
    return _execute(() async {
      final response = await _dio.delete<Map<String, dynamic>>('/cart/coupon');
      return _parseCart(response.data);
    });
  }

  @override
  Future<List<CouponInfoModel>> getMyCoupons() {
    return _execute(() async {
      final response = await _dio.get<Map<String, dynamic>>('/coupons');
      final rawData = response.data?['data'];
      final list = rawData is List
          ? rawData
          : (rawData is Map<String, dynamic>
                ? (rawData['coupons'] as List<dynamic>? ??
                      rawData['items'] as List<dynamic>? ??
                      const [])
                : const []);
      return list
          .whereType<Map<String, dynamic>>()
          .map(CouponInfoModel.fromJson)
          .toList();
    });
  }

  CartModel _parseCart(Map<String, dynamic>? root) {
    final rawData = root?['data'];
    if (rawData is Map<String, dynamic>) {
      return CartModel.fromJson(rawData);
    }
    if (root != null && root['items'] is List) {
      return CartModel.fromJson(root);
    }
    throw const CartApiException(
      code: 'INVALID_RESPONSE',
      message: 'استجابة السلة غير صالحة من الخادم',
    );
  }

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CartApiException {
      rethrow;
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map<String, dynamic>) {
        final error = body['error'] as Map<String, dynamic>? ?? body;
        final code = (error['code'] ?? 'SERVER_ERROR').toString();
        final message = (error['message'] ?? 'تعذّر تنفيذ العملية على السلة')
            .toString();
        final details = error['details'] as Map<String, dynamic>?;
        final maxQty = (details?['maxQty'] as num?)?.toInt();
        throw CartApiException(code: code, message: message, maxQty: maxQty);
      }
      throw const CartApiException(
        code: 'NETWORK_ERROR',
        message: 'تعذّر الاتصال بالخادم، تحقق من الإنترنت',
      );
    }
  }
}
