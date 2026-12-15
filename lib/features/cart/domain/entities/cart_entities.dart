/// سطر منتج واحد داخل سلة المشتريات
class CartLine {
  final String variantId;
  final Map<String, dynamic> product;
  final String variantLabel;
  final double unitPrice;
  final double finalUnitPrice;
  final int quantity;
  final int availableStock;

  const CartLine({
    required this.variantId,
    required this.product,
    required this.variantLabel,
    required this.unitPrice,
    required this.finalUnitPrice,
    required this.quantity,
    required this.availableStock,
  });

  /// إجمالي سعر هذا السطر حسب الكمية المختارة
  double get lineTotal => finalUnitPrice * quantity;

  /// هل الكمية المطلوبة تتجاوز المخزون المتوفر حالياً؟
  bool get exceedsStock => quantity > availableStock || availableStock <= 0;

  CartLine copyWith({
    String? variantId,
    Map<String, dynamic>? product,
    String? variantLabel,
    double? unitPrice,
    double? finalUnitPrice,
    int? quantity,
    int? availableStock,
  }) {
    return CartLine(
      variantId: variantId ?? this.variantId,
      product: product ?? this.product,
      variantLabel: variantLabel ?? this.variantLabel,
      unitPrice: unitPrice ?? this.unitPrice,
      finalUnitPrice: finalUnitPrice ?? this.finalUnitPrice,
      quantity: quantity ?? this.quantity,
      availableStock: availableStock ?? this.availableStock,
    );
  }
}

/// الكوبون المطبّق على السلة
class AppliedCoupon {
  final String code;
  final String description;
  final double discount;

  const AppliedCoupon({
    required this.code,
    required this.description,
    required this.discount,
  });
}

/// ملخص حسابات السلة
class CartTotals {
  final double subtotal;
  final double offersDiscount;
  final double couponDiscount;
  final double total;

  const CartTotals({
    this.subtotal = 0,
    this.offersDiscount = 0,
    this.couponDiscount = 0,
    this.total = 0,
  });
}

/// كيان السلة الكامل
class Cart {
  final List<CartLine> items;
  final AppliedCoupon? coupon;
  final CartTotals totals;
  final List<String> warnings;

  const Cart({
    this.items = const [],
    this.coupon,
    this.totals = const CartTotals(),
    this.warnings = const [],
  });

  bool get isEmpty => items.isEmpty;

  /// مجموع عدد القطع الفعلي في السلة (يُستخدم لشارة أيقونة السلة السفلية)
  int get totalItemsCount =>
      items.fold<int>(0, (sum, line) => sum + line.quantity);
}
