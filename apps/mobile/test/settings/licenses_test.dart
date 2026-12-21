import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  group('The licenses', () {
    testWidgets('are listed from the settings', (tester) async {
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Settings'));

      await tester.tapAndSettle(find.text('Licenses'));

      expect(find.byType(LicensePage), findsOneWidget);
    });
  });
}
