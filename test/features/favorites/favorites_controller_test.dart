import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';
import 'package:it_tools_app/features/catalog/domain/entities/product_search_entities.dart';
import 'package:it_tools_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:it_tools_app/features/favorites/data/local/local_favorites_store.dart';
import 'package:it_tools_app/features/favorites/data/repositories/fake_favorites_repository.dart';
import 'package:it_tools_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:it_tools_app/features/favorites/presentation/providers/favorites_controller.dart';

class _ControlledFavoritesRepository implements FavoritesRepository {
  final Set<String> persistedIds = <String>{};
  final Map<String, Completer<bool>> pendingToggles = {};

  @override
  Future<Set<String>> getFavoriteIds() async => Set<String>.from(persistedIds);

  @override
  Future<List<ProductSummaryEntity>> getFavoriteProducts() async => const [];

  @override
  Future<bool> toggleFavorite(String productId) {
    final completer = Completer<bool>();
    pendingToggles[productId] = completer;
    return completer.future;
  }
}

class _FailingWritePrefs implements SharedPreferences {
  final Map<String, Object> _data = {};

  @override
  String? getString(String key) => _data[key] as String?;

  @override
  Future<bool> setString(String key, String value) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MultiPageCatalogRepository implements CatalogRepository {
  final Map<int, PagedList<ProductSummaryEntity>> pages;

  _MultiPageCatalogRepository(this.pages);

  @override
  Future<Result<PagedList<ProductSummaryEntity>>> getProducts(
    ProductQuery query,
  ) async {
    final pageData =
        pages[query.page] ??
        const PagedList<ProductSummaryEntity>(
          items: [],
          page: 1,
          limit: 50,
          total: 0,
          totalPages: 1,
          hasNext: false,
        );
    return Success(pageData);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProductSummaryEntity _summary(String id, String name) {
  return ProductSummaryEntity(
    id: id,
    slug: id,
    name: name,
    brandName: 'Brand',
    priceUsd: 20,
    finalPriceUsd: 20,
    discountPercent: 0,
    imageUrl: 'assets/images/products/keyboard_mech.png',
    ratingAvg: 4.5,
    ratingCount: 10,
    inStock: true,
    variantsCount: 1,
    isFavorite: false,
  );
}

void main() {
  test('concurrent toggles isolate rollback to the failed product without wiping successful toggles', () async {
    final repo = _ControlledFavoritesRepository();
    final controller = FavoritesController(repo);
    await controller.load();

    final futureP1 = controller.toggle('p1');
    final futureP2 = controller.toggle('p2');

    expect(controller.isFavorite('p1'), isTrue);
    expect(controller.isFavorite('p2'), isTrue);

    repo.persistedIds.add('p2');
    repo.pendingToggles['p2']!.complete(true);
    await futureP2;
    expect(controller.isFavorite('p2'), isTrue);

    repo.pendingToggles['p1']!.completeError(Exception('NETWORK_ERROR'));
    await futureP1;

    expect(controller.isFavorite('p1'), isFalse);
    expect(controller.isFavorite('p2'), isTrue);
  });

  test('rolls back optimistic toggle when LocalFavoritesStore setString returns false', () async {
    final failingPrefs = _FailingWritePrefs();
    final catalogRepo = _MultiPageCatalogRepository({});
    final repo = FakeFavoritesRepository(
      store: LocalFavoritesStore(failingPrefs),
      catalogRepository: catalogRepo,
    );
    final controller = FavoritesController(repo);
    await controller.load();

    await controller.toggle('p-fail');

    expect(controller.isFavorite('p-fail'), isFalse);
    expect(controller.errorMessage, isNotNull);
  });

  test('getFavoriteProducts fetches saved products located beyond the first catalog page', () async {
    SharedPreferences.setMockInitialValues({
      'guest_favorite_product_ids_v1': '["p-page2"]',
    });
    final prefs = await SharedPreferences.getInstance();
    final catalogRepo = _MultiPageCatalogRepository({
      1: PagedList<ProductSummaryEntity>(
        items: [_summary('p-page1', 'منتج الصفحة الأولى')],
        page: 1,
        limit: 1,
        total: 2,
        totalPages: 2,
        hasNext: true,
      ),
      2: PagedList<ProductSummaryEntity>(
        items: [_summary('p-page2', 'منتج الصفحة الثانية')],
        page: 2,
        limit: 1,
        total: 2,
        totalPages: 2,
        hasNext: false,
      ),
    });

    final repo = FakeFavoritesRepository(
      store: LocalFavoritesStore(prefs),
      catalogRepository: catalogRepo,
    );

    final favorites = await repo.getFavoriteProducts();
    expect(favorites.length, 1);
    expect(favorites.first.id, 'p-page2');
  });
}
