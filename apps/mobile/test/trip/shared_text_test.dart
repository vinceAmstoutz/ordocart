import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/offered_shares.dart';

void main() {
  group('Text shared from another app', () {
    testWidgets('goes on the list, one item per line', (tester) async {
      final shares = OfferedShares();
      await pumpShoppingApp(tester, shares: shares);

      shares.share('- milk\n- 2 bread\n- eggs');
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
      expect(find.widgetWithText(ListTile, '2 Bread'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Eggs'), findsOneWidget);
    });
  });
}
