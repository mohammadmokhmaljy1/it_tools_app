import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/data/repositories/fake_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:it_tools_app/features/orders/data/repositories/fake_orders_repository.dart';
import 'package:it_tools_app/features/orders/domain/repositories/orders_repository.dart';

final fakeOrdersRepositoryProvider = Provider<FakeOrdersRepository>((ref) {
  return FakeOrdersRepository();
});

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return ref.watch(fakeOrdersRepositoryProvider);
});

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  final ordersRepo = ref.watch(fakeOrdersRepositoryProvider);
  final cartRepo = ref.watch(cartRepositoryProvider);
  return FakeCheckoutRepository(
    ordersRepository: ordersRepo,
    cartRepository: cartRepo,
  );
});
