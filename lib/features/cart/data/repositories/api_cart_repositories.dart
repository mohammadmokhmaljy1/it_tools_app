import 'package:it_tools_app/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';
import 'package:it_tools_app/features/cart/domain/repositories/cart_repository.dart';

/// مستودع سلة الزائر: يحفظ فقط {variantId, quantity} محلياً ويُسعّر من السيرفر عبر POST /cart/quote
class GuestCartRepository implements CartRepository {
  final LocalCartStore _localStore;
  final CartRemoteDataSource _remoteDataSource;
  String? _couponCode;

  GuestCartRepository({
    required this._localStore,
    required this._remoteDataSource,
  });

  List<Map<String, dynamic>> _buildQuotePayload(List<LocalCartEntry> entries) {
    return entries
        .where((e) => e.variantId.isNotEmpty && e.quantity > 0)
        .map((e) => {'variantId': e.variantId, 'quantity': e.quantity})
        .toList();
  }

  Future<Cart> _quoteEntries(List<LocalCartEntry> entries) async {
    if (entries.isEmpty) {
      _couponCode = null;
      return const Cart();
    }
    final model = await _remoteDataSource.quoteGuestCart(
      _buildQuotePayload(entries),
    );
    final quotedCart = model.toEntity();

    // مزامنة المعرّفات المحفوظة محلياً مع ما أرجعه السيرفر
    final validEntries = quotedCart.items
        .map(
          (line) => LocalCartEntry(
            variantId: line.variantId,
            quantity: line.quantity,
          ),
        )
        .toList();
    await _localStore.writeItems(validEntries);
    return quotedCart;
  }

  @override
  Future<Cart> getCart() async {
    final entries = _localStore.readItems();
    return _quoteEntries(entries);
  }

  @override
  Future<Cart> addItem(String variantId, int quantity) async {
    if (variantId.isEmpty || quantity <= 0) return getCart();

    final entries = List<LocalCartEntry>.of(_localStore.readItems());
    final idx = entries.indexWhere((e) => e.variantId == variantId);
    if (idx >= 0) {
      entries[idx] = LocalCartEntry(
        variantId: variantId,
        quantity: entries[idx].quantity + quantity,
      );
    } else {
      entries.add(LocalCartEntry(variantId: variantId, quantity: quantity));
    }

    final cart = await _quoteEntries(entries);
    return cart;
  }

  @override
  Future<Cart> updateQuantity(String variantId, int quantity) async {
    if (quantity <= 0) return removeItem(variantId);

    final entries = List<LocalCartEntry>.of(_localStore.readItems());
    final idx = entries.indexWhere((e) => e.variantId == variantId);
    if (idx >= 0) {
      entries[idx] = LocalCartEntry(variantId: variantId, quantity: quantity);
    } else {
      entries.add(LocalCartEntry(variantId: variantId, quantity: quantity));
    }

    return _quoteEntries(entries);
  }

  @override
  Future<Cart> removeItem(String variantId) async {
    final entries = List<LocalCartEntry>.of(_localStore.readItems())
      ..removeWhere((e) => e.variantId == variantId);
    await _localStore.writeItems(entries);
    return _quoteEntries(entries);
  }

  @override
  Future<Cart> clear() async {
    await _localStore.clear();
    _couponCode = null;
    return const Cart();
  }

  @override
  Future<Cart> applyCoupon(String code) async {
    final normalized = code.trim();
    if (normalized.isEmpty) {
      throw const CartApiException(
        code: 'COUPON_EMPTY',
        message: 'يرجى إدخال رمز الكوبون أولاً',
      );
    }
    _couponCode = normalized;
    final model = await _remoteDataSource.applyCoupon(normalized);
    return model.toEntity();
  }

  @override
  Future<Cart> removeCoupon() async {
    _couponCode = null;
    final model = await _remoteDataSource.removeCoupon();
    return model.toEntity();
  }

  String? get activeCouponCode => _couponCode;
}

/// مستودع سلة المستخدم المسجّل: يتواصل مع نقاط نهاية /cart في السيرفر مباشرةً
class RemoteCartRepository implements CartRepository {
  final CartRemoteDataSource _remoteDataSource;
  Cart _lastCart = const Cart();

  RemoteCartRepository({required this._remoteDataSource});

  String _resolveItemId(String variantOrItemId) {
    for (final line in _lastCart.items) {
      final itemId = (line.product['itemId'] ?? '').toString();
      if (line.variantId == variantOrItemId || itemId == variantOrItemId) {
        return itemId.isNotEmpty ? itemId : line.variantId;
      }
    }
    return variantOrItemId;
  }

  Future<Cart> _saveAndReturn(Future<Cart> Function() call) async {
    _lastCart = await call();
    return _lastCart;
  }

  @override
  Future<Cart> getCart() {
    return _saveAndReturn(
      () async => (await _remoteDataSource.getCart()).toEntity(),
    );
  }

  @override
  Future<Cart> addItem(String variantId, int quantity) {
    return _saveAndReturn(() async {
      final model = await _remoteDataSource.addItem(
        variantId: variantId,
        quantity: quantity,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Cart> updateQuantity(String variantId, int quantity) {
    if (quantity <= 0) return removeItem(variantId);
    final targetId = _resolveItemId(variantId);
    return _saveAndReturn(() async {
      final model = await _remoteDataSource.updateItemQuantity(
        itemId: targetId,
        quantity: quantity,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Cart> removeItem(String variantId) {
    final targetId = _resolveItemId(variantId);
    return _saveAndReturn(() async {
      final model = await _remoteDataSource.removeItem(targetId);
      return model.toEntity();
    });
  }

  @override
  Future<Cart> clear() {
    return _saveAndReturn(() async {
      final model = await _remoteDataSource.clearCart();
      return model.toEntity();
    });
  }

  @override
  Future<Cart> applyCoupon(String code) {
    return _saveAndReturn(
      () async => (await _remoteDataSource.applyCoupon(code)).toEntity(),
    );
  }

  @override
  Future<Cart> removeCoupon() {
    return _saveAndReturn(
      () async => (await _remoteDataSource.removeCoupon()).toEntity(),
    );
  }
}
