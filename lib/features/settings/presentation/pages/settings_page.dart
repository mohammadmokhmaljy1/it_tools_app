import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';
import 'package:it_tools_app/features/about/presentation/pages/legal_page.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:it_tools_app/features/notifications/data/repositories/fake_notifications_repository.dart';
import 'package:it_tools_app/features/profile/data/repositories/fake_profile_repository.dart';
import 'package:it_tools_app/features/settings/presentation/widgets/settings_section_widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _handleDeleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDeleteAccountConfirmationDialog(context);
    if (!confirmed) return;

    await ref.read(profileRepositoryProvider).deleteAccount();
    await ref.read(authControllerProvider.notifier).logout();

    if (context.mounted) {
      context.go(AppRouter.home);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final user = ref.watch(authControllerProvider).currentUser;
    final hasUniversity = user?.university != null;
    final settings = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: colors.bgPage,
      appBar: AppBar(
        backgroundColor: colors.bgPage,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'الإعدادات',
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SettingsSectionTitle(title: 'الإشعارات'),
              const SizedBox(height: 8),
              SettingsCardContainer(
                children: [
                  SettingsSwitchRow(
                    title: 'إشعارات العروض والكوبونات',
                    value: settings.promoNotifications,
                    onChanged: notifier.setPromoNotifications,
                  ),
                  if (hasUniversity) ...[
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colors.bgSubtle,
                    ),
                    SettingsSwitchRow(
                      title: 'عروض جامعتي',
                      value: settings.universityOffers,
                      onChanged: notifier.setUniversityOffers,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              const SettingsSectionTitle(title: 'الحساب'),
              const SizedBox(height: 8),
              SettingsCardContainer(
                children: [
                  SettingsNavigationRow(
                    title: 'تعديل الملف',
                    icon: Icons.edit_outlined,
                    onTap: () => context.push(AppRouter.editProfile),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: colors.bgSubtle,
                  ),
                  SettingsNavigationRow(
                    title: 'حذف الحساب',
                    icon: Icons.delete_outline_rounded,
                    isDanger: true,
                    onTap: () => _handleDeleteAccount(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const SettingsSectionTitle(title: 'قانوني'),
              const SizedBox(height: 8),
              SettingsCardContainer(
                children: [
                  SettingsNavigationRow(
                    title: 'الشروط',
                    icon: Icons.description_outlined,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LegalPage(slug: 'terms'),
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: colors.bgSubtle,
                  ),
                  SettingsNavigationRow(
                    title: 'الخصوصية',
                    icon: Icons.verified_user_outlined,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LegalPage(slug: 'privacy'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
