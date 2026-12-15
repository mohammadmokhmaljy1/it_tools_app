import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/core/widgets/custom_bottom_nav_bar.dart';
import 'package:it_tools_app/features/categories/presentation/widgets/product_list/product_grid_card.dart';
import 'package:it_tools_app/features/favorites/presentation/providers/favorites_controller.dart';
import 'package:it_tools_app/features/favorites/presentation/widgets/favorites/empty_favorites_view.dart';

class FavoritesPage extends ConsumerWidget {
  final bool showBottomNav;
  const FavoritesPage({super.key, this.showBottomNav = true});

  String _formatUsd(num value) {
    return value % 1 == 0
        ? '${value.toInt()}\$'
        : '${value.toStringAsFixed(1)}\$';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(favoritesControllerProvider);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final products = controller.products;
        final isEmpty = !controller.isLoading && products.isEmpty;
        final errorMessage = controller.errorMessage;
        if (errorMessage != null && errorMessage.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            controller.clearError();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: AppColors.danger,
              ),
            );
          });
        }

        return Scaffold(
          backgroundColor: isEmpty ? AppColors.surface : AppColors.pageBg,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'المفضلة',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (products.isNotEmpty)
                        Text(
                          '${products.length} منتجات',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textTertiary,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: controller.isLoading && products.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : isEmpty
                      ? const EmptyFavoritesView()
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.64,
                              ),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final productMap = <String, dynamic>{
                              'id': product.id,
                              'slug': product.slug,
                              'name': product.name,
                              'category': product.brandName,
                              'price': _formatUsd(product.finalPriceUsd),
                              'oldPrice': product.hasDiscount
                                  ? _formatUsd(product.priceUsd)
                                  : null,
                              'discount': product.discountPercent > 0
                                  ? '-${product.discountPercent}%'
                                  : product.badgeTitle,
                              'image': product.imageUrl,
                              'rating': product.ratingAvg.toString(),
                              'reviewsCount': product.ratingCount.toString(),
                              'isAvailable': product.inStock,
                              'isOutOfStock': !product.inStock,
                              'isFavorite': true,
                            };

                            return ProductGridCard(
                              product: productMap,
                              onTap: () => context.push(
                                AppRouter.productDetails,
                                extra: productMap,
                              ),
                              onToggleFavorite: () =>
                                  controller.toggle(product.id),
                              onAddToCart: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'تمت إضافة "${product.name}" للسلة',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: showBottomNav
              ? CustomBottomNavBar(
                  currentIndex: 3,
                  onTap: (index) {
                    if (index == 0) context.go(AppRouter.home);
                    if (index == 1) context.go(AppRouter.categories);
                    if (index == 2) context.go(AppRouter.cart);
                    if (index == 3) context.go(AppRouter.favorites);
                    if (index == 4) context.go(AppRouter.profile);
                  },
                )
              : null,
        );
      },
    );
  }
}
