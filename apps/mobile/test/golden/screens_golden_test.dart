import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

/// One state of the app worth seeing, reached from a fresh start.
typedef _Scene = Future<void> Function(WidgetTester tester);

/// Every screen and dialog of the app, in the state a shopper meets it.
final Map<String, _Scene> _scenes = {
  'trip_empty': (_) async {},
  'trip_listening': (tester) async {
    await tester.tap(find.byIcon(Icons.mic));
    await tester.pump();
  },
  'trip_list': _shoppedList,
  'trip_containers': (tester) async {
    await mapShop(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tapAndSettle(find.text('Type items'));
    await _confirmTyped(
      tester,
      'a bottle of wine, two cans of tuna, a jar of jam, a bag of crisps, '
      '3 packs of pasta',
    );
  },
  'trip_all_in_basket': (tester) async {
    await _shoppedList(tester);
    for (final item in ['Milk', '500 g Butter']) {
      await tester.tapAndSettle(
        find.descendant(
          of: find.widgetWithText(ListTile, item),
          matching: find.byType(Checkbox),
        ),
      );
    }
  },
  'trip_suggestions': (tester) async {
    await tester.tapAndSettle(find.text('Type items'));
    await _confirmTyped(tester, 'milk, eggs, butter');
    for (final checkbox in find.byType(Checkbox).evaluate().toList()) {
      await tester.tapAndSettle(find.byWidget(checkbox.widget));
    }
    await tester.tapAndSettle(find.text('Start a new list'));
  },
  'trip_swipe_delete': (tester) async {
    await _shoppedList(tester);
    await _swipeHalfway(tester, 'Milk', -1);
  },
  'trip_undo_delete': (tester) async {
    await _shoppedList(tester);
    await tester.drag(find.text('Milk'), const Offset(-600, 0));
    await tester.pumpAndSettle();
  },
  'trip_swipe_carry': (tester) async {
    await _shoppedList(tester);
    await _swipeHalfway(tester, 'Milk', 1);
  },
  'trip_item_menu': (tester) async {
    await _shoppedList(tester);
    await _openMenuOf(tester, 'Milk');
  },
  'trip_aisle_picker': (tester) async {
    await _shoppedList(tester);
    await _openMenuOf(tester, 'Milk');
    await tester.tapAndSettle(find.text('Aisle'));
  },
  'trip_edit_item': (tester) async {
    await _shoppedList(tester);
    await _openMenuOf(tester, 'Milk');
    await tester.tapAndSettle(find.text('Edit'));
  },
  'trip_add_note': (tester) async {
    await _shoppedList(tester);
    await _openMenuOf(tester, 'Milk');
    await tester.tapAndSettle(find.text('Add a note'));
  },
  'trip_item_note': (tester) async {
    await _shoppedList(tester);
    await _openMenuOf(tester, 'Milk');
    await tester.tapAndSettle(find.text('Add a note'));
    await tester.enterText(find.byType(TextField), 'lactose-free, 1 L');
    await tester.pump();
    await tester.tapAndSettle(find.text('Save'));
  },
  'trip_finish': (tester) async {
    await _shoppedList(tester);
    await tester.tapAndSettle(find.byTooltip('Finish shopping'));
  },
  'trip_drag_item': (tester) async {
    await _shoppedList(tester);
    // Held over the bakery, not yet dropped: the aisles holding nothing
    // show, and the one under the item stands out.
    final hold = await tester.startGesture(tester.getCenter(find.text('Milk')));
    await tester.pump(const Duration(seconds: 1));
    final bakery = tester.getCenter(find.widgetWithText(Card, 'Bakery'));
    await hold.moveTo(bakery);
    await tester.pump(const Duration(milliseconds: 50));
    await hold.moveTo(bakery + const Offset(0, 1));
    await tester.pump(const Duration(milliseconds: 50));
  },
  'trip_rename_list': (tester) async {
    await _shoppedList(tester);
    await tester.tapAndSettle(find.text('Dec 2026'));
  },
  'trip_type_items': (tester) async {
    await tester.tapAndSettle(find.text('Type items'));
    await tester.enterText(find.byType(TextField), '2 L oat milk and eggs');
    await tester.pump();
  },
  'trip_which_shop': (tester) async {
    await _twoShops(tester);
    await tester.tapAndSettle(find.text('Type items'));
  },
  'trip_move_to_shop': (tester) async {
    await _twoShops(tester);
    await tester.tapAndSettle(find.text('Type items'));
    await tester.tapAndSettle(find.text('Market').last);
    await _confirmTyped(tester, 'bread');
    await _openMenuOf(tester, 'Bread');
    await tester.tapAndSettle(find.text('Move to another shop'));
  },
  'past_lists_none': (tester) async {
    await tester.tapAndSettle(find.byTooltip('Past lists'));
  },
  'past_lists': (tester) async {
    await _shoppedList(tester);
    await tester.tapAndSettle(find.byTooltip('Finish shopping'));
    await tester.tapAndSettle(
      find.widgetWithText(TextButton, 'Finish shopping'),
    );
    await tester.tapAndSettle(find.byTooltip('Past lists'));
  },
  'shop_none': (tester) async {
    await tester.tapAndSettle(find.byTooltip('Shop map'));
  },
  'shop_new': (tester) async {
    await tester.tapAndSettle(find.byTooltip('Shop map'));
    await tester.tapAndSettle(find.text('New shop'));
  },
  'shop_aisles': (tester) async {
    await mapShop(tester);
    await tester.tapAndSettle(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Pets'),
        matching: find.byTooltip('Remove aisle'),
      ),
    );
  },
  'shop_add_aisle': (tester) async {
    await mapShop(tester);
    await tester.scrollUntilVisible(find.text('Add aisle'), 200);
    await tester.tapAndSettle(find.text('Add aisle'));
  },
  'shop_options': (tester) async {
    await mapShop(tester);
    await tester.tapAndSettle(find.byTooltip('Shop options'));
  },
  'shop_rename': (tester) async {
    await mapShop(tester);
    await tester.tapAndSettle(find.byTooltip('Shop options'));
    await tester.tapAndSettle(find.text('Rename'));
  },
  'shop_duplicate': (tester) async {
    await mapShop(tester);
    await tester.tapAndSettle(find.byTooltip('Shop options'));
    await tester.tapAndSettle(find.text('Duplicate'));
  },
  'shop_delete': (tester) async {
    await mapShop(tester);
    await tester.tapAndSettle(find.byTooltip('Shop options'));
    await tester.tapAndSettle(find.text('Delete'));
  },
  'settings': (tester) async {
    await tester.tapAndSettle(find.byTooltip('Settings'));
  },
  'settings_language': (tester) async {
    await tester.tapAndSettle(find.byTooltip('Settings'));
    await tester.tapAndSettle(find.byType(DropdownButton<SpokenLocale?>));
  },
  'export_and_import': (tester) async {
    await tester.tapAndSettle(find.byTooltip('Settings'));
    await tester.tapAndSettle(find.text('Export and import'));
  },
};

