import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/widgets/app_bottom_nav_bar.dart';
import 'package:it_tools_app/core/widgets/no_internet_view.dart';
import 'package:it_tools_app/features/auth/presentation/pages/login_page.dart';
import 'package:it_tools_app/features/auth/presentation/pages/register_page.dart';
import 'package:it_tools_app/features/cart/presentation/pages/cart_page.dart';
import 'package:it_tools_app/features/catalog/presentation/pages/product_details_page.dart';
import 'package:it_tools_app/features/categories/presentation/pages/categories_page.dart';
import 'package:it_tools_app/features/categories/presentation/pages/product_list_page.dart';
import 'package:it_tools_app/features/checkout/presentation/pages/checkout_page.dart';
import 'package:it_tools_app/features/checkout/presentation/pages/guest_checkout_gate_page.dart';
import 'package:it_tools_app/features/checkout/presentation/pages/order_success_page.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:it_tools_app/features/home/presentation/pages/home_screen.dart';
import 'package:it_tools_app/features/offers/presentation/pages/offer_details_page.dart';
import 'package:it_tools_app/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:it_tools_app/features/onboarding/presentation/pages/splash_screen.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';
import 'package:it_tools_app/features/search/presentation/pages/search_page.dart';

import '../../features/orders/presentation/models/order_preview.dart';
import '../../features/orders/presentation/pages/order_details_page.dart';
import '../../features/orders/presentation/pages/my_orders_page.dart';
import '../../features/reviews/presentation/pages/rate_products_page.dart';
import '../auth/auth_status_provider.dart';

class AppRouter {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String categories = '/categories';
  static const String productList = '/product-list';
  static const String cart = '/cart';
  static const String favorites = '/favorites';
  static const String profile = '/profile';
  static const String search = '/search';
  static const String orders = '/orders';
  static const String ratings = '/ratings';
  static const String checkout = '/checkout';
  static const String guestCheckoutGate = '/guest-checkout-gate';
  static const String orderSuccess = '/order-success';
  static const String noInternet = '/no-internet';
  static const String productDetails = '/product-details';
  static const String offerDetails = '/offer-details';

  static bool _isOrderPath(String path) =>
      path == orders || path.startsWith('$orders/');

  static bool _canResume(String path) =>
      path == cart ||
      path == checkout ||
      _isOrderPath(path) ||
      path.startsWith('$ratings/');

  static String? _resolveResumeLocation(String? from) {
    final destination = from == null ? null : Uri.tryParse(from);
    if (destination != null &&
        !destination.hasScheme &&
        !destination.hasAuthority &&
        _canResume(destination.path)) {
      return destination.toString();
    }
    return null;
  }

  static OrderPreview _toOrderPreview(Order order) {
    return switch (order.status) {
      OrderStatus.completed => OrderPreview.completed,
      OrderStatus.cancelled ||
      OrderStatus.refused ||
      OrderStatus.returned => OrderPreview.cancelled,
      OrderStatus.outForDelivery ||
      OrderStatus.readyForPickup => OrderPreview.shipping,
      OrderStatus.newOrder || OrderStatus.confirmed => OrderPreview.newOrder,
    };
  }

