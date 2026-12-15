import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

/// سطر منتج واحد داخل الطلب
class OrderItem {
  final String productId;
  final String variantId;
  final String productName;
  final String variantLabel;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final int? userRating;

  const OrderItem({
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.variantLabel,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    this.userRating,
  });

  double get lineTotal => unitPrice * quantity;
}

/// خطوة واحدة في الخط الزمني لتتبع الطلب
class OrderTimelineStep {
  final OrderStatus status;
  final String title;
  final DateTime? timestamp;
  final bool isCompleted;

  const OrderTimelineStep({
    required this.status,
    required this.title,
    this.timestamp,
    required this.isCompleted,
  });
}

/// طلب إلغاء مُرسل للإدارة (عندما يكون الطلب قيد التجهيز)
class CancelRequest {
  final String status;
  final String reason;
  final String? adminNote;

  const CancelRequest({
    required this.status,
    required this.reason,
    this.adminNote,
  });
}

/// ملخص مبالغ الطلب
class OrderTotals {
  final double subtotal;
  final double offersDiscount;
  final double couponDiscount;
  final double shippingFee;
  final double totalUsd;

  const OrderTotals({
    required this.subtotal,
    this.offersDiscount = 0,
    this.couponDiscount = 0,
    this.shippingFee = 0,
    required this.totalUsd,
  });
}

/// الكيان الكامل للطلب (الأعلام المنطقية تأتي جاهزة من Backend)
class Order {
  final String id;
  final String number;
  final OrderStatus status;
  final List<OrderTimelineStep> timeline;
  final List<OrderItem> items;
  final DeliveryMethod deliveryMethod;
  final Address? address;
  final PaymentCurrency paymentCurrency;
  final OrderTotals totals;
  final double exchangeRate;
  final double totalSyp;
  final CancelRequest? cancelRequest;
  final bool canCancel;
  final bool canRequestCancel;
  final bool canRate;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.number,
    required this.status,
    required this.timeline,
    required this.items,
    required this.deliveryMethod,
    this.address,
    required this.paymentCurrency,
    required this.totals,
    required this.exchangeRate,
    required this.totalSyp,
    this.cancelRequest,
    required this.canCancel,
    required this.canRequestCancel,
    required this.canRate,
    required this.createdAt,
  });
}