/// The scenes shown again at the largest font size.
const _largeTextScenes = <String>[
  'trip_empty',
  'trip_list',
  'trip_all_in_basket',
  'trip_item_menu',
  'trip_finish',
  'shop_new',
  'settings',
];

void main() {
  for (final MapEntry(key: name, value: scene) in _scenes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('$name in ${brightness.name} mode', (tester) async {
        await showOnPhone(tester, brightness: brightness);
        final speech = ScriptedSpeech()..pending = Completer();
        await pumpShoppingApp(tester, speech: speech);

        await scene(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${name}_${brightness.name}.png'),
        );
        speech.pending!.complete(null);
      });
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets('swipe_tour in ${brightness.name} mode', (tester) async {
      await showOnPhone(tester, brightness: brightness);
      await pumpShoppingApp(tester, firstStart: true);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/swipe_tour_${brightness.name}.png'),
      );
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('trip_heard_nothing in ${brightness.name} mode', (
      tester,
    ) async {
      await showOnPhone(tester, brightness: brightness);
      await pumpShoppingApp(tester, speech: ScriptedSpeech());
      await tester.tap(find.byIcon(Icons.mic));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/trip_heard_nothing_${brightness.name}.png'),
      );
    });
  }

  // Android's largest font size, where labels wrap or overflow first.
  for (final name in _largeTextScenes) {
    testWidgets('$name with the largest font size', (tester) async {
      await showOnPhone(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final speech = ScriptedSpeech()..pending = Completer();
      await pumpShoppingApp(tester, speech: speech);

      await _scenes[name]!(tester);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${name}_large_text.png'),
      );
      speech.pending!.complete(null);
    });
  }

  testWidgets('trip_list in German, whose long words overflow first', (
    tester,
  ) async {
    await showOnPhone(tester);
    await pumpShoppingApp(tester, deviceLocale: const Locale('de', 'DE'));
    await tester.tapAndSettle(find.byTooltip('Ladenplan'));
    await tester.tapAndSettle(find.text('Neuer Laden'));
    await tester.enterText(find.byType(TextField), 'Wochenmarkt');
    await tester.pump();
    await tester.tapAndSettle(find.text('Anlegen'));
    await tester.tapAndSettle(find.byTooltip('Zurück'));
    await tester.tapAndSettle(find.text('Artikel eintippen'));
    await _confirmTyped(tester, 'Milch, 2 Brot, 500 g Butter, Kerzen');

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/trip_list_de.png'),
    );
  });
}

