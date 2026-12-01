import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/features/cart/data/local/catalog_variant_seeds.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/data/repositories/fake_cart_repository.dart';
import 'package:it_tools_app/features/cart/domain/entities/cart_entities.dart';
import 'package:it_tools_app/features/cart/domain/repositories/cart_repository.dart';

/// مزود SharedPreferences — يُمرّر في main.dart أو في اختبارات الوحدة
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) {
  return null;
});

/// مزود التخزين المحلي لسلة الزائر
final localCartStoreProvider = Provider<LocalCartStore>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalCartStore(prefs);
});

/// مزود مستودع السلة (قابل للتبديل بـ ApiCartRepository في المرحلة 4)
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final localStore = ref.watch(localCartStoreProvider);
  return FakeCartRepository(localStore: localStore);
});

/// المتحكم المركزي للسلة (keepAlive طوال جلسة التطبيق)
class CartController extends ChangeNotifier {
  final CartRepository _repository;
  Cart _cart = const Cart();
  bool _isLoading = false;
  String? _errorMessage;

  CartController(this._repository) {
    loadCart();
  }

  Cart get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalItemsCount => _cart.totalItemsCount;

  Future<void> loadCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cart = await _repository.getCart();
    } catch (_) {
      _errorMessage = 'تعذّر تحميل السلة';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void registerVariantSeed(CatalogVariantSeed seed) {
    final repo = _repository;
    if (repo is FakeCartRepository) {
      repo.registerVariantSeed(seed);
    }
  }

  Future<void> addItem(String variantId, int quantity) async {
    _errorMessage = null;
    try {
      _cart = await _repository.addItem(variantId, quantity);
    } catch (_) {
      _errorMessage = 'تعذّر إضافة المنتج للسلة';
    }
    notifyListeners();
  }

  Future<void> updateQuantity(String variantId, int quantity) async {
    _errorMessage = null;
    try {
      _cart = await _repository.updateQuantity(variantId, quantity);
    } catch (_) {
      _errorMessage = 'تعذّر تحديث الكمية';
    }
    notifyListeners();
  }

  Future<void> removeItem(String variantId) async {
    _errorMessage = null;
    try {
      _cart = await _repository.removeItem(variantId);
    } catch (_) {
      _errorMessage = 'تعذّر حذف المنتج من السلة';
    }
    notifyListeners();
  }

  Future<void> clear() async {
    _errorMessage = null;
    try {
      _cart = await _repository.clear();
    } catch (_) {
      _errorMessage = 'تعذّر تفريغ السلة';
    }
    notifyListeners();
  }

  Future<bool> applyCoupon(String code) async {
    _errorMessage = null;
    try {
      _cart = await _repository.applyCoupon(code);
      notifyListeners();
      return true;
    } on FormatException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'COUPON_ERROR';
      notifyListeners();
      return false;
    }
  }

  Future<void> removeCoupon() async {
    _errorMessage = null;
    try {
      _cart = await _repository.removeCoupon();
    } catch (_) {
      _errorMessage = 'تعذّر إزالة الكوبون';
    }
    notifyListeners();
  }
}

/// مزود CartController (keepAlive تلقائياً لأنه Provider غير autoDispose)
final cartControllerProvider = Provider<CartController>((ref) {
  final repository = ref.watch(cartRepositoryProvider);
  final controller = CartController(repository);
  ref.onDispose(controller.dispose);
  return controller;
});

/// المزود الحقيقي لعداد السلة (مجموع الكميات) للشريط السفلي
final cartCountProvider = Provider<int>((ref) {
  final controller = ref.watch(cartControllerProvider);
  void listener() => ref.invalidateSelf();
  controller.addListener(listener);
  ref.onDispose(() => controller.removeListener(listener));
  return controller.totalItemsCount;
});
