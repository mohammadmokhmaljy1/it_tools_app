import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/widgets/app_search_bar.dart';
import 'package:it_tools_app/core/widgets/app_text_field.dart';

void main() {
  group('AppTextField', () {
    testWidgets(
      'renders label, hint, errorText, and toggles password eye icon',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: AppTextField(
                label: 'كلمة المرور',
                hint: 'أدخل كلمة المرور',
                errorText: 'كلمة المرور قصيرة',
                isPassword: true,
              ),
            ),
          ),
        );

        expect(find.text('كلمة المرور'), findsOneWidget);
        expect(find.text('أدخل كلمة المرور'), findsOneWidget);
        expect(find.text('كلمة المرور قصيرة'), findsOneWidget);
        expect(find.byIcon(Iconsax.eye), findsOneWidget);

        await tester.tap(find.byIcon(Iconsax.eye));
        await tester.pump();
        expect(find.byIcon(Iconsax.eye_slash), findsOneWidget);
      },
    );

    testWidgets('forces LTR textDirection for email and phone inside RTL UI', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Column(
                children: [
                  AppTextField(
                    label: 'البريد',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  AppTextField(
                    label: 'الهاتف',
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final textFields = tester.widgetList<TextField>(find.byType(TextField));
      for (final field in textFields) {
        expect(field.textDirection, TextDirection.ltr);
      }
    });
  });

  group('AppSearchBar', () {
    testWidgets(
      'has height 48, shows clear button when non-empty, and fires callbacks',
      (tester) async {
        String latestQuery = '';
        String submittedQuery = '';

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppSearchBar(
                onChanged: (v) => latestQuery = v,
                onSubmitted: (v) => submittedQuery = v,
              ),
            ),
          ),
        );

        final size = tester.getSize(find.byType(AppSearchBar));
        expect(size.height, 48);
        expect(find.byIcon(Iconsax.close_circle), findsNothing);

        await tester.enterText(find.byType(TextField), 'كيبورد');
        await tester.pump();

        expect(latestQuery, 'كيبورد');
        expect(find.byIcon(Iconsax.close_circle), findsOneWidget);

        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pump();
        expect(submittedQuery, 'كيبورد');

        await tester.tap(find.byIcon(Iconsax.close_circle));
        await tester.pump();
        expect(latestQuery, '');
        expect(find.byIcon(Iconsax.close_circle), findsNothing);
      },
    );

    testWidgets('readOnly variant opens /search route when tapped', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const Scaffold(body: AppSearchBar(readOnly: true)),
          ),
          GoRoute(
            path: AppRouter.search,
            builder: (_, _) => const Scaffold(body: Text('Search Destination')),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppSearchBar));
      await tester.pumpAndSettle();

      expect(find.text('Search Destination'), findsOneWidget);
    });
  });
}
