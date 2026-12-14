import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  group('Trip page', () {
    testWidgets('invites the shopper to speak when nothing is listed', (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      expect(
        find.text('Tap the microphone and say what you need.'),
        findsOneWidget,
      );
    });
  });
}
