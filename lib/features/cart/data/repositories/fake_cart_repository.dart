import 'package:it_tools_app/features/cart/data/local/catalog_variant_seeds.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';
import 'package:it_tools_app/features/cart/domain/repositories/cart_repository.dart';

class FakeCartRepository implements CartRepository {
  final LocalCartStore _localStore;
  final Map<String, CatalogVariantSeed> _catalog;
  AppliedCoupon? _coupon;

  FakeCartRepository({
    required this._localStore,
    List<CatalogVariantSeed>? variants,
  }) : _catalog = {
         for (final item in (variants ?? CatalogVariantSeed.defaults))
           item.variantId: item,
         ..._localStore.readVariantSeeds(),
       };

  /// تسجيل وحفظ بيانات متغير حي قادم من تفاصيل المنتج في الكتالوج والتخزين المحلي
  Future<void> registerVariantSeed(CatalogVariantSeed seed) async {
    _catalog[seed.variantId] = seed;
    await _localStore.saveVariantSeed(seed);
  }

  @override
  Future<Cart> getCart() async => _buildCart();

  @override
  Future<Cart> addItem(String variantId, int quantity) async {
    final seed = _catalog[variantId];
    if (quantity <= 0 || seed == null || seed.availableStock <= 0) {
      return _buildCart();
    }

    final entries = _localStore.readItems();
    final idx = entries.indexWhere((e) => e.variantId == variantId);
    if (idx >= 0) {
      final merged = (entries[idx].quantity + quantity).clamp(
        1,
        seed.availableStock,
      );
      entries[idx] = LocalCartEntry(variantId: variantId, quantity: merged);
    } else {
      entries.add(
        LocalCartEntry(
          variantId: variantId,
          quantity: quantity.clamp(1, seed.availableStock),
        ),
      );
    }

    await _localStore.writeItems(entries);
    return _buildCart();
  }

  @override
  Future<Cart> updateQuantity(String variantId, int quantity) async {
    if (quantity <= 0) return removeItem(variantId);
    final seed = _catalog[variantId];
    if (seed == null) return _buildCart();

    final entries = _localStore.readItems();
    final idx = entries.indexWhere((e) => e.variantId == variantId);
    if (idx >= 0) {
      final safeQty = seed.availableStock > 0
          ? quantity.clamp(1, seed.availableStock)
          : quantity;
      entries[idx] = LocalCartEntry(variantId: variantId, quantity: safeQty);
      await _localStore.writeItems(entries);
    }
    return _buildCart();
  }

  @override
  Future<Cart> removeItem(String variantId) async {
    final entries = _localStore.readItems()
      ..removeWhere((e) => e.variantId == variantId);
    await _localStore.writeItems(entries);
    if (entries.isEmpty) _coupon = null;
    return _buildCart();
  }

  @override
  Future<Cart> clear() async {
    await _localStore.clear();
    _coupon = null;
    return const Cart();
  }

  @override
  Future<Cart> applyCoupon(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) throw const FormatException('COUPON_EMPTY');
    if (normalized != 'UNI15') throw const FormatException('COUPON_INVALID');

    _coupon = const AppliedCoupon(
      code: 'UNI15',
      description: 'خصم 15%',
      discount: 0,
    );
    return _buildCart();
  }

  @override
  Future<Cart> removeCoupon() async {
    _coupon = null;
    return _buildCart();
  }

  Cart _buildCart() {
    final lines = <CartLine>[];
    final warnings = <String>[];
    double subtotal = 0;
    double afterOffers = 0;

    for (final entry in _localStore.readItems()) {
      final seed = _catalog[entry.variantId];
      if (seed == null) continue;

      if (entry.quantity > seed.availableStock) {
        warnings.add(
          'الكمية المطلوبة تتجاوز المخزون المتاح (${seed.availableStock})',
        );
      }
      lines.add(
        CartLine(
          variantId: seed.variantId,
          product: seed.product,
          variantLabel: seed.variantLabel,
          unitPrice: seed.unitPrice,
          finalUnitPrice: seed.finalUnitPrice,
          quantity: entry.quantity,
          availableStock: seed.availableStock,
        ),
      );
      subtotal += seed.unitPrice * entry.quantity;
      afterOffers += seed.finalUnitPrice * entry.quantity;
    }

    final offersDiscount = (subtotal - afterOffers).clamp(0.0, double.infinity);
    final couponDiscount = (_coupon != null && afterOffers > 0)
        ? double.parse((afterOffers * 0.15).toStringAsFixed(2))
        : 0.0;
    final activeCoupon = (_coupon != null && afterOffers > 0)
        ? AppliedCoupon(
            code: _coupon!.code,
            description: _coupon!.description,
            discount: couponDiscount,
          )
        : null;

    return Cart(
      items: lines,
      coupon: activeCoupon,
      totals: CartTotals(
        subtotal: double.parse(subtotal.toStringAsFixed(2)),
        offersDiscount: double.parse(offersDiscount.toStringAsFixed(2)),
        couponDiscount: couponDiscount,
        total: double.parse(
          (afterOffers - couponDiscount)
              .clamp(0.0, double.infinity)
              .toStringAsFixed(2),
        ),
      ),
      warnings: warnings,
    );
  }
}
