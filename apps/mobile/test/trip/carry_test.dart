import 'dart:math' as math;

import 'package:flutter/rendering.dart';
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
  testWidgets('the aisle it would land in stays readable on a dark phone', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final speech = ScriptedSpeech()..heard = 'milk';
    await pumpShoppingApp(tester, speech: speech);
    await mapShop(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapMicrophone(tester);
    speech.heard = 'bread';
    await tapMicrophone(tester);
    await dragOnto(tester, 'Bread', aisle: 'Bakery');

    final from = tester.getCenter(find.text('Milk'));
    final hold = await tester.startGesture(from);
    await tester.pump(const Duration(seconds: 1));
    await hold.moveTo(tester.getCenter(find.text('Bakery')));
    // Long enough for the items' text to have changed colour.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final card = tester.widget<Card>(
      find.ancestor(of: find.text('Bakery'), matching: find.byType(Card)),
    );
    Color drawn(String text) => tester
        .renderObject<RenderParagraph>(find.text(text).first)
        .text
        .style!
        .color!;

    expect(contrast(drawn('Bakery'), card.color!), greaterThanOrEqualTo(4.5));
    expect(contrast(drawn('Bread'), card.color!), greaterThanOrEqualTo(4.5));
    await hold.up();
    await tester.pumpAndSettle();
  });
}