  static GoRouter create(AuthStatusNotifier auth) => GoRouter(
    refreshListenable: auth,
    redirect: (_, state) async {
      final path = state.uri.path;
      final protected =
          (_canResume(path) && path != checkout && path != cart) ||
          path == orderSuccess;
      if (!protected && path != login && path != guestCheckoutGate) {
        return null;
      }

      await auth.initialized;
      if (protected && auth.isGuest) {
        return Uri(
          path: login,
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }
      if (path == guestCheckoutGate && auth.isAuthenticated) {
        return _resolveResumeLocation(state.uri.queryParameters['from']) ??
            checkout;
      }
      if (path == login && auth.isAuthenticated) {
        return _resolveResumeLocation(state.uri.queryParameters['from']) ??
            home;
      }
      return null;
    },

    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) {
          final route = ModalRoute.of(context);
          final resumeLocation = _resolveResumeLocation(
            state.uri.queryParameters['from'],
          );
          if (resumeLocation == null) {
            return const LoginPage();
          }
          return ListenableBuilder(
            listenable: auth,
            child: const LoginPage(),
            builder: (context, child) {
              if (auth.isAuthenticated) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted && route?.isCurrent == true) {
                    context.pushReplacement(resumeLocation);
                  }
                });
              }
              return child!;
            },
          );
        },
      ),
      GoRoute(
        path: register,
        builder: (context, state) {
          final route = ModalRoute.of(context);
          final resumeLocation = _resolveResumeLocation(
            state.uri.queryParameters['from'],
          );
          if (resumeLocation == null) {
            return const RegisterPage();
          }
          return ListenableBuilder(
            listenable: auth,
            child: const RegisterPage(),
            builder: (context, child) {
              if (auth.isAuthenticated) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted && route?.isCurrent == true) {
                    context.pushReplacement(resumeLocation);
                  }
                });
              }
              return child!;
            },
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: AppBottomNavBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: home,
                name: 'home',
                builder: (context, state) =>
                    const HomeScreen(showBottomNav: false),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: categories,
                name: 'categories',
                builder: (context, state) =>
                    const CategoriesPage(showBottomNav: false),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: cart,
                name: 'cart',
                builder: (context, state) =>
                    const CartPage(showBottomNav: false),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: favorites,
                name: 'favorites',
                builder: (context, state) =>
                    const FavoritesPage(showBottomNav: false),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: profile,
                name: 'profile',
                builder: (context, state) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => context.push(orders),
                      child: const Text('طلباتي'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: productList,
        name: 'product-list',
        builder: (context, state) {
          final categoryName = state.extra as String? ?? 'ماوس';
          return ProductListPage(categoryName: categoryName);
        },
      ),
      GoRoute(
        path: search,
        name: 'search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: orders,
        builder: (context, state) => ListenableBuilder(
          listenable: auth,
          builder: (context, _) =>
              auth.isAuthenticated ? const MyOrdersPage() : const LoginPage(),
        ),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final orderId = state.pathParameters['id'] ?? '';
              return ListenableBuilder(
                listenable: auth,
                builder: (context, _) {
                  if (!auth.isAuthenticated) return const LoginPage();
                  return Consumer(
                    builder: (context, ref, _) {
                      final ordersRepo = ref.watch(ordersRepositoryProvider);
                      return FutureBuilder<Order>(
                        future: ordersRepo.getOrderById(orderId),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Scaffold(
                              body: Center(child: CircularProgressIndicator()),
                            );
                          }
                          final domainOrder = snapshot.data;
                          if (domainOrder != null) {
                            return OrderDetailsPage(
                              order: _toOrderPreview(domainOrder),
                              domainOrder: domainOrder,
                              onRate: () =>
                                  context.push('$ratings/${domainOrder.id}'),
                            );
                          }
                          final fallback = OrderPreview.fromId(orderId);
                          if (fallback == null) {
                            return const Scaffold(
                              body: Center(child: Text('الطلب غير موجود')),
                            );
                          }
                          return OrderDetailsPage(
                            order: fallback,
                            onRate: () =>
                                context.push('$ratings/${fallback.id}'),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '$ratings/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return ListenableBuilder(
            listenable: auth,
            builder: (context, _) {
              if (!auth.isAuthenticated) return const LoginPage();
              return Consumer(
                builder: (context, ref, _) {
                  final ordersRepo = ref.watch(ordersRepositoryProvider);
                  return FutureBuilder(
                    future: ordersRepo.getOrderById(orderId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Scaffold(
                          body: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final domainOrder = snapshot.data;
                      final fallback = OrderPreview.fromId(orderId);
                      final canRateOrder =
                          domainOrder?.canRate ??
                          (fallback == OrderPreview.completed);
                      if (!canRateOrder) {
                        return const Scaffold(
                          body: Center(
                            child: Text('التقييم متاح بعد استلام الطلب'),
                          ),
                        );
                      }
                      final items = domainOrder?.items ?? const [];
                      return RateProductsPage(
                        key: ValueKey(orderId),
                        orderId: domainOrder?.id ?? orderId,
                        products: items.isNotEmpty
                            ? [
                                for (final item in items)
                                  ProductRatingItem(
                                    variantId: item.variantId,
                                    name: item.productName,
                                    assetPath: item.imageUrl,
                                    rating: item.userRating ?? 0,
                                  ),
                              ]
                            : [
                                for (final product in orderPreviewProducts)
                                  ProductRatingItem(
                                    name: product.name,
                                    assetPath: product.assetPath,
                                  ),
                              ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
      GoRoute(
        path: checkout,
        name: 'checkout',
        builder: (context, state) => ListenableBuilder(
          listenable: auth,
          builder: (context, _) => auth.isAuthenticated
              ? const CheckoutPage()
              : const GuestCheckoutGatePage(destinationPath: checkout),
        ),
      ),
      GoRoute(
        path: guestCheckoutGate,
        name: 'guest-checkout-gate',
        builder: (context, state) {
          final from =
              _resolveResumeLocation(state.uri.queryParameters['from']) ??
              checkout;
          return GuestCheckoutGatePage(destinationPath: from);
        },
      ),
      GoRoute(
        path: orderSuccess,
        name: 'order-success',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          return OrderSuccessPage(
            orderNumber: (data?['orderNumber'] as String?) ?? 'IT-2026-1048',
            isPickup: (data?['isPickup'] as bool?) ?? false,
            deliveryLabel:
                (data?['deliveryLabel'] as String?) ?? 'توصيل إلى حلب',
            totalAmount: (data?['totalAmount'] as double?) ?? 86.47,
          );
        },
      ),
      GoRoute(
        path: noInternet,
        name: 'no-internet',
        builder: (context, state) => NoInternetView(
          onRetry: () {
            if (context.canPop()) context.pop();
          },
        ),
      ),
      GoRoute(
        path: productDetails,
        name: 'product-details',
        builder: (context, state) {
          final product = state.extra as Map<String, dynamic>?;
          return ProductDetailsPage(product: product);
        },
      ),
      GoRoute(
        path: offerDetails,
        name: 'offer-details',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>? ?? const {};
          return OfferDetailsPage(
            offerId: (data['id'] as String?) ?? '',
            fallbackTitle: data['title'] as String?,
          );
        },
      ),
    ],
  );
}

final storeRouterProvider = Provider((ref) {
  final router = AppRouter.create(ref.watch(authStatusProvider));
  ref.onDispose(router.dispose);
  return router;
});
