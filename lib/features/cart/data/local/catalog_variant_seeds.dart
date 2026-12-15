class CatalogVariantSeed {
  final String variantId;
  final Map<String, dynamic> product;
  final String variantLabel;
  final double unitPrice;
  final double finalUnitPrice;
  final int availableStock;

  const CatalogVariantSeed({
    required this.variantId,
    required this.product,
    required this.variantLabel,
    required this.unitPrice,
    required this.finalUnitPrice,
    required this.availableStock,
  });

  Map<String, dynamic> toJson() => {
    'variantId': variantId,
    'product': product,
    'variantLabel': variantLabel,
    'unitPrice': unitPrice,
    'finalUnitPrice': finalUnitPrice,
    'availableStock': availableStock,
  };

  factory CatalogVariantSeed.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    return CatalogVariantSeed(
      variantId: (json['variantId'] ?? '').toString(),
      product: rawProduct is Map<String, dynamic>
          ? Map<String, dynamic>.from(rawProduct)
          : <String, dynamic>{},
      variantLabel: (json['variantLabel'] ?? '').toString(),
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      finalUnitPrice: (json['finalUnitPrice'] as num?)?.toDouble() ?? 0.0,
      availableStock: (json['availableStock'] as num?)?.toInt() ?? 0,
    );
  }

  static const Map<String, dynamic> _keyboardProduct = {
    'id': 'p1',
    'name': 'كيبورد ميكانيكي 75% لاسلكي بإضاءة RGB',
    'category': 'كيبورد · Redragon',
    'image': 'assets/images/products/keyboard_mech.png',
  };

  static const List<CatalogVariantSeed> defaults = [
    CatalogVariantSeed(
      variantId: 'v1',
      product: _keyboardProduct,
      variantLabel: 'اللون: أزرق / أبيض · السويتش: Blue',
      unitPrice: 42.00,
      finalUnitPrice: 33.60,
      availableStock: 5,
    ),
    CatalogVariantSeed(
      variantId: 'v2',
      product: _keyboardProduct,
      variantLabel: 'اللون: أسود مطفي · السويتش: Red',
      unitPrice: 44.00,
      finalUnitPrice: 35.60,
      availableStock: 3,
    ),
    CatalogVariantSeed(
      variantId: 'v3',
      product: _keyboardProduct,
      variantLabel: 'اللون: أبيض ثلجي · السويتش: Brown',
      unitPrice: 43.00,
      finalUnitPrice: 34.60,
      availableStock: 4,
    ),
    CatalogVariantSeed(
      variantId: 'v4',
      product: _keyboardProduct,
      variantLabel: 'اللون: أزرق / أبيض · السويتش: Silver',
      unitPrice: 42.00,
      finalUnitPrice: 33.60,
      availableStock: 0,
    ),
  ];
}
