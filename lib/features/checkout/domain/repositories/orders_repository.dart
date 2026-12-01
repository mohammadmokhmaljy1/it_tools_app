import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';

/// عقد مستودع الطلبات — يفصل واجهات الطلبات عن مصدر البيانات (محلي أو API)
abstract class OrdersRepository {
  /// جلب قائمة الطلبات (مع إمكانية الفلترة حسب المفتوحة/المغلقة)
  Future<List<Order>> getOrders({bool? isOpen});

  /// جلب تفاصيل طلب محدد
  Future<Order> getOrderById(String id);

  /// إلغاء فوري لطلب ما زال في حالة «جديد»
  Future<Order> cancelOrder(String id, {String? reason});

  /// إرسال طلب إلغاء للإدارة لطلب قيد التجهيز
  Future<Order> requestCancel(String id, {required String reason});

  /// إرسال تقييم بالنجوم لمنتجات طلب مكتمل
  Future<void> rateOrderItems(
    String orderId,
    Map<String, int> ratingsByVariantId,
  );
}
