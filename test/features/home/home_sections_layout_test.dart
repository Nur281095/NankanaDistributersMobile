import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/features/home/data/home_mock_data.dart';
import 'package:nankana_distributers_mobile/features/home/widgets/home_product_card.dart';
import 'package:nankana_distributers_mobile/features/home/widgets/home_sections.dart';

void main() {
  test('product pages advance four at a time', () {
    final pages = HomeProductRail.pagesOf(HomeMockData.topBrands);
    expect(pages, hasLength(1));
    expect(pages.single, hasLength(4));

    final six = [...HomeMockData.topBrands, ...HomeMockData.topBrands.take(2)];
    final paged = HomeProductRail.pagesOf(six);
    expect(paged, hasLength(2));
    expect(paged.first, hasLength(4));
    expect(paged.last, hasLength(2));
  });

  test('one or two visible products use a single row height', () {
    const width = 160.0;
    final oneRow = HomeProductCard.heightFor(width);
    expect(HomeProductRail.heightForCount(width, 1), oneRow);
    expect(HomeProductRail.heightForCount(width, 2), oneRow);
    expect(HomeProductRail.heightForCount(width, 3), greaterThan(oneRow));
    expect(
      HomeProductRail.heightForCount(width, 4),
      HomeProductRail.heightForCount(width, 3),
    );
  });

  testWidgets('banner slider is shorter than the home slider', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HomeBannerSlider(
            banners: [
              HomeBannerSlide(imageAsset: HomeMockData.promo),
              HomeBannerSlide(imageAsset: HomeMockData.promo),
            ],
            autoplay: false,
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(PageView)).height,
      HomeBannerSlider.height,
    );
    expect(HomeBannerSlider.height, lessThan(240));
  });

  testWidgets('a two-product rail does not keep an empty second row', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeProductRail(
            products: HomeMockData.topBrands.take(2).toList(),
          ),
        ),
      ),
    );

    final rail = find.byType(HomeProductRail);
    final width = HomeProductCard.widthForRail(tester.element(rail));
    final page = find.descendant(of: rail, matching: find.byType(PageView));
    expect(
      tester.getSize(page).height,
      HomeProductRail.heightForCount(width, 2),
    );
    expect(find.byType(HomeProductCard), findsNWidgets(2));
  });
}
