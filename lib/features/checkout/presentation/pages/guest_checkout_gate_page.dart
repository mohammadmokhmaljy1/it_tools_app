import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class GuestCheckoutGatePage extends ConsumerWidget {
  final String destinationPath;

  const GuestCheckoutGatePage({
    super.key,
    this.destinationPath = AppRouter.checkout,
  });

  String _withFrom(String routePath) {
    return Uri(
      path: routePath,
      queryParameters: {'from': destinationPath},
    ).toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStatusProvider);

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        if (auth.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.go(destinationPath);
            }
          });
        }

        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRouter.cart);
                }
              },
            ),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.blue.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        size: 42,
                        color: AppColors.blue,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'سجّل دخولك لإتمام الطلب، سلتك محفوظة',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headingH2,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'جميع المنتجات التي اخترتها محفوظة في سلتك وستبقى بانتظارك فور تسجيل الدخول.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // 1. زر المتابعة عبر Google
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            context.push(_withFrom(AppRouter.login)),
                        icon: const Icon(
                          Icons.g_mobiledata_rounded,
                          size: 28,
                          color: AppColors.textPrimary,
                        ),
                        label: Text(
                          'المتابعة عبر Google',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColors.borderDefault,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. زر دخول بالبريد
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            context.push(_withFrom(AppRouter.login)),
                        icon: const Icon(
                          Icons.email_outlined,
                          size: 20,
                          color: AppColors.onBrand,
                        ),
                        label: Text(
                          'دخول بالبريد',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.onBrand,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.actionPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 3. زر إنشاء حساب
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: TextButton(
                        onPressed: () =>
                            context.push(_withFrom(AppRouter.register)),
                        style: TextButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: AppColors.blue),
                          ),
                        ),
                        child: Text(
                          'إنشاء حساب',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.blue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
