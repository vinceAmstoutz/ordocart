import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/app.dart';
import 'package:ordocart/bootstrap/composition_root.dart';

import 'kept_file.dart';
import 'offered_shares.dart';
import 'recorded_home_screen.dart';
import 'recorded_screen.dart';
import 'recorded_sharing.dart';
import 'recorded_shortcuts.dart';
import 'recorded_speaker.dart';
import 'scripted_speech.dart';
import 'stopped_clock.dart';

/// Starts the whole app over an in-memory store, or [database], and a
/// scripted microphone; unless [settle] is false, waits for it to show what
/// it read.
Future<CompositionRoot> pumpShoppingApp(
  WidgetTester tester, {
  AppDatabase? database,
  bool settle = true,
  ScriptedSpeech? speech,
  RecordedShortcuts? shortcuts,
  RecordedSharing? sharing,
  RecordedHomeScreen? homeScreen,
  OfferedShares? shares,
  RecordedScreen? screen,
  KeptFile? file,
  RecordedSpeaker? speaker,
  Locale deviceLocale = const Locale('en', 'US'),
  DateTime? today,
  bool firstStart = false,
}) async {
  final root = CompositionRoot(
    database: database ?? AppDatabase.inMemory(),
    speech: speech ?? ScriptedSpeech(),
    shortcuts: shortcuts ?? RecordedShortcuts(),
    sharing: sharing ?? RecordedSharing(),
    homeScreen: homeScreen ?? RecordedHomeScreen(),
    shares: shares ?? OfferedShares(),
    screen: screen ?? RecordedScreen(),
    file: file ?? KeptFile(),
    speaker: speaker ?? RecordedSpeaker(),
    clock: StoppedClock(today ?? DateTime(2026, 12, 14)),
  );
  addTearDown(root.dispose);
  // Past the first start, the tour of the swipes was already seen.
  if (!firstStart) await root.gestureSettings.sawSwipeTour();
  // The phone itself speaks the device language, as a real phone does: a
  // test binding left in US English would hide what only shows there.
  final platform = tester.platformDispatcher
    ..localeTestValue = deviceLocale
    ..localesTestValue = [deviceLocale];
  await tester.pumpWidget(ShoppingApp(root: root, deviceLocale: deviceLocale));
  if (settle) await tester.pumpAndSettle();
  // Put back while the store is still open: the app hears the change.
  addTearDown(platform.clearLocalesTestValue);
  addTearDown(platform.clearLocaleTestValue);
  return root;
}

/// Asks the app to listen, then waits for what it heard to be listed.
Future<void> tapMicrophone(WidgetTester tester) =>
    tester.tapAndSettle(find.byIcon(Icons.mic));

/// Shortcuts for driving the app like a shopper.
extension Shopper on WidgetTester {
  /// Taps [finder], then waits for the app to settle.
  Future<void> tapAndSettle(Finder finder) async {
    await tap(finder);
    await pumpAndSettle();
  }
}

/// Maps a shop with the usual aisles from the trip page.
Future<void> mapShop(WidgetTester tester) async {
  await tester.tapAndSettle(find.byTooltip('Shop map'));
  await createShop(tester, mappedShop);
}

/// The name of the shop [mapShop] creates.
const String mappedShop = 'Corner market';

/// Creates a shop called [name] from the shop map.
Future<void> createShop(WidgetTester tester, String name) async {
  await tester.tapAndSettle(find.text('New shop'));
  await tester.enterText(find.byType(TextField), name);
  await tester.pump();
  await tester.tapAndSettle(find.text('Create'));
}

/// Drags the aisle [name] of the shop map down until it sits [below] another.
Future<void> moveAisle(
  WidgetTester tester,
  String name, {
  required String below,
}) async {
  final from = tester.getCenter(find.text(name)).dy;
  final to = tester.getCenter(find.text(below)).dy;
  await tester.timedDrag(
    find.descendant(
      of: find.widgetWithText(ListTile, name),
      matching: find.byIcon(Icons.drag_handle),
    ),
    Offset(0, to - from + 1),
    const Duration(milliseconds: 300),
  );
  await tester.pumpAndSettle();
}

/// Takes the aisle [name] off the shop map, confirming it.
Future<void> removeAisle(WidgetTester tester, String name) async {
  await tester.tapAndSettle(
    find.descendant(
      of: find.widgetWithText(ListTile, name),
      matching: find.byTooltip('Remove aisle'),
    ),
  );
  await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Remove aisle'));
}

/// Scrolls the shop map down to its last aisle and the missing ones.
Future<void> scrollToLastAisle(WidgetTester tester) async {
  await tester.drag(find.byType(ReorderableListView), const Offset(0, -800));
  await tester.pumpAndSettle();
}

/// Holds [item] down and drops it on the card of [aisle].
Future<void> dragOnto(
  WidgetTester tester,
  String item, {
  required String aisle,
}) async {
  final from = tester.getCenter(find.text(item));
  final hold = await tester.startGesture(from);
  await tester.pump(const Duration(seconds: 1));
  // Aisles that hold nothing yet only show once an item is carried.
  final to = tester.getCenter(find.widgetWithText(Card, aisle));
  for (var step = 1; step <= 5; step++) {
    await hold.moveTo(Offset.lerp(from, to, step / 5)!);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await hold.up();
  await tester.pumpAndSettle();
}

/// Runs the screen reader action called [label], the way a shopper who
/// cannot swipe reaches what a swipe does.
Future<void> performCustomAction(WidgetTester tester, String label) async {
  bool named(SemanticsNode node) => node
      .getSemanticsData()
      .customSemanticsActionIds!
      .any((id) => CustomSemanticsAction.getAction(id)!.label == label);
  final tile = find.semantics.byPredicate(named);
  final id = tile
      .evaluate()
      .single
      .getSemanticsData()
      .customSemanticsActionIds!
      .firstWhere((id) => CustomSemanticsAction.getAction(id)!.label == label);
  tester.semantics.customAction(tile, CustomSemanticsAction.getAction(id)!);
  await tester.pumpAndSettle();
}
