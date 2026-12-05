import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

class CheckoutOptionsModel {
  final String pickupStore;
  final List<Governorate> governorates;
  final bool pickupOnly;
  final double exchangeRate;

  const CheckoutOptionsModel({
    required this.pickupStore,
    required this.governorates,
    required this.pickupOnly,
    required this.exchangeRate,
  });

  factory CheckoutOptionsModel.fromJson(Map<String, dynamic> json) {
    final store = json['pickupStore'];
    final pickupStoreName = store is Map<String, dynamic>
        ? (store['address'] ?? store['name'] ?? 'الجميلية، حلب').toString()
        : (store ?? json['storeAddress'] ?? 'الجميلية، حلب').toString();

    final rawGovs = json['governorates'] as List<dynamic>? ?? const [];
    final governorates = rawGovs.whereType<Map<String, dynamic>>().map((g) {
      return Governorate(
        id: (g['id'] ?? g['code'] ?? '').toString(),
        name: (g['name'] ?? g['nameAr'] ?? '').toString(),
        shippingFee:
            ((g['shippingFeeUsd'] ?? g['shippingFee'] ?? g['fee'] ?? 0) as num)
                .toDouble(),
      );
    }).toList();

    return CheckoutOptionsModel(
      pickupStore: pickupStoreName,
      governorates: governorates,
      pickupOnly: (json['pickupOnly'] as bool?) ?? false,
      exchangeRate: ((json['exchangeRate'] ?? 11500) as num).toDouble(),
    );
  }

  CheckoutOptions toEntity() {
    return CheckoutOptions(
      pickupStore: pickupStore,
      governorates: governorates,
      pickupOnly: pickupOnly,
      exchangeRate: exchangeRate,
    );
  }
}

class CheckoutPreviewModel {
  final double subtotal;
  final double offersDiscount;
  final double couponDiscount;
  final double shippingFee;
  final double totalUsd;
  final double exchangeRate;
  final double totalSyp;

  const CheckoutPreviewModel({
    required this.subtotal,
    required this.offersDiscount,
    required this.couponDiscount,
    required this.shippingFee,
    required this.totalUsd,
    required this.exchangeRate,
    required this.totalSyp,
  });

  factory CheckoutPreviewModel.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>? ?? json;
    final subtotal = ((totals['subtotalUsd'] ?? totals['subtotal'] ?? 0) as num)
        .toDouble();
    final offersDiscount =
        ((totals['offersDiscountUsd'] ?? totals['offersDiscount'] ?? 0) as num)
            .toDouble();
    final couponDiscount =
        ((totals['couponDiscountUsd'] ?? totals['couponDiscount'] ?? 0) as num)
            .toDouble();
    final shippingFee =
        ((totals['shippingFeeUsd'] ??
                    totals['shippingCostUsd'] ??
                    totals['shippingFee'] ??
                    0)
                as num)
            .toDouble();
    final totalUsd = ((totals['totalUsd'] ?? totals['total'] ?? 0) as num)
        .toDouble();
    final exchangeRate =
        ((json['exchangeRate'] ?? totals['exchangeRate'] ?? 11500) as num)
            .toDouble();
    final totalSyp = ((totals['totalSyp'] ?? (totalUsd * exchangeRate)) as num)
        .toDouble();

    return CheckoutPreviewModel(
      subtotal: subtotal,
      offersDiscount: offersDiscount,
      couponDiscount: couponDiscount,
      shippingFee: shippingFee,
      totalUsd: totalUsd,
      exchangeRate: exchangeRate,
      totalSyp: totalSyp,
    );
  }

  CheckoutPreview toEntity() {
    return CheckoutPreview(
      subtotal: subtotal,
      offersDiscount: offersDiscount,
      couponDiscount: couponDiscount,
      shippingFee: shippingFee,
      totalUsd: totalUsd,
      exchangeRate: exchangeRate,
      totalSyp: totalSyp,
    );
  }
}

class CreatedOrderModel {
  final Order order;

  const CreatedOrderModel(this.order);

