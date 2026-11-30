import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';
import 'package:it_tools_app/features/catalog/domain/entities/product_search_entities.dart';
import 'package:it_tools_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:it_tools_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:it_tools_app/features/catalog/presentation/providers/product_search_providers.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements CatalogRepository {}

void main() {
  test('an older response cannot overwrite a newer query', () async {
    registerFallbackValue(const ProductQuery());
    final older = Completer<Result<PagedList<ProductSummaryEntity>>>();
    final repository = _Repository();
    when(() => repository.getProducts(any())).thenAnswer((call) {
      final query = call.positionalArguments.single as ProductQuery;
      return query.q == 'old'
          ? older.future
          : Future.value(
              const Success(
                PagedList(
                  items: [],
                  page: 1,
                  limit: 20,
                  total: 0,
                  totalPages: 1,
                  hasNext: false,
                ),
              ),
            );
    });
    final container = ProviderContainer(
      overrides: [catalogRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(productsProvider.notifier);

    final pending = notifier.loadInitial(const ProductQuery(q: 'old'));
    await notifier.loadInitial(const ProductQuery(q: 'new'));
    older.complete(const Error(ServerFailure()));
    await pending;

    expect(container.read(productsProvider).query.q, 'new');
    expect(container.read(productsProvider).errorMessage, isNull);
    expect(container.read(categoryProductsProvider(Object())).query.q, isNull);
  });
}
