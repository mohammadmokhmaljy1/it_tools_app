import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';
import 'package:it_tools_app/features/catalog/domain/entities/product_search_entities.dart';
import 'package:it_tools_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:it_tools_app/features/favorites/data/local/local_favorites_store.dart';
import 'package:it_tools_app/features/favorites/domain/repositories/favorites_repository.dart';

class FakeFavoritesRepository implements FavoritesRepository {
  final LocalFavoritesStore _store;
  final CatalogRepository _catalogRepository;

  FakeFavoritesRepository({
    required this._store,
    required this._catalogRepository,
  });

  @override
  Future<Set<String>> getFavoriteIds() async {
    return _store.readIds();
  }

  @override
  Future<List<ProductSummaryEntity>> getFavoriteProducts() async {
    final ids = _store.readIds();
    if (ids.isEmpty) return const [];

    final matched = <ProductSummaryEntity>[];
    final seenIds = <String>{};
    int page = 1;

    while (seenIds.length < ids.length) {
      final result = await _catalogRepository.getProducts(
        ProductQuery(page: page, limit: 50),
      );

      if (result case Success(:final data)) {
        if (data.items.isEmpty) break;
        for (final item in data.items) {
          if (ids.contains(item.id) && seenIds.add(item.id)) {
            matched.add(item);
          }
        }
        if (!data.hasNext) break;
        page++;
      } else {
        break;
      }
    }

    return matched;
  }

  @override
  Future<bool> toggleFavorite(String productId) async {
    final ids = Set<String>.from(_store.readIds());
    final bool nowFavorite;
    if (ids.contains(productId)) {
      ids.remove(productId);
      nowFavorite = false;
    } else {
      ids.add(productId);
      nowFavorite = true;
    }
    await _store.writeIds(ids);
    return nowFavorite;
  }
}
