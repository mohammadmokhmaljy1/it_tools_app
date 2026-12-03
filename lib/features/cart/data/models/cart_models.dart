import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';

class CartLineModel {
  final String itemId;
  final String variantId;
  final Map<String, dynamic> product;
  final String variantLabel;
  final double unitPrice;
  final double finalUnitPrice;
  final int quantity;
  final int availableStock;

  const CartLineModel({
    required this.itemId,
    required this.variantId,
    required this.product,
    required this.variantLabel,
    required this.unitPrice,
    required this.finalUnitPrice,
    required this.quantity,
    required this.availableStock,
  });

  factory CartLineModel.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'] as Map<String, dynamic>? ?? const {};
    final variant = json['variant'] as Map<String, dynamic>? ?? const {};
    final variantId = (json['variantId'] ?? variant['id'] ?? json['id'] ?? '')
        .toString();
    final itemId = (json['id'] ?? json['itemId'] ?? variantId).toString();

    final productMap = <String, dynamic>{
      'id': (rawProduct['id'] ?? json['productId'] ?? '').toString(),
      'slug': (rawProduct['slug'] ?? '').toString(),
      'name': (rawProduct['name'] ?? json['productName'] ?? '').toString(),
      'image':
          (rawProduct['thumbUrl'] ??
                  rawProduct['imageUrl'] ??
                  rawProduct['image'] ??
                  json['imageUrl'] ??
                  '')
              .toString(),
      'category':
          (rawProduct['categoryName'] ??
                  (rawProduct['brand'] is Map
                      ? (rawProduct['brand'] as Map)['name']
                      : '') ??
                  '')
              .toString(),
      'itemId': itemId,
    };

    final attrs = variant['attributes'] as List<dynamic>? ?? const [];
    final builtLabel = attrs
        .whereType<Map<String, dynamic>>()
        .map((a) => '${a['name'] ?? ''}: ${a['value'] ?? ''}')
        .where((s) => s.trim() != ':')
        .join(' · ');

    final variantLabel =
        (json['variantLabel'] as String?) ??
        (variant['label'] as String?) ??
        (variant['title'] as String?) ??
        builtLabel;

    final unitPrice =
        ((json['unitPriceUsd'] ?? json['unitPrice'] ?? variant['priceUsd'] ?? 0)
                as num)
            .toDouble();
    final finalUnitPrice =
        ((json['finalUnitPriceUsd'] ??
                    json['finalUnitPrice'] ??
                    variant['finalPriceUsd'] ??
                    unitPrice)
                as num)
            .toDouble();

    final quantity = ((json['quantity'] ?? 1) as num).toInt();
    final inStock =
        (json['inStock'] as bool?) ?? (variant['inStock'] as bool?) ?? true;
    final rawStock =
        (json['availableStock'] ??
                json['stock'] ??
                variant['stock'] ??
                (inStock ? 99 : 0))
            as num;

    return CartLineModel(
      itemId: itemId,
      variantId: variantId,
      product: productMap,
      variantLabel: variantLabel,
      unitPrice: unitPrice,
      finalUnitPrice: finalUnitPrice,
      quantity: quantity,
      availableStock: inStock ? rawStock.toInt() : 0,
    );
  }

  CartLine toEntity() {
    return CartLine(
      variantId: variantId,
      product: product,
      variantLabel: variantLabel,
      unitPrice: unitPrice,
      finalUnitPrice: finalUnitPrice,
      quantity: quantity,
      availableStock: availableStock,
    );
  }
}

class AppliedCouponModel {
  final String code;
  final String description;
  final double discount;

  const AppliedCouponModel({
    required this.code,
    required this.description,
    required this.discount,
  });

  factory AppliedCouponModel.fromJson(Map<String, dynamic> json) {
    return AppliedCouponModel(
      code: (json['code'] ?? '').toString(),
      description: (json['description'] ?? json['title'] ?? 'خصم كوبون')
          .toString(),
      discount: ((json['discountUsd'] ?? json['discount'] ?? 0) as num)
          .toDouble(),
    );
  }

