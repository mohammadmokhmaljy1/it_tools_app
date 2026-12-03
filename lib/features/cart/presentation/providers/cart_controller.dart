import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/network/dio_client.dart';
import 'package:it_tools_app/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:it_tools_app/features/cart/data/local/catalog_variant_seeds.dart';
import 'package:it_tools_app/features/cart/data/local/local_cart_store.dart';
import 'package:it_tools_app/features/cart/data/repositories/api_cart_repositories.dart';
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

/// مزود مصدر بيانات السلة البعيد
final cartRemoteDataSourceProvider = Provider<CartRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return CartRemoteDataSourceImpl(dio);
});

/// مزود مستودع السلة: يبدّل تلقائياً بين GuestCartRepository للزائر و RemoteCartRepository للمسجّل
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final auth = ref.watch(authStatusProvider);
  final remoteDataSource = ref.watch(cartRemoteDataSourceProvider);
  final localStore = ref.watch(localCartStoreProvider);

  if (auth.isAuthenticated) {
    return RemoteCartRepository(remoteDataSource: remoteDataSource);
  }
  return GuestCartRepository(
    localStore: localStore,
    remoteDataSource: remoteDataSource,
  );
});

/// المتحكم المركزي للسلة (keepAlive طوال جلسة التطبيق)
class CartController extends ChangeNotifier {
  final CartRepository _repository;
  final AuthStatusNotifier? _auth;
  final LocalCartStore? _localStore;
  final CartRemoteDataSource? _remoteDataSource;

  Cart _cart = const Cart();
  bool _isLoading = false;
  String? _errorMessage;
  bool _lastAuthenticated = false;
  int _sessionVersion = 0;

  CartController(
    this._repository, {
    this._auth,
    this._localStore,
    this._remoteDataSource,
  }) {
    if (_auth != null) {
      _lastAuthenticated = _auth.isAuthenticated;
      _auth.addListener(_onAuthChanged);
      _initWithAuth();
    } else {
      loadCart();
    }
  }

  Cart get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalItemsCount => _cart.totalItemsCount;

  Future<void> _initWithAuth() async {
    final auth = _auth;
    if (auth == null) return;
    await auth.initialized;
    _lastAuthenticated = auth.isAuthenticated;
    if (auth.isAuthenticated) {
      await _mergeGuestCartIfNeeded();
    } else {
      await loadCart();
    }
  }

