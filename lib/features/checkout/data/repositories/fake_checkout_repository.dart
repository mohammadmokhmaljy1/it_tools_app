import 'package:it_tools_app/features/cart/presentation/widgets/cart_items/cart_mock_data.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:it_tools_app/features/orders/data/repositories/fake_orders_repository.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

class FakeCheckoutRepository implements CheckoutRepository {
  final FakeOrdersRepository _ordersRepository;
  final double _exchangeRate;
  final bool _pickupOnly;

  FakeCheckoutRepository({
    required this._ordersRepository,
    this._exchangeRate = 11500.0,
    this._pickupOnly = false,
  });

  static const List<Governorate> syrianGovernorates = [
    Governorate(id: 'aleppo', name: 'حلب', shippingFee: 3.0),
    Governorate(id: 'damascus', name: 'دمشق', shippingFee: 5.0),
    Governorate(id: 'rif_dimashq', name: 'ريف دمشق', shippingFee: 5.0),
    Governorate(id: 'homs', name: 'حمص', shippingFee: 5.0),
    Governorate(id: 'hama', name: 'حماة', shippingFee: 4.5),
    Governorate(id: 'latakia', name: 'اللاذقية', shippingFee: 4.5),
    Governorate(id: 'tartus', name: 'طرطوس', shippingFee: 4.5),
    Governorate(id: 'idlib', name: 'إدلب', shippingFee: 4.0),
    Governorate(id: 'deir_ez_zor', name: 'دير الزور', shippingFee: 6.0),
    Governorate(id: 'hasakah', name: 'الحسكة', shippingFee: 6.0),
    Governorate(id: 'raqqa', name: 'الرقة', shippingFee: 6.0),
    Governorate(id: 'daraa', name: 'درعا', shippingFee: 6.0),
    Governorate(id: 'sweida', name: 'السويداء', shippingFee: 6.0),
    Governorate(id: 'quneitra', name: 'القنيطرة', shippingFee: 6.0),
  ];

  static const List<Address> defaultAddresses = [
    Address(
      id: 'addr-1',
      label: 'المنزل',
      governorateId: 'aleppo',
      governorateName: 'حلب',
      details: 'الفرقان · شارع الجامعة · بناء 14',
      phone: '0933123456',
      isDefault: true,
    ),
    Address(
      id: 'addr-2',
      label: 'السكن الجامعي',
      governorateId: 'aleppo',
      governorateName: 'حلب',
      details: 'المدينة الجامعية · الوحدة الرابعة',
      phone: '0944654321',
    ),
  ];

  @override
  Future<CheckoutOptions> getOptions() async {
    return CheckoutOptions(
      pickupStore: 'الجميلية، حلب',
      governorates: syrianGovernorates,
      pickupOnly: _pickupOnly,
      exchangeRate: _exchangeRate,
    );
  }

  @override
  Future<CheckoutPreview> preview({
    required DeliveryMethod deliveryMethod,
    String? governorateId,
    String? couponCode,
  }) async {
    final items = CartMockData.items;
    double subtotal = 0;
    double afterOffers = 0;

    for (final item in items) {
      final qty = (item['quantity'] as num?)?.toInt() ?? 1;
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final oldPrice = (item['oldPrice'] as num?)?.toDouble() ?? price;
      subtotal += oldPrice * qty;
      afterOffers += price * qty;
    }

    final offersDiscount = (subtotal - afterOffers).clamp(0.0, double.infinity);
    final normalizedCoupon = (couponCode ?? '').trim().toUpperCase();
    final couponDiscount = normalizedCoupon == 'UNI15'
        ? double.parse((afterOffers * 0.15).toStringAsFixed(2))
        : 0.0;

    double shippingFee = 0.0;
    if (deliveryMethod == DeliveryMethod.shipping) {
      final gov = syrianGovernorates.firstWhere(
        (g) => g.id == governorateId,
        orElse: () => syrianGovernorates.first,
      );
      shippingFee = gov.shippingFee;
    }

    final totalUsd = double.parse(
      (afterOffers - couponDiscount + shippingFee)
          .clamp(0.0, double.infinity)
          .toStringAsFixed(2),
    );
    final totalSyp = double.parse(
      (totalUsd * _exchangeRate).toStringAsFixed(0),
    );

    return CheckoutPreview(
      subtotal: double.parse(subtotal.toStringAsFixed(2)),
      offersDiscount: double.parse(offersDiscount.toStringAsFixed(2)),
      couponDiscount: couponDiscount,
      shippingFee: shippingFee,
      totalUsd: totalUsd,
      exchangeRate: _exchangeRate,
      totalSyp: totalSyp,
    );
  }

  @override
  Future<Order> placeOrder(PlaceOrderRequest request) async {
    final items = CartMockData.items;
    if (items.isEmpty) {
      throw StateError('CART_EMPTY');
    }

    final resolvedGovId =
        request.governorateId ??
        defaultAddresses
            .where((a) => a.id == request.addressId)
            .map((a) => a.governorateId)
            .firstOrNull ??
        'aleppo';

    final calc = await preview(
      deliveryMethod: request.deliveryMethod,
      governorateId: resolvedGovId,
      couponCode: request.couponCode,
    );

    final selectedAddress = request.deliveryMethod == DeliveryMethod.shipping
        ? defaultAddresses.firstWhere(
            (a) => a.id == request.addressId,
            orElse: () => defaultAddresses.first,
          )
        : null;

    final now = DateTime.now();
    final orderNumber = 'IT-${now.year}-${now.millisecondsSinceEpoch % 10000}';

    final orderItems = items
        .asMap()
        .entries
        .map(
          (entry) => OrderItem(
            productId: 'p${entry.key + 1}',
            variantId: 'v${entry.key + 1}',
            productName: (entry.value['name'] ?? '').toString(),
            variantLabel: (entry.value['variant'] ?? '').toString(),
            imageUrl: (entry.value['image'] ?? '').toString(),
            unitPrice: (entry.value['price'] as num?)?.toDouble() ?? 0.0,
            quantity: (entry.value['quantity'] as num?)?.toInt() ?? 1,
          ),
        )
        .toList();

    final createdOrder = Order(
      id: 'ord-${now.millisecondsSinceEpoch}',
      number: orderNumber,
      status: OrderStatus.newOrder,
      timeline: [
        OrderTimelineStep(
          status: OrderStatus.newOrder,
          title: 'تم استلام الطلب بنجاح',
          timestamp: now,
          isCompleted: true,
        ),
      ],
      items: orderItems,
      deliveryMethod: request.deliveryMethod,
      address: selectedAddress,
      paymentCurrency: request.paymentCurrency,
      totals: OrderTotals(
        subtotal: calc.subtotal,
        offersDiscount: calc.offersDiscount,
        couponDiscount: calc.couponDiscount,
        shippingFee: calc.shippingFee,
        totalUsd: calc.totalUsd,
      ),
      exchangeRate: calc.exchangeRate,
      totalSyp: calc.totalSyp,
      canCancel: true,
      canRequestCancel: false,
      canRate: false,
      createdAt: now,
    );

    _ordersRepository.insertNewOrder(createdOrder);
    CartMockData.items.clear();
    return createdOrder;
  }
}
