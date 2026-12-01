import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:it_tools_app/core/widgets/app_badge.dart';
import 'package:it_tools_app/core/widgets/app_checkbox.dart';
import 'package:it_tools_app/core/widgets/app_chip.dart';
import 'package:it_tools_app/core/widgets/app_radio.dart';
import 'package:it_tools_app/core/widgets/app_switch.dart';
import 'package:it_tools_app/core/widgets/select_card.dart';

void main() {
  group('Shared Selection Widgets & Accessibility (>= 44px)', () {
    testWidgets(
      'AppChip renders selected, disabled with strikethrough, and >= 44px target',
      (tester) async {
        bool tapped = false;
        bool disabledTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Row(
                children: [
                  AppChip(
                    label: 'Blue Switch',
                    selected: true,
                    onTap: () => tapped = true,
                  ),
                  AppChip(
                    label: 'Out of stock',
                    selected: false,
                    disabled: true,
                    onTap: () => disabledTapped = true,
                  ),
                ],
              ),
            ),
          ),
        );

        final enabledChip = find.byType(AppChip).first;
        final size = tester.getSize(enabledChip);
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));

        await tester.tap(enabledChip);
        expect(tapped, isTrue);

        await tester.tap(find.byType(AppChip).last);
        expect(disabledTapped, isFalse);

        final disabledText = tester.widget<Text>(find.text('Out of stock'));
        expect(disabledText.style?.decoration, TextDecoration.lineThrough);
      },
    );

    testWidgets('AppBadge supports all 7 BadgeType variants', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Wrap(
              children: [
                AppBadge(label: '-20%', type: BadgeType.discount),
                AppBadge(label: 'جديد', type: BadgeType.newItem),
                AppBadge(label: 'مكتمل', type: BadgeType.success),
                AppBadge(label: 'قيد المراجعة', type: BadgeType.warning),
                AppBadge(label: 'معلومة', type: BadgeType.info),
                AppBadge(label: 'ملغى', type: BadgeType.danger),
                AppBadge(label: 'عادي', type: BadgeType.neutral),
              ],
            ),
          ),
        ),
      );

      for (final label in [
        '-20%',
        'جديد',
        'مكتمل',
        'قيد المراجعة',
        'معلومة',
        'ملغى',
        'عادي',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets(
      'AppSwitch, AppRadio, AppCheckbox, and SelectCard meet 44px tap targets and respond to taps',
      (tester) async {
        bool switchVal = false;
        bool checkVal = false;
        String radioVal = 'a';
        bool cardSelected = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return Column(
                    children: [
                      AppSwitch(
                        value: switchVal,
                        onChanged: (v) => setState(() => switchVal = v),
                      ),
                      AppRadio<String>(
                        value: 'b',
                        groupValue: radioVal,
                        onChanged: (v) => setState(() => radioVal = v!),
                      ),
                      AppCheckbox(
                        value: checkVal,
                        onChanged: (v) => setState(() => checkVal = v ?? false),
                      ),
                      SelectCard(
                        icon: Icons.storefront_outlined,
                        title: 'استلام من المتجر',
                        subtitle: 'الجميلية، حلب',
                        selected: cardSelected,
                        onTap: () =>
                            setState(() => cardSelected = !cardSelected),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );

        for (final finder in [
          find.byType(AppSwitch),
          find.byType(AppRadio<String>),
          find.byType(AppCheckbox),
          find.byType(SelectCard),
        ]) {
          final size = tester.getSize(finder);
          expect(size.width, greaterThanOrEqualTo(44));
          expect(size.height, greaterThanOrEqualTo(44));
        }

        await tester.tap(find.byType(AppSwitch));
        await tester.pump();
        expect(switchVal, isTrue);

        await tester.tap(find.byType(AppRadio<String>));
        await tester.pump();
        expect(radioVal, 'b');

        await tester.tap(find.byType(AppCheckbox));
        await tester.pump();
        expect(checkVal, isTrue);

        await tester.tap(find.byType(SelectCard));
        await tester.pump();
        expect(cardSelected, isTrue);
      },
    );
  });
}
