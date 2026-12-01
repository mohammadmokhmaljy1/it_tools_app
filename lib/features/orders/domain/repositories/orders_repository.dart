import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';

abstract class OrdersRepository {
  Future<List<Order>> getOrders({bool? isOpen});
  Future<Order> getOrderById(String id);
  Future<Order> cancelOrder(String id, {String? reason});
  Future<Order> requestCancel(String id, {required String reason});
  Future<void> rateOrderItems(
    String orderId,
    Map<String, int> ratingsByVariantId,
  );
}
