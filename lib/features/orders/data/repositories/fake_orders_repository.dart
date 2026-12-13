import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';
import 'package:it_tools_app/features/orders/domain/repositories/orders_repository.dart';

/// مستودع الطلبات التجريبي — يغطي جميع الحالات الثمانية لاختبار الشاشات
class FakeOrdersRepository implements OrdersRepository {
  final List<Order> _orders;

  FakeOrdersRepository({List<Order>? initialOrders})
    : _orders = List<Order>.from(initialOrders ?? _buildSeedOrders());

  /// إضافة طلب جديد تم إنشاؤه من شاشة إتمام الطلب
  void insertNewOrder(Order order) {
    _orders.insert(0, order);
  }

  @override
  Future<List<Order>> getOrders({bool? isOpen}) async {
    if (isOpen == null) return List<Order>.unmodifiable(_orders);
    return _orders.where((o) => o.status.isOpen == isOpen).toList();
  }

  @override
  Future<Order> getOrderById(String id) async {
    return _orders.firstWhere(
      (o) => o.id == id || o.number == id,
      orElse: () => throw StateError('ORDER_NOT_FOUND'),
    );
  }

  @override
  Future<Order> cancelOrder(String id, {String? reason}) async {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index < 0) throw StateError('ORDER_NOT_FOUND');
    final current = _orders[index];
    if (!current.canCancel) throw StateError('ORDER_CANNOT_CANCEL');

