import 'package:dio/dio.dart';

import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/network/error_mapper.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/catalog/data/models/catalog_models.dart';

abstract interface class FavoritesRemoteDataSource {
  Future<Result<List<ProductSummaryModel>>> getAllFavorites({int limit = 50});
  Future<Result<void>> addFavorite(String productId);
  Future<Result<void>> removeFavorite(String productId);
}

class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  final Dio _dio;

  const FavoritesRemoteDataSourceImpl(this._dio);

  @override
  Future<Result<List<ProductSummaryModel>>> getAllFavorites({int limit = 50}) {
    return guardRequest(() async {
      final allItems = <ProductSummaryModel>[];
      int page = 1;

      while (true) {
        final response = await _dio.get<Map<String, dynamic>>(
          '/favorites',
          queryParameters: {'page': page, 'limit': limit},
        );
        final rootData = response.data;
        final rawList = rootData?['data'];

        if (rawList is! List<dynamic>) {
          throw const ServerFailure();
        }

        final pageItems = rawList
            .whereType<Map<String, dynamic>>()
            .map((json) {
              // السيرفر قد يُرجع المنتج مباشرة أو مغلفاً داخل مفتاح product
              final productJson = json['product'] is Map<String, dynamic>
                  ? json['product'] as Map<String, dynamic>
                  : json;
              return ProductSummaryModel.fromJson({
                ...productJson,
                'isFavorite': true,
              });
            })
            .where((item) => item.id.isNotEmpty)
            .toList();

        allItems.addAll(pageItems);

        final meta = rootData?['meta'] as Map<String, dynamic>?;
        final totalPages = (meta?['totalPages'] as num?)?.toInt();
        final hasNext = meta?['hasNext'] as bool?;

        if (hasNext == false) break;
        if (totalPages != null && page >= totalPages) break;
        if (hasNext == null && totalPages == null && rawList.length < limit) {
          break;
        }
        page++;
      }

      return allItems;
    });
  }

  @override
  Future<Result<void>> addFavorite(String productId) {
    return guardRequest(() async {
      await _dio.post<Map<String, dynamic>>('/favorites/$productId');
    });
  }

  @override
  Future<Result<void>> removeFavorite(String productId) {
    return guardRequest(() async {
      await _dio.delete<Map<String, dynamic>>('/favorites/$productId');
    });
  }
}
