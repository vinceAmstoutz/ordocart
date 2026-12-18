import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  testWidgets('follows the dark mode of the phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpShoppingApp(tester);

    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('writes in its own typeface', (tester) async {
    await pumpShoppingApp(tester);

    expect(
      Theme.of(tester.element(find.byType(Scaffold)))
          .textTheme
          .bodyLarge
          ?.fontFamily,
      'PlusJakartaSans',
    );
  });
}