    final updated = Order(
      id: current.id,
      number: current.number,
      status: OrderStatus.cancelled,
      timeline: [
        ...current.timeline,
        OrderTimelineStep(
          status: OrderStatus.cancelled,
          title: 'تم إلغاء الطلب من قِبل العميل',
          timestamp: DateTime.now(),
          isCompleted: true,
        ),
      ],
      items: current.items,
      deliveryMethod: current.deliveryMethod,
      address: current.address,
      paymentCurrency: current.paymentCurrency,
      totals: current.totals,
      exchangeRate: current.exchangeRate,
      totalSyp: current.totalSyp,
      cancelRequest: CancelRequest(
        status: 'approved',
        reason: reason ?? 'إلغاء مباشر من العميل',
      ),
      canCancel: false,
      canRequestCancel: false,
      canRate: false,
      createdAt: current.createdAt,
    );
    _orders[index] = updated;
    return updated;
  }

  @override
  Future<Order> requestCancel(String id, {required String reason}) async {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index < 0) throw StateError('ORDER_NOT_FOUND');
    final current = _orders[index];
    if (!current.canRequestCancel) {
      throw StateError('CANCEL_REQUEST_NOT_ALLOWED');
    }

    final updated = Order(
      id: current.id,
      number: current.number,
      status: current.status,
      timeline: current.timeline,
      items: current.items,
      deliveryMethod: current.deliveryMethod,
      address: current.address,
      paymentCurrency: current.paymentCurrency,
      totals: current.totals,
      exchangeRate: current.exchangeRate,
      totalSyp: current.totalSyp,
      cancelRequest: CancelRequest(status: 'pending', reason: reason),
      canCancel: false,
      canRequestCancel: false,
      canRate: false,
      createdAt: current.createdAt,
    );
    _orders[index] = updated;
    return updated;
  }

  @override
  Future<void> rateOrderItems(
    String orderId,
    Map<String, int> ratingsByVariantId,
  ) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index < 0) throw StateError('ORDER_NOT_FOUND');
    final current = _orders[index];

    final ratedItems = current.items
        .map(
          (item) => OrderItem(
            productId: item.productId,
            variantId: item.variantId,
            productName: item.productName,
            variantLabel: item.variantLabel,
            imageUrl: item.imageUrl,
            unitPrice: item.unitPrice,
            quantity: item.quantity,
            userRating: ratingsByVariantId[item.variantId] ?? item.userRating,
          ),
        )
        .toList();

    _orders[index] = Order(
      id: current.id,
      number: current.number,
      status: current.status,
      timeline: current.timeline,
      items: ratedItems,
      deliveryMethod: current.deliveryMethod,
      address: current.address,
      paymentCurrency: current.paymentCurrency,
      totals: current.totals,
      exchangeRate: current.exchangeRate,
      totalSyp: current.totalSyp,
      cancelRequest: current.cancelRequest,
      canCancel: false,
      canRequestCancel: false,
      canRate: current.canRate,
      createdAt: current.createdAt,
    );
  }

  static List<Order> _buildSeedOrders() {
    const sampleItem = OrderItem(
      productId: 'p1',
      variantId: 'v1',
      productName: 'كيبورد ميكانيكي 75% لاسلكي بإضاءة RGB',
      variantLabel: 'اللون: أزرق / أبيض · السويتش: Blue',
      imageUrl: 'assets/images/products/keyboard_mech.png',
      unitPrice: 33.60,
      quantity: 1,
    );

    const aleppoAddress = Address(
      id: 'addr-1',
      label: 'المنزل',
      governorateId: 'aleppo',
      governorateName: 'حلب',
      details: 'الفرقان · شارع الجامعة · بناء 14',
      phone: '0933123456',
      isDefault: true,
    );

    Order makeOrder({
      required String id,
      required String number,
      required OrderStatus status,
      required int hoursAgo,
      DeliveryMethod method = DeliveryMethod.shipping,
      PaymentCurrency currency = PaymentCurrency.usd,
      bool canCancel = false,
      bool canRequestCancel = false,
      bool canRate = false,
    }) {
      final created = DateTime.now().subtract(Duration(hours: hoursAgo));
      final shippingFee = method == DeliveryMethod.shipping ? 3.0 : 0.0;
      final totalUsd = 33.60 + shippingFee;
      const rate = 11500.0;

      return Order(
        id: id,
        number: number,
        status: status,
        timeline: [
          OrderTimelineStep(
            status: OrderStatus.newOrder,
            title: 'تم استلام الطلب',
            timestamp: created,
            isCompleted: true,
          ),
          if (status != OrderStatus.newOrder && status != OrderStatus.cancelled)
            OrderTimelineStep(
              status: status,
              title: 'الحالة الحالية: ${status.arabicLabel}',
              timestamp: created.add(const Duration(minutes: 30)),
              isCompleted: true,
            ),
        ],
        items: const [sampleItem],
        deliveryMethod: method,
        address: method == DeliveryMethod.shipping ? aleppoAddress : null,
        paymentCurrency: currency,
        totals: OrderTotals(
          subtotal: 42.00,
          offersDiscount: 8.40,
          shippingFee: shippingFee,
          totalUsd: totalUsd,
        ),
        exchangeRate: rate,
        totalSyp: totalUsd * rate,
        canCancel: canCancel,
        canRequestCancel: canRequestCancel,
        canRate: canRate,
        createdAt: created,
      );
    }

    // تغطية جميع الحالات الثمانية (4 مفتوحة + 4 مغلقة)
    return [
      makeOrder(
        id: 'ord-1001',
        number: 'IT-2026-1001',
        status: OrderStatus.newOrder,
        hoursAgo: 1,
        canCancel: true,
      ),
      makeOrder(
        id: 'ord-1002',
        number: 'IT-2026-1002',
        status: OrderStatus.confirmed,
        hoursAgo: 3,
        canRequestCancel: true,
      ),
      makeOrder(
        id: 'ord-1003',
        number: 'IT-2026-1003',
        status: OrderStatus.outForDelivery,
        hoursAgo: 6,
      ),
      makeOrder(
        id: 'ord-1004',
        number: 'IT-2026-1004',
        status: OrderStatus.readyForPickup,
        hoursAgo: 8,
        method: DeliveryMethod.pickup,
        currency: PaymentCurrency.syp,
      ),
      makeOrder(
        id: 'ord-1005',
        number: 'IT-2026-1005',
        status: OrderStatus.completed,
        hoursAgo: 48,
        canRate: true,
      ),
      makeOrder(
        id: 'ord-1006',
        number: 'IT-2026-1006',
        status: OrderStatus.cancelled,
        hoursAgo: 72,
      ),
      makeOrder(
        id: 'ord-1007',
        number: 'IT-2026-1007',
        status: OrderStatus.refused,
        hoursAgo: 96,
      ),
      makeOrder(
        id: 'ord-1008',
        number: 'IT-2026-1008',
        status: OrderStatus.returned,
        hoursAgo: 120,
      ),
    ];
  }
}
