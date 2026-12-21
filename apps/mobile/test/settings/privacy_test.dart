import 'dart:io';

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

    testWidgets('shows file names without Markdown marks', (tester) async {
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Settings'));

      await tester.tapAndSettle(find.text('Privacy policy'));
      await tester.scrollUntilVisible(
        find.textContaining('ordocart.json'),
        200,
      );

      expect(
        find.textContaining('a file, ordocart.json, wherever'),
        findsOneWidget,
      );
    });

    testWidgets('reads in the language of the app', (tester) async {
      await pumpShoppingApp(tester, deviceLocale: const Locale('de', 'DE'));
      await tester.tapAndSettle(find.byTooltip('Einstellungen'));

      await tester.tapAndSettle(find.text('Datenschutzerklärung'));

      expect(find.text('Datenschutzerklärung von OrdoCart'), findsOneWidget);
    });

    for (final language in ['en', 'fr', 'es', 'de']) {
      test('in $language is the one published', () {
        final published = File('../../docs/privacy/$language.md');
        final bundled = File('assets/privacy/$language.md');

        expect(bundled.readAsStringSync(), published.readAsStringSync());
      });
    }
  });
}
