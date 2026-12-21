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

    testWidgets('credit the Open Food Facts catalogue', (tester) async {
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('Licenses'));

      await tester.tapAndSettle(find.text('Open Food Facts'));

      expect(
        find.textContaining('© Open Food Facts contributors'),
        findsOneWidget,
      );
      expect(find.textContaining('Open Database License'), findsOneWidget);
    });

    testWidgets('credit the font under its own license', (tester) async {
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('Licenses'));

      await tester.tapAndSettle(find.text('Plus Jakarta Sans'));

      expect(
        find.textContaining('SIL Open Font License, Version 1.1'),
        findsOneWidget,
      );
    });
  });
}
