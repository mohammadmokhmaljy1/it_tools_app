import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:it_tools_app/features/catalog/domain/entities/product_details_entities.dart';
import 'package:it_tools_app/features/catalog/presentation/pages/product_details_page.dart';
import 'package:it_tools_app/features/catalog/presentation/providers/product_details_providers.dart';
import 'package:it_tools_app/features/catalog/presentation/widgets/product_details_bottom_bar.dart';

void main() {
  ProductDetailsEntity buildSampleDetails({bool allOutOfStock = false}) {
    return ProductDetailsEntity(
      id: 'prod-1',
      slug: 'mech-keyboard-75',
      name: 'كيبورد ميكانيكي 75% لاسلكي',
      description: 'كيبورد احترافي للمبرمجين',
      specs: const [
        ProductSpecEntity(name: 'الاتصال', value: 'Bluetooth / USB-C'),
      ],
      brandId: 'b1',
      brandName: 'Redragon',
      categoryId: 'c1',
      categoryName: 'كيبورد',
      images: const [
        ProductImageEntity(
          id: 'img-1',
          url: 'assets/images/products/keyboard.png',
          mediumUrl: 'assets/images/products/keyboard.png',
          thumbUrl: 'assets/images/products/keyboard.png',
          variantId: 'var-blue',
        ),
        ProductImageEntity(
          id: 'img-2',
          url: 'assets/images/products/mouse.png',
          mediumUrl: 'assets/images/products/mouse.png',
          thumbUrl: 'assets/images/products/mouse.png',
          variantId: 'var-red',
        ),
      ],
      attributes: const [
        ProductAttributeEntity(
          id: 'attr-switch',
          name: 'السويتش',
          displayType: 'chip',
          values: [
            ProductAttributeValueEntity(id: 'val-blue', value: 'Blue'),
            ProductAttributeValueEntity(id: 'val-red', value: 'Red'),
          ],
        ),
      ],
      variants: [
        ProductVariantEntity(
          id: 'var-blue',
          sku: 'KB-BLUE',
          label: 'السويتش: Blue',
          attributeValueIds: const ['val-blue'],
          isDefault: true,
          priceUsd: 50,
          finalPriceUsd: 40,
          discountPercent: 20,
          stockQty: allOutOfStock ? 0 : 2,
          inStock: !allOutOfStock,
          imageIds: const ['img-1', 'img-2'],
        ),
        ProductVariantEntity(
          id: 'var-red',
          sku: 'KB-RED',
          label: 'السويتش: Red',
          attributeValueIds: const ['val-red'],
          isDefault: false,
          priceUsd: 55,
          finalPriceUsd: 55,
          discountPercent: 0,
          stockQty: allOutOfStock ? 0 : 4,
          inStock: !allOutOfStock,
          imageIds: const ['img-2'],
        ),
      ],
      inStock: !allOutOfStock,
      rating: const ProductRatingEntity(avg: 4.8, count: 42, canRate: false),
      isFavorite: false,
      exchangeRate: 11500,
    );
  }

  group('ProductDetailsPage & Variant Rules', () {
    testWidgets(
      'opens product, switches variant, updates price/images, and enforces stock limit',
      (tester) async {
        final sample = buildSampleDetails();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              productDetailsProvider('prod-1')
                  .overrideWith((ref) async => sample),
            ],
            child: const MaterialApp(
              home: ProductDetailsPage(
                product: {'id': 'prod-1', 'name': 'كيبورد ميكانيكي 75% لاسلكي'},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('كيبورد ميكانيكي 75% لاسلكي'), findsOneWidget);
        expect(find.text('\$40.00'), findsOneWidget);
        expect(find.text('1 / 2'), findsOneWidget);

        final addIcon = find.byIcon(Icons.add_rounded);
        await tester.tap(addIcon);
        await tester.pump();
        expect(find.text('2'), findsOneWidget);

        await tester.tap(addIcon);
        await tester.pump();
        expect(find.text('2'), findsOneWidget);

        final redChip = find.text('Red');
        await tester.ensureVisible(redChip);
        await tester.tap(redChip);
        await tester.pumpAndSettle();
        expect(find.text('\$55.00'), findsOneWidget);
        expect(find.text('1 / 2'), findsNothing);
      },
    );

    testWidgets(
      'shows out-of-stock banner and disables add button when all variants are out of stock',
      (tester) async {
        final outOfStockSample = buildSampleDetails(allOutOfStock: true);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              productDetailsProvider('prod-1')
                  .overrideWith((ref) async => outOfStockSample),
            ],
            child: const MaterialApp(
              home: ProductDetailsPage(product: {'id': 'prod-1'}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('غير متوفر حالياً'), findsNWidgets(2));
        expect(find.text('نفدت الكمية من هذا الخيار'), findsOneWidget);

        final bottomBar = tester.widget<ProductDetailsBottomBar>(
          find.byType(ProductDetailsBottomBar),
        );
        expect(bottomBar.canAddToCart, isFalse);
      },
    );
  });
}
