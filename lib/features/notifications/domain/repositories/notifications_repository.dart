import 'package:it_tools_app/core/utils/result.dart';

enum NotificationSection { today, earlier }

/// أنواع الإشعارات المسموحة حسب BR-27 (عروض ومنتجات وكوبونات فقط، بدون شحن/طلبات)
enum NotificationBadgeType { gift, flash, coupon }

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationSection section;
  final NotificationBadgeType badgeType;
  final bool isUnread;
  final String? targetRoute;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.section,
    required this.badgeType,
    this.isUnread = false,
    this.targetRoute,
  });

  AppNotificationItem copyWith({bool? isUnread}) {
    return AppNotificationItem(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      section: section,
      badgeType: badgeType,
      isUnread: isUnread ?? this.isUnread,
      targetRoute: targetRoute,
    );
  }
}

class NotificationSettings {
  final bool promoNotifications;
  final bool universityOffers;

  const NotificationSettings({
    this.promoNotifications = true,
    this.universityOffers = true,
  });

  NotificationSettings copyWith({
    bool? promoNotifications,
    bool? universityOffers,
  }) {
    return NotificationSettings(
      promoNotifications: promoNotifications ?? this.promoNotifications,
      universityOffers: universityOffers ?? this.universityOffers,
    );
  }
}

abstract class NotificationsRepository {
  Future<Result<List<AppNotificationItem>>> list(int page);
  Future<Result<void>> markRead(String id);
  Future<Result<void>> markAllRead();
  Future<Result<NotificationSettings>> updateSettings(
    NotificationSettings settings,
  );
}
