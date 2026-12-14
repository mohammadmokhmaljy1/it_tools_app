import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/notifications/domain/repositories/notifications_repository.dart';

class FakeNotificationsRepository implements NotificationsRepository {
  static const int pageSize = 5;

  final List<AppNotificationItem> _items;
  NotificationSettings _settings = const NotificationSettings();

  FakeNotificationsRepository() : _items = _seed();

  static List<AppNotificationItem> _seed() {
    final now = DateTime.now();
    return [
      AppNotificationItem(
        id: '1',
        title: 'عرض خاص لجامعتك 🎓',
        body: 'كوبون UNI15 بخصم 15% لطلاب كلية المعلوماتية - جامعة حلب حتى 30 تشرين الثاني.',
        createdAt: now.subtract(const Duration(hours: 1)),
        section: NotificationSection.today,
        badgeType: NotificationBadgeType.gift,
        isUnread: true,
        targetRoute: AppRouter.home,
      ),
      AppNotificationItem(
        id: '2',
        title: 'عروض اليوم بدأت!',
        body: 'خصومات حتى 30% على الكيبوردات والسماعات لمدة 24 ساعة فقط.',
        createdAt: now.subtract(const Duration(hours: 5)),
        section: NotificationSection.today,
        badgeType: NotificationBadgeType.flash,
        isUnread: true,
        targetRoute: AppRouter.home,
      ),
      AppNotificationItem(
        id: '3',
        title: 'كوبون جديد',
        body: 'استخدم WELCOME5 للحصول على خصم 5\$ على أول طلب فوق 40\$.',
        createdAt: now.subtract(const Duration(days: 1)),
        section: NotificationSection.earlier,
        badgeType: NotificationBadgeType.coupon,
        isUnread: false,
        targetRoute: AppRouter.cart,
      ),
      AppNotificationItem(
        id: '4',
        title: 'منتج جديد لطلاب البرمجة',
        body: 'وصل كيبورد ميكانيكي 75% لاسلكي بإضاءة RGB وبطارية طويلة.',
        createdAt: now.subtract(const Duration(days: 9)),
        section: NotificationSection.earlier,
        badgeType: NotificationBadgeType.flash,
        isUnread: false,
        targetRoute: AppRouter.home,
      ),
    ];
  }

  @override
  Future<Result<List<AppNotificationItem>>> list(int page) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final safePage = page < 1 ? 1 : page;
    final start = (safePage - 1) * pageSize;
    if (start >= _items.length) return const Success([]);
    final end = (start + pageSize).clamp(0, _items.length);
    return Success(List.unmodifiable(_items.sublist(start, end)));
  }

  @override
  Future<Result<void>> markRead(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index < 0) {
      return const Error(NotFoundFailure(message: 'الإشعار غير موجود'));
    }
    _items[index] = _items[index].copyWith(isUnread: false);
    return const Success(null);
  }

  @override
  Future<Result<void>> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isUnread: false);
    }
    return const Success(null);
  }

  @override
  Future<Result<NotificationSettings>> updateSettings(
    NotificationSettings settings,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _settings = settings;
    return Success(_settings);
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return FakeNotificationsRepository();
});

class NotificationsController extends AsyncNotifier<List<AppNotificationItem>> {
  int _page = 1;
  bool _hasMore = true;

  @override
  Future<List<AppNotificationItem>> build() async {
    _page = 1;
    final result = await ref.read(notificationsRepositoryProvider).list(1);
    return switch (result) {
      Success<List<AppNotificationItem>>(:final data) => () {
        _hasMore = data.length >= FakeNotificationsRepository.pageSize;
        return data;
      }(),
      Error() => const [],
    };
  }

  Future<void> loadMore() async {
    if (!_hasMore) return;
    final current = state.asData?.value ?? const [];
    final nextPage = _page + 1;
    final result = await ref
        .read(notificationsRepositoryProvider)
        .list(nextPage);
    if (result case Success<List<AppNotificationItem>>(:final data)) {
      _page = nextPage;
      _hasMore = data.length >= FakeNotificationsRepository.pageSize;
      state = AsyncData([...current, ...data]);
    }
  }

  Future<void> markRead(String id) async {
    await ref.read(notificationsRepositoryProvider).markRead(id);
    final current = state.asData?.value ?? const [];
    state = AsyncData([
      for (final item in current)
        item.id == id ? item.copyWith(isUnread: false) : item,
    ]);
  }

  Future<void> markAllRead() async {
    await ref.read(notificationsRepositoryProvider).markAllRead();
    final current = state.asData?.value ?? const [];
    state = AsyncData([
      for (final item in current) item.copyWith(isUnread: false),
    ]);
  }
}

final notificationsControllerProvider =
    AsyncNotifierProvider<NotificationsController, List<AppNotificationItem>>(
      NotificationsController.new,
    );

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsControllerProvider).asData?.value;
  return list?.where((e) => e.isUnread).length ?? 0;
});

class NotificationSettingsNotifier extends Notifier<NotificationSettings> {
  @override
  NotificationSettings build() => const NotificationSettings();

  Future<void> setPromoNotifications(bool value) async {
    final next = state.copyWith(promoNotifications: value);
    state = next;
    await ref.read(notificationsRepositoryProvider).updateSettings(next);
  }

  Future<void> setUniversityOffers(bool value) async {
    final next = state.copyWith(universityOffers: value);
    state = next;
    await ref.read(notificationsRepositoryProvider).updateSettings(next);
  }
}

final notificationSettingsProvider =
    NotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
      NotificationSettingsNotifier.new,
    );
