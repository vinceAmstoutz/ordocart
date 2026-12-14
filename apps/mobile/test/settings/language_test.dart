import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  group('Language', () {
    testWidgets('starts in the language of the device', (tester) async {
      await pumpShoppingApp(tester, deviceLanguageCode: 'fr');

      expect(
        find.text("Touchez le micro et dites ce qu'il vous faut."),
        findsOneWidget,
      );
    });

    testWidgets('switches to the language the shopper picks', (tester) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('English'));
      await tester.tapAndSettle(find.text('Español').last);

      expect(find.text('Ajustes'), findsOneWidget);
    });
  });
}
