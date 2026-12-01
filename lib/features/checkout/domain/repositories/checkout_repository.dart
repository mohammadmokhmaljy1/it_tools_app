import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';

/// عقد مستودع إتمام الطلب والتسليم
abstract class CheckoutRepository {
  /// جلب خيارات التوصيل، المحافظات الـ 14، وسعر الصرف الحالي
  Future<CheckoutOptions> getOptions();

  /// معاينة الحساب النهائي (الشحن + الإجمالي بالدولار وبالليرة السورية)
  Future<CheckoutPreview> preview({
    required DeliveryMethod deliveryMethod,
    String? governorateId,
    String? couponCode,
  });

  /// تأكيد وإنشاء الطلبية وإرجاع كائن Order الجديد
  Future<Order> placeOrder(PlaceOrderRequest request);
}
