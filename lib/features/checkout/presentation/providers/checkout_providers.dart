import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:it_tools_app/core/network/dio_client.dart';
import 'package:it_tools_app/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:it_tools_app/features/checkout/data/repositories/api_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:it_tools_app/features/orders/data/repositories/fake_orders_repository.dart';
import 'package:it_tools_app/features/orders/domain/repositories/orders_repository.dart';

final fakeOrdersRepositoryProvider = Provider<FakeOrdersRepository>((ref) {
  return FakeOrdersRepository();
});

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return ref.watch(fakeOrdersRepositoryProvider);
});

final checkoutRemoteDataSourceProvider = Provider<CheckoutRemoteDataSource>((
  ref,
) {
  final dio = ref.watch(dioProvider);
  return CheckoutRemoteDataSourceImpl(dio);
});

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  final remoteDataSource = ref.watch(checkoutRemoteDataSourceProvider);
  return ApiCheckoutRepository(remoteDataSource: remoteDataSource);
});
