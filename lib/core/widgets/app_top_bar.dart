import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_radius.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

enum AppTopBarVariant { main, back }

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final AppTopBarVariant variant;
  final String title;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onBackTap;
  final Widget? trailing;
  final bool hasUnreadNotifications;

  const AppTopBar.main({
    super.key,
    required this.title,
    this.onNotificationTap,
    this.trailing,
    this.hasUnreadNotifications = false,
  }) : variant = AppTopBarVariant.main,
       onBackTap = null;

  const AppTopBar.back({
    super.key,
    required this.title,
    this.onBackTap,
    this.trailing,
  }) : variant = AppTopBarVariant.back,
       onNotificationTap = null,
       hasUnreadNotifications = false;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            bottom: BorderSide(color: AppColors.borderDefault, width: 0.8),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: variant == AppTopBarVariant.main
                  ? _buildMainBar()
                  : _buildBackBar(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainBar() {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.headingH2.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (trailing != null) ...[
          trailing!,
          const SizedBox(width: AppSpacing.sm),
        ],
        InkWell(
          onTap: onNotificationTap,
          borderRadius: AppRadius.borderLg,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.subtle,
              borderRadius: AppRadius.borderLg,
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Iconsax.notification,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
                if (hasUnreadNotifications)
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackBar(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap:
              onBackTap ??
              () {
                if (context.canPop()) {
                  context.pop();
                }
              },
          borderRadius: AppRadius.borderLg,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.subtle,
              borderRadius: AppRadius.borderLg,
              border: Border.all(color: AppColors.borderDefault),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Iconsax.arrow_right_3,
              size: 20,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.headingH3.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
