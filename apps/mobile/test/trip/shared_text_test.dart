import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/shop/shop_picker.dart';
import 'package:ordocart/trip/shop_switcher.dart';

import '../support/harness.dart';
import '../support/offered_shares.dart';

void main() {
  group('Text shared from another app', () {
    testWidgets('goes on the list, one item per line', (tester) async {
      final shares = OfferedShares();
      await pumpShoppingApp(tester, shares: shares);

      shares.share('- milk\n- 2 bread\n- eggs');
      await acceptShare(tester);

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
      expect(find.widgetWithText(ListTile, '2 Bread'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Eggs'), findsOneWidget);
    });

    testWidgets('lists nothing when the shopper says not to', (tester) async {
      final shares = OfferedShares();
      await pumpShoppingApp(tester, shares: shares);

      shares.share('- milk');
      await tester.pumpAndSettle();
      expect(find.text('Put what was shared on the list?'), findsOneWidget);
      await tester.tapAndSettle(find.text('Cancel'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsNothing);
    });

    testWidgets('asks which shop it is for when there are several', (
      tester,
    ) async {
      final shares = OfferedShares();
      await pumpShoppingApp(tester, shares: shares);
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Bakery');
      await tester.pageBack();
      await tester.pumpAndSettle();

      shares.share('- bread');
      await acceptShare(tester);
      await tester.tapAndSettle(
        find.descendant(
          of: find.byType(ShopPicker),
          matching: find.text('Bakery'),
        ),
      );

      expect(find.widgetWithText(ListTile, 'Bread'), findsOneWidget);
      expect(find.widgetWithText(ShopSwitcher, 'Bakery'), findsOneWidget);
    });

    testWidgets('reads it in the language the shopper picks', (tester) async {
      final shares = OfferedShares();
      await pumpShoppingApp(tester, shares: shares);
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('System'));
      await tester.tapAndSettle(find.text('Français').last);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      shares.share('- deux pommes');
      await acceptShare(tester);

      expect(find.widgetWithText(ListTile, '2 Pommes'), findsOneWidget);
    });
  });
}
