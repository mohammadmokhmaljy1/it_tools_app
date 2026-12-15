import 'package:uuid/uuid.dart';

import 'package:it_tools_app/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';

class ApiCheckoutRepository implements CheckoutRepository {
  final CheckoutRemoteDataSource _remoteDataSource;
  final Uuid _uuid;
  String _idempotencyKey;

  ApiCheckoutRepository({
    required this._remoteDataSource,
    Uuid uuid = const Uuid(),
  }) : _uuid = uuid,
       _idempotencyKey = uuid.v4();

  String get currentIdempotencyKey => _idempotencyKey;

  void regenerateIdempotencyKey() {
    _idempotencyKey = _uuid.v4();
  }

  @override
  Future<CheckoutOptions> getOptions() async {
    final model = await _remoteDataSource.getOptions();
    return model.toEntity();
  }

  @override
  Future<CheckoutPreview> preview({
    required DeliveryMethod deliveryMethod,
    String? governorateId,
    String? couponCode,
  }) async {
    final model = await _remoteDataSource.preview(
      deliveryMethod: deliveryMethod,
      governorateId: governorateId,
      couponCode: couponCode,
    );
    return model.toEntity();
  }

  @override
  Future<Order> placeOrder(PlaceOrderRequest request) async {
    final created = await _remoteDataSource.placeOrder(
      request: request,
      idempotencyKey: _idempotencyKey,
    );
    // يتجدد المفتاح فقط بعد نجاح إنشاء الطلب (ويبقى ثابتاً عند انقطاع الشبكة لإعادة المحاولة)
    regenerateIdempotencyKey();
    return created.order;
  }
}
