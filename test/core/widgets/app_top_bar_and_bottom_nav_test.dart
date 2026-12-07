import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/widgets/app_bottom_nav_bar.dart';
import 'package:it_tools_app/core/widgets/app_top_bar.dart';

void main() {
  group('AppTopBar', () {
    testWidgets('renders main variant with title and notification action', (
      tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppTopBar.main(
              title: 'الرئيسية',
              hasUnreadNotifications: true,
              onNotificationTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.byIcon(Iconsax.notification), findsOneWidget);

      await tester.tap(find.byIcon(Iconsax.notification));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('renders back variant with Iconsax.arrow_right_3 and title', (
      tester,
    ) async {
      bool backed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppTopBar.back(
              title: 'تفاصيل المنتج',
              onBackTap: () => backed = true,
            ),
          ),
        ),
      );

      expect(find.text('تفاصيل المنتج'), findsOneWidget);
      expect(find.byIcon(Iconsax.arrow_right_3), findsOneWidget);

      await tester.tap(find.byIcon(Iconsax.arrow_right_3));
      await tester.pump();
      expect(backed, isTrue);
    });
  });

  group('AppBottomNavBar', () {
    testWidgets(
      'renders 5 tabs in Figma order, displays cart badge count, and wraps in SafeArea',
      (tester) async {
        int selectedTab = 0;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                bottomNavigationBar: AppBottomNavBar(
                  currentIndex: 0,
                  cartItemsCount: 4,
                  onTap: (index) => selectedTab = index,
                ),
              ),
            ),
          ),
        );

        expect(find.text('الرئيسية'), findsOneWidget);
        expect(find.text('الأقسام'), findsOneWidget);
        expect(find.text('السلة'), findsOneWidget);
        expect(find.text('المفضلة'), findsOneWidget);
        expect(find.text('حسابي'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(find.byType(SafeArea), findsWidgets);

        await tester.tap(find.text('السلة'));
        await tester.pump();
        expect(selectedTab, 2);
      },
    );
  });
}
