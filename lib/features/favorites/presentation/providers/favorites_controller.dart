import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';
import 'package:it_tools_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:it_tools_app/features/favorites/data/local/local_favorites_store.dart';
import 'package:it_tools_app/features/favorites/data/repositories/fake_favorites_repository.dart';
import 'package:it_tools_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:flutter_riverpod/legacy.dart';

final favoritesSharedPrefsProvider = Provider<SharedPreferences?>((ref) {
  return null;
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  final prefs = ref.watch(favoritesSharedPrefsProvider);
  final catalogRepo = ref.watch(catalogRepositoryProvider);
  return FakeFavoritesRepository(
    store: LocalFavoritesStore(prefs),
    catalogRepository: catalogRepo,
  );
});

final favoritesControllerProvider = ChangeNotifierProvider<FavoritesController>(
  (ref) {
    final repo = ref.watch(favoritesRepositoryProvider);
    return FavoritesController(repo)..load();
  },
);

class FavoritesController extends ChangeNotifier {
  final FavoritesRepository _repository;

  FavoritesController(this._repository);

  final Set<String> _ids = <String>{};
  List<ProductSummaryEntity> _products = const [];
  bool _isLoading = false;
  String? _errorMessage;

  Set<String> get ids => Set<String>.unmodifiable(_ids);
  List<ProductSummaryEntity> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavorite(String productId) => _ids.contains(productId);

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetchedIds = await _repository.getFavoriteIds();
      _ids
        ..clear()
        ..addAll(fetchedIds);
      _products = await _repository.getFavoriteProducts();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تبديل تفاؤلي (Optimistic UI) مع حصر التراجع عند الفشل بالمنتج المعني فقط
  Future<void> toggle(String productId) async {
    if (productId.isEmpty) return;

    final wasFavorite = _ids.contains(productId);
    _errorMessage = null;

    // 1. تحديث فوري للواجهة لهذا المنتج فقط
    if (wasFavorite) {
      _ids.remove(productId);
    } else {
      _ids.add(productId);
    }
    notifyListeners();

    try {
      final confirmedState = await _repository.toggleFavorite(productId);
      if (confirmedState) {
        _ids.add(productId);
      } else {
        _ids.remove(productId);
      }
      _products = await _repository.getFavoriteProducts();
      notifyListeners();
    } catch (e) {
      // 2. حصر التراجع عند الفشل بالمنتج المعني فقط دون محو تعديلات المنتجات الأخرى!
      if (wasFavorite) {
        _ids.add(productId);
      } else {
        _ids.remove(productId);
      }
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