/// Renders on a common phone screen so the screenshots match what users see.
Future<void> showOnPhone(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
}) async {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  // Real shadows, not the outlines tests draw in their place.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
}

/// A mapped shop whose list holds a bit of everything: filed and unfiled
/// items, one in the basket and one the shop did not have.
Future<void> _shoppedList(WidgetTester tester) async {
  await mapShop(tester);
  await tester.pageBack();
  await tester.pumpAndSettle();
  await tester.tapAndSettle(find.text('Type items'));
  await _confirmTyped(tester, 'milk, 2 bread, 500 g butter, birthday card');
  await tester.tapAndSettle(
    find.descendant(
      of: find.widgetWithText(ListTile, '2 Bread'),
      matching: find.byType(Checkbox),
    ),
  );
  await _openMenuOf(tester, 'Birthday card');
  await tester.tapAndSettle(find.text('Not in the shop today'));
}

/// Two shops on the map, and no list yet.
Future<void> _twoShops(WidgetTester tester) async {
  await tester.tapAndSettle(find.byTooltip('Shop map'));
  await createShop(tester, 'Market');
  await createShop(tester, 'Bakery');
  await tester.pageBack();
  await tester.pumpAndSettle();
}

/// Types [text] in the open prompt and confirms it.
Future<void> _confirmTyped(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tapAndSettle(
    find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(FilledButton),
    ),
  );
}

Future<void> _openMenuOf(WidgetTester tester, String item) =>
    tester.tapAndSettle(
      find.descendant(
        of: find.widgetWithText(ListTile, item),
        matching: find.byIcon(Icons.more_vert),
      ),
    );

/// Holds [item] partway through a swipe, [side] -1 to the left and 1 to the
/// right, so what the swipe does shows underneath.
Future<void> _swipeHalfway(WidgetTester tester, String item, int side) async {
  final swipe = await tester.startGesture(tester.getCenter(find.text(item)));
  await swipe.moveBy(Offset(side * 40.0, 0));
  await swipe.moveBy(Offset(side * 240.0, 0));
  await tester.pump();
}