  AppliedCoupon toEntity() {
    return AppliedCoupon(
      code: code,
      description: description,
      discount: discount,
    );
  }
}

class CouponInfoModel {
  final String id;
  final String code;
  final String description;
  final double? minOrderUsd;
  final DateTime? expiresAt;
  final String? organizationName;

  const CouponInfoModel({
    required this.id,
    required this.code,
    required this.description,
    this.minOrderUsd,
    this.expiresAt,
    this.organizationName,
  });

  bool get isOrgExclusive =>
      organizationName != null && organizationName!.trim().isNotEmpty;

  factory CouponInfoModel.fromJson(Map<String, dynamic> json) {
    final org = json['organization'];
    final orgName = org is Map<String, dynamic>
        ? (org['name'] ?? '').toString()
        : (json['organizationName'] ?? json['orgName'] ?? '').toString();

    final rawMin =
        json['minOrderUsd'] ?? json['minAmountUsd'] ?? json['minOrder'];
    final rawExpiry = json['expiresAt'] ?? json['endsAt'] ?? json['validUntil'];

    return CouponInfoModel(
      id: (json['id'] ?? json['code'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      description: (json['description'] ?? json['title'] ?? 'كوبون خصم')
          .toString(),
      minOrderUsd: rawMin is num ? rawMin.toDouble() : null,
      expiresAt: rawExpiry is String ? DateTime.tryParse(rawExpiry) : null,
      organizationName: orgName.trim().isEmpty ? null : orgName.trim(),
    );
  }
}

class CartTotalsModel {
  final double subtotal;
  final double offersDiscount;
  final double couponDiscount;
  final double total;

  const CartTotalsModel({
    required this.subtotal,
    required this.offersDiscount,
    required this.couponDiscount,
    required this.total,
  });

  factory CartTotalsModel.fromJson(Map<String, dynamic> json) {
    return CartTotalsModel(
      subtotal: ((json['subtotalUsd'] ?? json['subtotal'] ?? 0) as num)
          .toDouble(),
      offersDiscount:
          ((json['offersDiscountUsd'] ?? json['offersDiscount'] ?? 0) as num)
              .toDouble(),
      couponDiscount:
          ((json['couponDiscountUsd'] ?? json['couponDiscount'] ?? 0) as num)
              .toDouble(),
      total: ((json['totalUsd'] ?? json['total'] ?? 0) as num).toDouble(),
    );
  }

  CartTotals toEntity() {
    return CartTotals(
      subtotal: subtotal,
      offersDiscount: offersDiscount,
      couponDiscount: couponDiscount,
      total: total,
    );
  }
}

class CartModel {
  final List<CartLineModel> items;
  final AppliedCouponModel? coupon;
  final CartTotalsModel totals;
  final List<String> warnings;

  const CartModel({
    required this.items,
    this.coupon,
    required this.totals,
    this.warnings = const [],
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final rawCoupon = json['coupon'] as Map<String, dynamic>?;
    final rawTotals =
        json['totals'] as Map<String, dynamic>? ??
        json['summary'] as Map<String, dynamic>? ??
        json;
    final rawWarnings = json['warnings'] as List<dynamic>? ?? const [];

    return CartModel(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CartLineModel.fromJson)
          .toList(),
      coupon: rawCoupon != null && rawCoupon.isNotEmpty
          ? AppliedCouponModel.fromJson(rawCoupon)
          : null,
      totals: CartTotalsModel.fromJson(rawTotals),
      warnings: rawWarnings
          .map((w) {
            if (w is Map<String, dynamic>) {
              return (w['message'] ?? w['code'] ?? '').toString();
            }
            return w.toString();
          })
          .where((s) => s.isNotEmpty)
          .toList(),
    );
  }

  Cart toEntity() {
    return Cart(
      items: items.map((line) => line.toEntity()).toList(),
      coupon: coupon?.toEntity(),
      totals: totals.toEntity(),
      warnings: warnings,
    );
  }
}
