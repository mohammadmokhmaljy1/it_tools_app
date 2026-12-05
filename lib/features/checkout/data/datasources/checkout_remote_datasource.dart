import 'package:dio/dio.dart';

import 'package:it_tools_app/features/checkout/data/models/checkout_models.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

class CheckoutApiException implements Exception {
  final String code;
  final String message;

  const CheckoutApiException({required this.code, required this.message});

  @override
  String toString() => message;
}

abstract interface class CheckoutRemoteDataSource {
  Future<CheckoutOptionsModel> getOptions();

  Future<CheckoutPreviewModel> preview({
    required DeliveryMethod deliveryMethod,
    String? governorateId,
    String? couponCode,
  });

  Future<CreatedOrderModel> placeOrder({
    required PlaceOrderRequest request,
    required String idempotencyKey,
  });
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  final Dio _dio;

  const CheckoutRemoteDataSourceImpl(this._dio);

  @override
  Future<CheckoutOptionsModel> getOptions() {
    return _execute(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/checkout/options',
      );
      return CheckoutOptionsModel.fromJson(_extractData(response.data));
    });
  }

  @override
  Future<CheckoutPreviewModel> preview({
    required DeliveryMethod deliveryMethod,
    String? governorateId,
    String? couponCode,
  }) {
    return _execute(() async {
      final payload = <String, dynamic>{
        'deliveryMethod': deliveryMethod == DeliveryMethod.pickup
            ? 'PICKUP'
            : 'DELIVERY',
        if (governorateId != null && governorateId.isNotEmpty)
          'governorateId': governorateId,
        if (couponCode != null && couponCode.trim().isNotEmpty)
          'couponCode': couponCode.trim(),
      };
      final response = await _dio.post<Map<String, dynamic>>(
        '/checkout/preview',
        data: payload,
      );
      return CheckoutPreviewModel.fromJson(_extractData(response.data));
    });
  }

  @override
  Future<CreatedOrderModel> placeOrder({
    required PlaceOrderRequest request,
    required String idempotencyKey,
  }) {
    return _execute(() async {
      final payload = <String, dynamic>{
        'deliveryMethod': request.deliveryMethod == DeliveryMethod.pickup
            ? 'PICKUP'
            : 'DELIVERY',
        'paymentCurrency': request.paymentCurrency == PaymentCurrency.syp
            ? 'SYP'
            : 'USD',
        if (request.addressId != null && request.addressId!.isNotEmpty)
          'addressId': request.addressId,
        if (request.governorateId != null && request.governorateId!.isNotEmpty)
          'governorateId': request.governorateId,
        if (request.couponCode != null && request.couponCode!.trim().isNotEmpty)
          'couponCode': request.couponCode!.trim(),
        if (request.notes != null && request.notes!.trim().isNotEmpty)
          'notes': request.notes!.trim(),
      };

      final response = await _dio.post<Map<String, dynamic>>(
        '/orders',
        data: payload,
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      );
      return CreatedOrderModel.fromJson(
        _extractData(response.data),
        fallbackRequest: request,
      );
    });
  }

  Map<String, dynamic> _extractData(Map<String, dynamic>? root) {
    final raw = root?['data'];
    if (raw is Map<String, dynamic>) return raw;
    if (root != null) return root;
    throw const CheckoutApiException(
      code: 'INVALID_RESPONSE',
      message: 'استجابة إتمام الطلب غير صالحة من الخادم',
    );
  }

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CheckoutApiException {
      rethrow;
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map<String, dynamic>) {
        final error = body['error'] as Map<String, dynamic>? ?? body;
        final code = (error['code'] ?? 'SERVER_ERROR').toString();
        final message =
            (error['message'] ?? 'تعذّر إتمام الطلب، يرجى المحاولة مرة أخرى')
                .toString();
        throw CheckoutApiException(code: code, message: message);
      }
      throw const CheckoutApiException(
        code: 'NETWORK_ERROR',
        message: 'تعذّر الاتصال بالخادم، تحقق من الإنترنت ثم أعد المحاولة',
      );
    }
  }
}
