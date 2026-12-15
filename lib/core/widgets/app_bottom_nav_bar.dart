import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';

class AppBottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int? cartItemsCount;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartItemsCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int count = cartItemsCount ?? ref.watch(cartCountProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(
            top: BorderSide(color: AppColors.borderDefault, width: 0.8),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy900.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: onTap,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: AppColors.blue,
              unselectedItemColor: AppColors.textTertiary,
              selectedLabelStyle: AppTextStyles.captionStrong.copyWith(
                color: AppColors.blue,
                height: 1.4,
              ),
              unselectedLabelStyle: AppTextStyles.caption.copyWith(
                color: AppColors.textTertiary,
                height: 1.4,
              ),
              items: [
                const BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.home_2, size: 22),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.home_25, size: 23),
                  ),
                  label: 'الرئيسية',
                ),
                const BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.category, size: 22),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.category5, size: 23),
                  ),
                  label: 'الأقسام',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Badge.count(
                      count: count,
                      isLabelVisible: count > 0,
                      backgroundColor: AppColors.orange,
                      textColor: AppColors.navy900,
                      child: const Icon(Iconsax.shopping_cart, size: 22),
                    ),
                  ),
                  activeIcon: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Badge.count(
                      count: count,
                      isLabelVisible: count > 0,
                      backgroundColor: AppColors.orange,
                      textColor: AppColors.navy900,
                      child: const Icon(Iconsax.shopping_cart5, size: 23),
                    ),
                  ),
                  label: 'السلة',
                ),
                const BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.heart, size: 22),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.heart5, size: 23),
                  ),
                  label: 'المفضلة',
                ),
                const BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.user, size: 22),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Iconsax.user, size: 23),
                  ),
                  label: 'حسابي',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
