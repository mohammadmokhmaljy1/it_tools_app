import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';
import 'package:it_tools_app/features/notifications/data/repositories/fake_notifications_repository.dart';
import 'package:it_tools_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:it_tools_app/features/notifications/presentation/widgets/notification_card.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      if (pos.pixels >= pos.maxScrollExtent - 120) {
        ref.read(notificationsControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onNotificationTap(AppNotificationItem item) async {
    await ref.read(notificationsControllerProvider.notifier).markRead(item.id);
    if (!mounted) return;
    final target = item.badgeType == NotificationBadgeType.coupon
        ? AppRouter.cart
        : (item.targetRoute ?? AppRouter.home);
    context.push(target);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final asyncItems = ref.watch(notificationsControllerProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      backgroundColor: colors.bgPage,
      appBar: AppBar(
        backgroundColor: colors.bgPage,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leadingWidth: unreadCount > 0 ? 132 : null,
        leading: unreadCount > 0
            ? TextButton(
                onPressed: () => ref
                    .read(notificationsControllerProvider.notifier)
                    .markAllRead(),
                child: Text(
                  'تحديد الكل كمقروء',
                  style: TextStyle(
                    color: colors.brandBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : null,
        title: Text(
          'الإشعارات',
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.borderDefault),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: colors.textPrimary,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: asyncItems.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Text('تعذّر تحميل الإشعارات')),
          data: (items) {
            final todayItems = items
                .where((e) => e.section == NotificationSection.today)
                .toList();
            final earlierItems = items
                .where((e) => e.section == NotificationSection.earlier)
                .toList();

            return SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (todayItems.isNotEmpty) ...[
                    Text(
                      'اليوم',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...todayItems.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: NotificationCard(
                          item: item,
                          onTap: () => _onNotificationTap(item),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (earlierItems.isNotEmpty) ...[
                    Text(
                      'سابقاً',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...earlierItems.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: NotificationCard(
                          item: item,
                          onTap: () => _onNotificationTap(item),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: colors.statusInfoBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'نرسل الإشعارات للعروض والكوبونات فقط. تابع حالة طلباتك من صفحة «طلباتي».',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: colors.statusInfo,
                              fontSize: 12.5,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.info_outline_rounded,
                          color: colors.statusInfo,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
