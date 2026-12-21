import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

/// How far apart [a] and [b] stand out, as WCAG measures it: 3 or more for
/// a shape to be told from what is behind it.
double contrast(Color a, Color b) {
  final (light, dark) = (
    math.max(a.computeLuminance(), b.computeLuminance()),
    math.min(a.computeLuminance(), b.computeLuminance()),
  );
  return (light + .05) / (dark + .05);
}

void main() {
  testWidgets('a carried item stands out from the cards on a dark phone', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
    await tapMicrophone(tester);

    final hold = await tester.startGesture(tester.getCenter(find.text('Milk')));
    await tester.pump(const Duration(seconds: 1));
    final carried = find
        .ancestor(of: find.text('Milk').last, matching: find.byType(Material))
        .first;
    final theme = Theme.of(tester.element(carried));
    // A Material given no colour of its own takes the theme's canvas.
    final color = tester.widget<Material>(carried).color ?? theme.canvasColor;

    expect(contrast(color, theme.cardTheme.color!), greaterThanOrEqualTo(3));
    await hold.up();
    await tester.pumpAndSettle();
  });
}
