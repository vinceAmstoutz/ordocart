import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  group('Shop map', () {
    testWidgets('maps a new shop with the usual aisles', (tester) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await tester.tapAndSettle(find.text('New shop'));
      await tester.enterText(find.byType(TextField), 'Corner market');
      await tester.tapAndSettle(find.text('Create'));

      expect(find.text('Frozen'), findsOneWidget);
    });
  });
}
