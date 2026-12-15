import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';

/// عقد مستودع السلة — يفصل واجهات التطبيق عن مصدر البيانات (محلي أو API)
abstract class CartRepository {
  Future<Cart> getCart();
  Future<Cart> addItem(String variantId, int quantity);
  Future<Cart> updateQuantity(String variantId, int quantity);
  Future<Cart> removeItem(String variantId);
  Future<Cart> clear();
  Future<Cart> applyCoupon(String code);
  Future<Cart> removeCoupon();
}
