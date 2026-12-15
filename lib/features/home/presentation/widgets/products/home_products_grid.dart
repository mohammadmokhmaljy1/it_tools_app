import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:it_tools_app/features/catalog/domain/entities/catalog_entities.dart';
import 'package:it_tools_app/features/favorites/presentation/providers/favorites_controller.dart';
import 'package:it_tools_app/features/home/presentation/widgets/products/product_card.dart';

class HomeProductsGrid extends ConsumerWidget {
  final List<ProductSummaryEntity> products;

  const HomeProductsGrid({super.key, required this.products});

  void _showAddedToCartSnackBar(BuildContext context, String productTitle) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تمت إضافة "$productTitle" إلى السلة',
          textAlign: TextAlign.right,
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatUsd(num value) {
    return value % 1 == 0
        ? '${value.toInt()}\$'
        : '${value.toStringAsFixed(1)}\$';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (products.isEmpty) return const SizedBox.shrink();

    final favController = ref.watch(favoritesControllerProvider);

    return ListenableBuilder(
      listenable: favController,
      builder: (context, _) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.56,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              final String priceText = _formatUsd(product.finalPriceUsd);
              final String? oldPriceText = product.hasDiscount
                  ? _formatUsd(product.priceUsd)
                  : null;
              final String? discountText = product.discountPercent > 0
                  ? '-${product.discountPercent}%'
                  : product.badgeTitle;

              return ProductCard(
                productId: product.id,
                productSlug: product.slug,
                title: product.name,
                category: product.brandName,
                price: priceText,
                oldPrice: oldPriceText,
                imageUrl: product.imageUrl,
                rating: product.ratingAvg.toString(),
                reviewsCount: product.ratingCount.toString(),
                discount: discountText,
                isFavorite: favController.isFavorite(product.id),
                isOutOfStock: !product.inStock,
                onAddToCart: () =>
                    _showAddedToCartSnackBar(context, product.name),
                onFavoriteToggle: () => favController.toggle(product.id),
              );
            },
          ),
        );
      },
    );
  }
}