  factory CreatedOrderModel.fromJson(
    Map<String, dynamic> json, {
    required PlaceOrderRequest fallbackRequest,
  }) {
    final rawTotals = json['totals'] as Map<String, dynamic>? ?? json;
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    final subtotal =
        ((rawTotals['subtotalUsd'] ?? rawTotals['subtotal'] ?? 0) as num)
            .toDouble();
    final offersDiscount =
        ((rawTotals['offersDiscountUsd'] ?? rawTotals['offersDiscount'] ?? 0)
                as num)
            .toDouble();
    final couponDiscount =
        ((rawTotals['couponDiscountUsd'] ?? rawTotals['couponDiscount'] ?? 0)
                as num)
            .toDouble();
    final shippingFee =
        ((rawTotals['shippingFeeUsd'] ??
                    rawTotals['shippingCostUsd'] ??
                    rawTotals['shippingFee'] ??
                    0)
                as num)
            .toDouble();
    final totalUsd = ((rawTotals['totalUsd'] ?? rawTotals['total'] ?? 0) as num)
        .toDouble();
    final exchangeRate =
        ((json['exchangeRate'] ?? rawTotals['exchangeRate'] ?? 11500) as num)
            .toDouble();
    final totalSyp =
        ((rawTotals['totalSyp'] ?? (totalUsd * exchangeRate)) as num)
            .toDouble();

    final rawDelivery = (json['deliveryMethod'] ?? json['deliveryType'] ?? '')
        .toString()
        .toUpperCase();
    final deliveryMethod = rawDelivery == 'PICKUP'
        ? DeliveryMethod.pickup
        : (rawDelivery == 'DELIVERY' || rawDelivery == 'SHIPPING'
              ? DeliveryMethod.shipping
              : fallbackRequest.deliveryMethod);

    final rawCurrency = (json['paymentCurrency'] ?? json['currency'] ?? '')
        .toString()
        .toUpperCase();
    final paymentCurrency = rawCurrency == 'SYP'
        ? PaymentCurrency.syp
        : (rawCurrency == 'USD'
              ? PaymentCurrency.usd
              : fallbackRequest.paymentCurrency);

    final createdAt = json['createdAt'] is String
        ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
        : DateTime.now();

    final items = rawItems.whereType<Map<String, dynamic>>().map((item) {
      final product = item['product'] as Map<String, dynamic>? ?? const {};
      return OrderItem(
        productId: (item['productId'] ?? product['id'] ?? '').toString(),
        variantId: (item['variantId'] ?? '').toString(),
        productName: (item['productName'] ?? product['name'] ?? 'منتج')
            .toString(),
        variantLabel: (item['variantLabel'] ?? '').toString(),
        imageUrl:
            (item['imageUrl'] ??
                    product['thumbUrl'] ??
                    product['imageUrl'] ??
                    'assets/images/products/keyboard_mech.png')
                .toString(),
        unitPrice:
            ((item['unitPriceUsd'] ??
                        item['finalUnitPriceUsd'] ??
                        item['unitPrice'] ??
                        0)
                    as num)
                .toDouble(),
        quantity: ((item['quantity'] ?? 1) as num).toInt(),
      );
    }).toList();

    final id = (json['id'] ?? json['orderId'] ?? '').toString();
    final number = (json['orderNumber'] ?? json['number'] ?? id).toString();

    return CreatedOrderModel(
      Order(
        id: id,
        number: number,
        status: OrderStatus.newOrder,
        timeline: [
          OrderTimelineStep(
            status: OrderStatus.newOrder,
            title: 'تم استلام الطلب',
            timestamp: createdAt,
            isCompleted: true,
          ),
        ],
        items: items,
        deliveryMethod: deliveryMethod,
        paymentCurrency: paymentCurrency,
        totals: OrderTotals(
          subtotal: subtotal,
          offersDiscount: offersDiscount,
          couponDiscount: couponDiscount,
          shippingFee: shippingFee,
          totalUsd: totalUsd,
        ),
        exchangeRate: exchangeRate,
        totalSyp: totalSyp,
        canCancel: (json['canCancel'] as bool?) ?? true,
        canRequestCancel: (json['canRequestCancel'] as bool?) ?? false,
        canRate: (json['canRate'] as bool?) ?? false,
        createdAt: createdAt,
      ),
    );
  }
}
