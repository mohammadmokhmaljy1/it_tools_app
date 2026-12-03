import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/network/dio_client.dart';
import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';
import 'package:it_tools_app/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:it_tools_app/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:it_tools_app/features/favorites/domain/repositories/favorites_repository.dart';

final favoritesSharedPrefsProvider = Provider<SharedPreferences?>((ref) {
  return null;
});

final favoritesRemoteDataSourceProvider = Provider<FavoritesRemoteDataSource>((
  ref,
) {
  final dio = ref.watch(dioProvider);
  return FavoritesRemoteDataSourceImpl(dio);
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  final remoteDataSource = ref.watch(favoritesRemoteDataSourceProvider);
  final repository = FavoritesRepositoryImpl(
    remoteDataSource: remoteDataSource,
  );
  final auth = ref.watch(authStatusProvider);
  auth.addListener(repository.resetSession);
  ref.onDispose(() => auth.removeListener(repository.resetSession));
  return repository;
});

final favoritesControllerProvider = ChangeNotifierProvider<FavoritesController>(
  (ref) {
    final repo = ref.watch(favoritesRepositoryProvider);
    final auth = ref.watch(authStatusProvider);
    return FavoritesController(repo, auth: auth);
  },
);

class FavoritesController extends ChangeNotifier {
  final FavoritesRepository _repository;
  final AuthStatusNotifier? _auth;

  FavoritesController(this._repository, {this._auth}) {
    if (_auth != null) {
      _lastAuthenticated = _auth.isAuthenticated;
      _auth.addListener(_onAuthChanged);
      _initWithAuth();
    } else {
      load();
    }
  }

  bool _lastAuthenticated = false;
  int _sessionVersion = 0;
  final Set<String> _ids = <String>{};
  List<ProductSummaryEntity> _products = const [];
  bool _isLoading = false;
  String? _errorMessage;

  Set<String> get ids => Set<String>.unmodifiable(_ids);
  List<ProductSummaryEntity> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavorite(String productId) => _ids.contains(productId);

  Future<void> _initWithAuth() async {
    final auth = _auth;
    if (auth == null) return;
    await auth.initialized;
    _lastAuthenticated = auth.isAuthenticated;
    if (auth.isAuthenticated) {
      await load();
    } else {
      clearLocalState();
    }
  }

  void _onAuthChanged() {
    final auth = _auth;
    if (auth == null) return;
    final isNowAuthenticated = auth.isAuthenticated;
    if (isNowAuthenticated == _lastAuthenticated) return;
    _lastAuthenticated = isNowAuthenticated;

    // إبطال أي طلبات سابقة جارية للجلسة القديمة فوراً
    _sessionVersion++;

    if (isNowAuthenticated) {
      clearLocalState();
      load();
    } else {
      clearLocalState();
    }
  }

  void clearLocalState() {
    _sessionVersion++;
    _ids.clear();
    _products = const [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> load() async {
    if (_auth != null && !_auth.isAuthenticated) {
      clearLocalState();
      return;
    }

    final requestVersion = _sessionVersion;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetchedProducts = await _repository.getFavoriteProducts();
      if (requestVersion != _sessionVersion) return;

      _products = fetchedProducts;
      _ids
        ..clear()
        ..addAll(fetchedProducts.map((product) => product.id));
    } catch (e) {
      if (requestVersion != _sessionVersion) return;
      _errorMessage = _cleanError(e);
    } finally {
      if (requestVersion == _sessionVersion) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// تبديل تفاؤلي (Optimistic UI) مع ربط الطلب بنسخة الجلسة وحصر التراجع بالمنتج المعني
  Future<void> toggle(String productId) async {
    if (productId.isEmpty) return;

    if (_auth != null && !_auth.isAuthenticated) {
      _errorMessage = 'سجّل دخولك أولاً لإضافة المنتجات إلى المفضلة';
      notifyListeners();
      return;
    }

    final requestVersion = _sessionVersion;
    final wasFavorite = _ids.contains(productId);
    final previousProducts = List<ProductSummaryEntity>.of(_products);
    _errorMessage = null;

    // 1. تحديث فوري للواجهة (تفاؤلي) لهذا المنتج فقط
    if (wasFavorite) {
      _ids.remove(productId);
      _products = _products.where((p) => p.id != productId).toList();
    } else {
      _ids.add(productId);
    }
    notifyListeners();

    try {
      final confirmedState = await _repository.toggleFavorite(productId);
      if (requestVersion != _sessionVersion) return;

      if (confirmedState) {
        _ids.add(productId);
        final updatedProducts = await _repository.getFavoriteProducts();
        if (requestVersion != _sessionVersion) return;
        _products = updatedProducts;
      } else {
        _ids.remove(productId);
        _products = _products.where((p) => p.id != productId).toList();
      }
      notifyListeners();
    } catch (e) {
      if (requestVersion != _sessionVersion) return;

      // 2. التحديث المتفائل يرجع للحالة القديمة مع حفظ رسالة الخطأ لإظهار Toast
      if (wasFavorite) {
        _ids.add(productId);
        _products = previousProducts;
      } else {
        _ids.remove(productId);
        _products = _products.where((p) => p.id != productId).toList();
      }
      _errorMessage = _cleanError(e);
      notifyListeners();
    }
  }

  String _cleanError(Object error) {
    final raw = error.toString();
    return raw.startsWith('Exception: ') ? raw.substring(11) : raw;
  }

  @override
  void dispose() {
    _sessionVersion++;
    _auth?.removeListener(_onAuthChanged);
    super.dispose();
  }
}
