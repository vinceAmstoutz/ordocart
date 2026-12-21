import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  group('The privacy policy', () {
    testWidgets('is read from the settings', (tester) async {
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Settings'));

      await tester.tapAndSettle(find.text('Privacy policy'));

      expect(find.text('OrdoCart privacy policy'), findsOneWidget);
      expect(find.textContaining('OrdoCart collects nothing'), findsOneWidget);
    });
  });
}
