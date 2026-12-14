import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';
import 'package:it_tools_app/features/notifications/data/repositories/fake_notifications_repository.dart';
import 'package:it_tools_app/features/notifications/domain/repositories/notifications_repository.dart';

String formatNotificationTime(DateTime createdAt) {
  final diff = DateTime.now().difference(createdAt);
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
  if (diff.inHours == 1) return 'منذ ساعة';
  if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعات';
  if (diff.inDays == 1) return 'أمس';
  if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
  return DateFormat('yyyy/MM/dd').format(createdAt);
}

class NotificationCard extends StatelessWidget {
  final AppNotificationItem item;
  final VoidCallback onTap;

  const NotificationCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isUnread ? colors.statusInfoBg : colors.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isUnread ? colors.statusInfo : colors.borderDefault,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.isUnread)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 6),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colors.statusWarning,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.title,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.body,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatNotificationTime(item.createdAt),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _NotificationBadgeIcon(badgeType: item.badgeType, colors: colors),
          ],
        ),
      ),
    );
  }
}

class _NotificationBadgeIcon extends StatelessWidget {
  final NotificationBadgeType badgeType;
  final AppSemanticColors colors;

  const _NotificationBadgeIcon({required this.badgeType, required this.colors});

  @override
  Widget build(BuildContext context) {
    final (bgColor, iconColor, iconData) = switch (badgeType) {
      NotificationBadgeType.gift => (
        colors.statusWarningBg,
        colors.statusWarning,
        Icons.card_giftcard_rounded,
      ),
      NotificationBadgeType.flash => (
        colors.statusInfoBg,
        colors.statusInfo,
        Icons.bolt_rounded,
      ),
      NotificationBadgeType.coupon => (
        colors.statusInfoBg,
        colors.statusInfo,
        Icons.confirmation_number_outlined,
      ),
    };

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(iconData, color: iconColor, size: 22),
    );
  }
}

class NotificationsBellButton extends ConsumerWidget {
  final VoidCallback? onPressed;

  const NotificationsBellButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationsCountProvider);
    final colors = context.colors;

    return IconButton(
      onPressed: onPressed ?? () => context.push(AppRouter.notifications),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(Icons.notifications_none_rounded, color: colors.textPrimary),
          if (unread > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                decoration: BoxDecoration(
                  color: colors.statusDanger,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textOnBrand,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
