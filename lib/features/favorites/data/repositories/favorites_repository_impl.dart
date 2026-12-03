import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';
import 'package:it_tools_app/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:it_tools_app/features/favorites/domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesRemoteDataSource _remoteDataSource;
  final Set<String> _cachedIds = <String>{};

  int _sessionVersion = 0;

  void resetSession() {
    _sessionVersion++;
    _cachedIds.clear();
  }

  FavoritesRepositoryImpl({required this._remoteDataSource});

  @override
  Future<List<ProductSummaryEntity>> getFavoriteProducts() async {
    final version = _sessionVersion;
    final result = await _remoteDataSource.getAllFavorites();
    if (version != _sessionVersion) return const [];
    return result.when(
      success: (data) {
        final entities = data.map((model) => model.toEntity()).toList();
        _cachedIds
          ..clear()
          ..addAll(entities.map((e) => e.id));
        return entities;
      },
      error: (failure) => throw Exception(failure.message),
    );
  }

  @override
  Future<Set<String>> getFavoriteIds() async {
    final products = await getFavoriteProducts();
    return products.map((product) => product.id).toSet();
  }

  @override
  Future<bool> toggleFavorite(String productId) async {
    if (productId.isEmpty) return false;

    final version = _sessionVersion;
    final wasFavorite = _cachedIds.contains(productId);
    final result = wasFavorite
        ? await _remoteDataSource.removeFavorite(productId)
        : await _remoteDataSource.addFavorite(productId);

    if (version != _sessionVersion) return false;
    return result.when(
      success: (_) {
        final nowFavorite = !wasFavorite;
        if (nowFavorite) {
          _cachedIds.add(productId);
        } else {
          _cachedIds.remove(productId);
        }
        return nowFavorite;
      },
      error: (failure) => throw Exception(failure.message),
    );
  }
}