  void _onAuthChanged() {
    final auth = _auth;
    if (auth == null) return;
    final isNowAuthenticated = auth.isAuthenticated;
    if (isNowAuthenticated == _lastAuthenticated) return;
    _lastAuthenticated = isNowAuthenticated;
    _sessionVersion++;

    if (isNowAuthenticated) {
      // بعد تسجيل الدخول: دمج سلة الزائر إن وجدت ثم تحميل سلة الحساب
      _mergeGuestCartIfNeeded();
    } else {
      // بعد تسجيل الخروج: تفريغ السلة المعروضة فوراً
      _cart = const Cart();
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _mergeGuestCartIfNeeded() async {
    final localStore = _localStore;
    final remote = _remoteDataSource;
    final requestVersion = _sessionVersion;

    if (localStore != null && remote != null) {
      final guestItems = localStore.readItems();
      if (guestItems.isNotEmpty) {
        _isLoading = true;
        _errorMessage = null;
        notifyListeners();
        try {
          final payload = guestItems
              .where((e) => e.variantId.isNotEmpty && e.quantity > 0)
              .map((e) => {'variantId': e.variantId, 'quantity': e.quantity})
              .toList();
          final mergedModel = await remote.mergeGuestCart(payload);
          await localStore.clear();
          if (requestVersion != _sessionVersion) return;
          _cart = mergedModel.toEntity();
          _isLoading = false;
          notifyListeners();
          return;
        } catch (e) {
          if (requestVersion != _sessionVersion) return;
          _handleCartError(e, fallback: 'تعذّر دمج سلة الزائر');
        }
      }
    }

    await loadCart();
  }

  Future<void> loadCart() async {
    final requestVersion = _sessionVersion;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _repository.getCart();
      if (requestVersion != _sessionVersion) return;
      _cart = fetched;
      if (_cart.warnings.isNotEmpty) {
        _errorMessage = _cart.warnings.first;
      }
    } catch (e) {
      if (requestVersion != _sessionVersion) return;
      _handleCartError(e, fallback: 'تعذّر تحميل السلة');
    } finally {
      if (requestVersion == _sessionVersion) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void registerVariantSeed(CatalogVariantSeed seed) {
    // في وضع API يأتي كل التسعير وبيانات المتغيرات من الباك-إند حصراً
  }

  Future<void> addItem(String variantId, int quantity) async {
    final requestVersion = _sessionVersion;
    _errorMessage = null;
    try {
      final updated = await _repository.addItem(variantId, quantity);
      if (requestVersion != _sessionVersion) return;
      _cart = updated;
      if (_cart.warnings.isNotEmpty) {
        _errorMessage = _cart.warnings.first;
      }
    } catch (e) {
      if (requestVersion != _sessionVersion) return;
      await _handleMutationError(
        e,
        variantId: variantId,
        fallback: 'تعذّر إضافة المنتج للسلة',
      );
    }
    if (requestVersion == _sessionVersion) notifyListeners();
  }

  Future<void> updateQuantity(String variantId, int quantity) async {
    final requestVersion = _sessionVersion;
    _errorMessage = null;
    try {
      final updated = await _repository.updateQuantity(variantId, quantity);
      if (requestVersion != _sessionVersion) return;
      _cart = updated;
      if (_cart.warnings.isNotEmpty) {
        _errorMessage = _cart.warnings.first;
      }
    } catch (e) {
      if (requestVersion != _sessionVersion) return;
      await _handleMutationError(
        e,
        variantId: variantId,
        fallback: 'تعذّر تحديث الكمية',
      );
    }
    if (requestVersion == _sessionVersion) notifyListeners();
  }

  Future<void> removeItem(String variantId) async {
    final requestVersion = _sessionVersion;
    _errorMessage = null;
    try {
      final updated = await _repository.removeItem(variantId);
      if (requestVersion != _sessionVersion) return;
      _cart = updated;
    } catch (e) {
      if (requestVersion != _sessionVersion) return;
      _handleCartError(e, fallback: 'تعذّر حذف المنتج من السلة');
    }
    if (requestVersion == _sessionVersion) notifyListeners();
  }

  Future<void> clear() async {
    final requestVersion = _sessionVersion;
    _errorMessage = null;
    try {
      final updated = await _repository.clear();
      if (requestVersion != _sessionVersion) return;
      _cart = updated;
    } catch (e) {
      if (requestVersion != _sessionVersion) return;
      _handleCartError(e, fallback: 'تعذّر تفريغ السلة');
    }
    if (requestVersion == _sessionVersion) notifyListeners();
  }

  Future<bool> applyCoupon(String code) async {
    final requestVersion = _sessionVersion;
    _errorMessage = null;
    try {
      final updated = await _repository.applyCoupon(code);
      if (requestVersion != _sessionVersion) return false;
      _cart = updated;
      notifyListeners();
      return true;
    } on CartApiException catch (e) {
      if (requestVersion != _sessionVersion) return false;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } on FormatException catch (e) {
      if (requestVersion != _sessionVersion) return false;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      if (requestVersion != _sessionVersion) return false;
      _errorMessage = 'COUPON_ERROR';
      notifyListeners();
      return false;
    }
  }

  Future<void> removeCoupon() async {
    final requestVersion = _sessionVersion;
    _errorMessage = null;
    try {
      final updated = await _repository.removeCoupon();
      if (requestVersion != _sessionVersion) return;
      _cart = updated;
    } catch (e) {
      if (requestVersion != _sessionVersion) return;
      _handleCartError(e, fallback: 'تعذّر إزالة الكوبون');
    }
    if (requestVersion == _sessionVersion) notifyListeners();
  }

  Future<void> _handleMutationError(
    Object error, {
    required String variantId,
    required String fallback,
  }) async {
    if (error is CartApiException) {
      if (error.code == 'INSUFFICIENT_STOCK' &&
          error.maxQty != null &&
          error.maxQty! > 0) {
        try {
          _cart = await _repository.updateQuantity(variantId, error.maxQty!);
        } catch (_) {}
        _errorMessage =
            'الكمية المتاحة هي ${error.maxQty} فقط — تم تعديل الكمية تلقائياً';
        return;
      }
      if (error.code == 'OUT_OF_STOCK' ||
          error.code == 'PRODUCT_NOT_AVAILABLE') {
        _errorMessage = 'هذا المنتج غير متوفر حالياً';
        return;
      }
      if (error.code == 'CART_CHANGED') {
        try {
          _cart = await _repository.getCart();
        } catch (_) {}
        _errorMessage = 'تغيّرت بعض الأسعار أو العروض، تم تحديث السلة';
        return;
      }
      _errorMessage = error.message;
      return;
    }
    _errorMessage = fallback;
  }

  void _handleCartError(Object error, {required String fallback}) {
    if (error is CartApiException) {
      if (error.code == 'CART_CHANGED') {
        _errorMessage = 'تغيّرت بعض الأسعار أو العروض، تم تحديث السلة';
        return;
      }
      _errorMessage = error.message;
      return;
    }
    _errorMessage = fallback;
  }

  @override
  void dispose() {
    _auth?.removeListener(_onAuthChanged);
    super.dispose();
  }
}

/// مزود CartController (keepAlive تلقائياً لأنه Provider غير autoDispose)
final cartControllerProvider = Provider((ref) {
  final auth = ref.watch(authStatusProvider);
  final repository = ref.watch(cartRepositoryProvider);
  final localStore = ref.watch(localCartStoreProvider);
  final remoteDataSource = ref.watch(cartRemoteDataSourceProvider);
  final controller = CartController(
    repository,
    auth: auth,
    localStore: localStore,
    remoteDataSource: remoteDataSource,
  );
  ref.onDispose(controller.dispose);
  return controller;
});

/// المزود الحقيقي لعداد السلة (مجموع الكميات) للشريط السفلي
final cartCountProvider = Provider((ref) {
  final controller = ref.watch(cartControllerProvider);
  void listener() => ref.invalidateSelf();
  controller.addListener(listener);
  ref.onDispose(() => controller.removeListener(listener));
  return controller.totalItemsCount;
});
