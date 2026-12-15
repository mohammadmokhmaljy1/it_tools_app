import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';

abstract class FavoritesRepository {
  Future<Set<String>> getFavoriteIds();
  Future<List<ProductSummaryEntity>> getFavoriteProducts();
  Future<bool> toggleFavorite(String productId);
}
