import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';
import 'package:it_tools_app/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:it_tools_app/features/profile/presentation/widgets/profile_menu_group.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text('هل أنت متأكد من تسجيل الخروج من حسابك؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: Colors.white,
              ),
              child: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('حسناً'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).currentUser;
    final ordersRepo = ref.watch(ordersRepositoryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFF),
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'حسابي',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                if (user == null) ...[
                  ProfileGuestCard(
                    onLogin: () => context.push(AppRouter.login),
                    onRegister: () => context.push(AppRouter.register),
                  ),
                  const SizedBox(height: 14),
                  ProfileMenuGroup(
                    items: [
                      ProfileMenuItemData(
                        title: 'حول التطبيق',
                        icon: Icons.info_outline_rounded,
                        onTap: () => _showInfoDialog(
                          context,
                          'حول التطبيق',
                          'متجر IT Tools لملحقات الحاسوب والطلاب.',
                        ),
                      ),
                      ProfileMenuItemData(
                        title: 'الشروط والأحكام',
                        icon: Icons.description_outlined,
                        onTap: () => _showInfoDialog(
                          context,
                          'الشروط والأحكام',
                          'تُطبّق سياسات الطلب والاستبدال المعتمدة في المتجر.',
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  ProfileUserHeader(
                    user: user,
                    onEditTap: () => context.push(AppRouter.editProfile),
                  ),
                  const SizedBox(height: 14),
                  FutureBuilder<List<Order>>(
                    future: ordersRepo.getOrders(),
                    builder: (context, snapshot) {
                      final orders = snapshot.data ?? const <Order>[];
                      final openCount = orders
                          .where((o) => o.status.isOpen)
                          .length;
                      final completedCount = orders
                          .where((o) => o.status == OrderStatus.completed)
                          .length;

                      return ProfileStatsRow(
                        favoritesCount: 0,
                        openOrdersCount: openCount,
                        completedOrdersCount: completedCount,
                        onFavoritesTap: () => context.go(AppRouter.favorites),
                        onOrdersTap: () => context.push(AppRouter.orders),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  ProfileMenuGroup(
                    items: [
                      ProfileMenuItemData(
                        title: 'طلباتي',
                        icon: Icons.receipt_long_outlined,
                        onTap: () => context.push(AppRouter.orders),
                      ),
                      ProfileMenuItemData(
                        title: 'عناويني',
                        icon: Icons.location_on_outlined,
                        onTap: () => context.push(AppRouter.addresses),
                      ),
                      ProfileMenuItemData(
                        title: 'الإشعارات',
                        icon: Icons.notifications_none_rounded,
                        onTap: () => context.push(AppRouter.notifications),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ProfileMenuGroup(
                    items: [
                      ProfileMenuItemData(
                        title: 'الإعدادات',
                        icon: Icons.settings_outlined,
                        onTap: () => _showInfoDialog(
                          context,
                          'الإعدادات',
                          'سيتم تفعيل إعدادات التطبيق في التحديث القادم.',
                        ),
                      ),
                      ProfileMenuItemData(
                        title: 'حول التطبيق والتواصل',
                        icon: Icons.phone_outlined,
                        onTap: () => _showInfoDialog(
                          context,
                          'حول التطبيق والتواصل',
                          'متجر IT Tools لملحقات الحاسوب والطلاب.',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ProfileLogoutTile(onTap: () => _confirmLogout(context, ref)),
                ],
                const SizedBox(height: 16),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snapshot) {
                    final version = snapshot.data?.version ?? '1.0.0';
                    return Text(
                      'الإصدار $version',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
