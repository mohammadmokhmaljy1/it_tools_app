import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/widgets/cart_item_tile.dart';
import 'package:it_tools_app/core/widgets/quantity_stepper.dart';
import 'package:it_tools_app/core/widgets/rating_stars.dart';

void main() {
  group('QuantityStepper', () {
    testWidgets(
      'disables + when value reaches max and switches - to delete icon when value equals min',
      (tester) async {
        int currentValue = 2;
        bool deleted = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return QuantityStepper(
                    value: currentValue,
                    min: 1,
                    max: 2,
                    onChanged: (v) => setState(() => currentValue = v),
                    onDelete: () => deleted = true,
                  );
                },
              ),
            ),
          ),
        );

        expect(find.byIcon(Iconsax.minus), findsOneWidget);
        expect(find.byIcon(Iconsax.trash), findsNothing);

        // At max (2), tapping + does nothing
        await tester.tap(find.byIcon(Iconsax.add));
        await tester.pump();
        expect(currentValue, 2);

        // Decrement to min (1) -> icon turns into trash
        await tester.tap(find.byIcon(Iconsax.minus));
        await tester.pump();
        expect(currentValue, 1);
        expect(find.byIcon(Iconsax.trash), findsOneWidget);

        // Tapping trash triggers onDelete
        await tester.tap(find.byIcon(Iconsax.trash));
        await tester.pump();
        expect(deleted, isTrue);
      },
    );
  });

  group('CartItemTile', () {
    testWidgets(
      'renders product details and shows stock warning when quantity exceeds availableStock',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: CartItemTile(
                title: 'كيبورد ميكانيكي لاسلكي',
                variantLabel: 'أسود · Blue',
                imageUrl: 'assets/images/products/keyboard_mech.png',
                unitPrice: 45.0,
                quantity: 4,
                availableStock: 2,
              ),
            ),
          ),
        );

        expect(find.text('كيبورد ميكانيكي لاسلكي'), findsOneWidget);
        expect(find.text('أسود · Blue'), findsOneWidget);
        expect(find.text('\$45'), findsOneWidget);
        expect(find.text('الكمية المتوفرة 2 فقط'), findsOneWidget);
      },
    );
  });

  group('RatingStars', () {
    testWidgets('display mode renders rating and review count as 4.5 (23)', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RatingStars.display(rating: 4.5, reviewCount: 23),
          ),
        ),
      );

      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('(23)'), findsOneWidget);
      expect(find.byIcon(Iconsax.star1), findsOneWidget);
    });

    testWidgets(
      'interactive mode orders stars RTL (1 on right to 5 on left) and invokes onChanged',
      (tester) async {
        int selected = 1;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return RatingStars.interactive(
                    selectedRating: selected,
                    onChanged: (val) => setState(() => selected = val),
                  );
                },
              ),
            ),
          ),
        );

        final starIcons = find.byType(Icon);
        expect(starIcons, findsNWidgets(5));

        final firstStarCenter = tester.getCenter(starIcons.at(0));
        final fifthStarCenter = tester.getCenter(starIcons.at(4));
        expect(firstStarCenter.dx, greaterThan(fifthStarCenter.dx));

        await tester.tap(starIcons.at(3));
        await tester.pump();
        expect(selected, 4);
      },
    );
  });
}
