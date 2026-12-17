import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  testWidgets('the empty trip screen', (tester) async {
    await showOnPhone(tester);
    await pumpShoppingApp(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/trip_empty_light.png'),
    );
  });
}

/// Renders on a common phone screen so the screenshots match what users see.
Future<void> showOnPhone(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // Real shadows, not the outlines tests draw in their place.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
}
