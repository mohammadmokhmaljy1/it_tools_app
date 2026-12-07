import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/widgets/app_toast.dart';
import 'package:it_tools_app/core/widgets/empty_state.dart';
import 'package:it_tools_app/core/widgets/error_view.dart';
import 'package:it_tools_app/core/widgets/skeleton.dart';

void main() {
  group('showAppToast', () {
    testWidgets(
      'displays success and error floating toasts and auto-dismisses after 3 seconds',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => showAppToast(
                        context,
                        'تمت الإضافة بنجاح',
                        tone: AppToastTone.success,
                      ),
                      child: const Text('Show Success'),
                    ),
                    ElevatedButton(
                      onPressed: () => showAppToast(
                        context,
                        'حدث خطأ في الشبكة',
                        tone: AppToastTone.error,
                      ),
                      child: const Text('Show Error'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show Success'));
        await tester.pumpAndSettle();
        expect(find.text('تمت الإضافة بنجاح'), findsOneWidget);
        expect(find.byIcon(Iconsax.tick_circle), findsOneWidget);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.text('تمت الإضافة بنجاح'), findsNothing);

        await tester.tap(find.text('Show Error'));
        await tester.pump();
        expect(find.text('حدث خطأ في الشبكة'), findsOneWidget);
        expect(find.byIcon(Iconsax.close_circle), findsOneWidget);
      },
    );
  });

  group('EmptyState & ErrorView', () {
    testWidgets(
      'EmptyState renders title, description, and triggers optional action button',
      (tester) async {
        bool actionPressed = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EmptyState(
                title: 'السلة فارغة',
                description: 'لم تقم بإضافة أي منتج بعد',
                actionLabel: 'تصفح المنتجات',
                onAction: () => actionPressed = true,
              ),
            ),
          ),
        );

        expect(find.text('السلة فارغة'), findsOneWidget);
        expect(find.text('لم تقم بإضافة أي منتج بعد'), findsOneWidget);
        await tester.tap(find.text('تصفح المنتجات'));
        await tester.pump();
        expect(actionPressed, isTrue);
      },
    );

    testWidgets(
      'ErrorView extracts Failure message and triggers retry button',
      (tester) async {
        bool retried = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ErrorView(
                error: const NetworkFailure(message: 'لا يوجد اتصال بالإنترنت'),
                onRetry: () => retried = true,
              ),
            ),
          ),
        );

        expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
        await tester.tap(find.text('إعادة المحاولة'));
        await tester.pump();
        expect(retried, isTrue);
      },
    );
  });

  group('Skeleton & AsyncValueUiExtension', () {
    testWidgets(
      'ListSkeleton, ProductGridSkeleton, and AsyncValue.whenUi render loading, error, and data states',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    const ListSkeleton(itemCount: 2),
                    const ProductGridSkeleton(itemCount: 2),
                    const AsyncValue<String>.loading().whenUi(
                      data: (val) => Text(val),
                    ),
                    AsyncValue<String>.error(
                      const ServerFailure(message: 'خطأ خادم'),
                      StackTrace.empty,
                    ).whenUi(data: (val) => Text(val), onRetry: () {}),
                    const AsyncValue<String>.data('بيانات جاهزة')
                        .whenUi(data: (val) => Text(val)),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('خطأ خادم'), findsOneWidget);
        expect(find.text('بيانات جاهزة'), findsOneWidget);
      },
    );
  });
}
