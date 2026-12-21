import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/shop/aisle_picker.dart';
import 'package:ordocart/shop/shop_picker.dart';
import 'package:ordocart/trip/basket_progress.dart';
import 'package:ordocart/trip/shop_switcher.dart';

import '../support/harness.dart';
import '../support/recorded_home_screen.dart';
import '../support/recorded_screen.dart';
import '../support/recorded_sharing.dart';
import '../support/recorded_shortcuts.dart';
import '../support/scripted_speech.dart';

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

    testWidgets('leaves the items their room at the usual font size', (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      final header = tester.widget<AppBar>(find.byType(AppBar)).bottom!;

      // The ring, and the shop switcher's full tap target under the name.
      expect(header.preferredSize.height, BasketProgress.size + 30);
    });

    testWidgets('gives the shop switcher a full tap target', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      final target = tester.getSize(
        find.descendant(
          of: find.byType(ShopSwitcher),
          matching: find.byType(InkWell),
        ),
      );

      expect(target.height, greaterThanOrEqualTo(kMinInteractiveDimension));
    });

    testWidgets('lines the basket ring up with the list name in large text', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      final title = find.byWidgetPredicate(
        (widget) => widget is Text && widget.style?.fontSize == 30,
      );

      expect(
        tester.getCenter(find.byType(BasketProgress)).dy,
        moreOrLessEquals(tester.getCenter(title).dy, epsilon: 1),
      );
    });

    testWidgets('names the microphone for everything it can be told', (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      expect(find.widgetWithIcon(FilledButton, Icons.mic), findsOneWidget);
      expect(find.text('Speak'), findsOneWidget);
    });

    testWidgets('lists what the shopper says into the microphone', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');

      await tapMicrophone(tester);

      expect(find.text('Milk'), findsOneWidget);
    });

    testWidgets('keeps each item line just tall enough to tap', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');

      await tapMicrophone(tester);

      expect(tester.getSize(find.widgetWithText(ListTile, 'Milk')).height, 48);
    });

    testWidgets('lists what the shopper types', (tester) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.text('Type items'));
      await tester.enterText(find.byType(TextField), 'milk and bread');
      await tester.pump();
      await tester.tapAndSettle(find.text('Add'));

      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('Bread'), findsOneWidget);
    });

    testWidgets("lists what the shopper types on the keyboard's Done", (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.text('Type items'));
      await tester.enterText(find.byType(TextField), 'milk');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Milk'), findsOneWidget);
    });

    testWidgets('lists each line of a pasted list as its own item', (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.text('Type items'));
      await tester.enterText(find.byType(TextField), '- milk\n- 2 bread\neggs');
      await tester.pump();
      await tester.tapAndSettle(find.text('Add'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
      expect(find.widgetWithText(ListTile, '2 Bread'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Eggs'), findsOneWidget);
    });

    testWidgets('lists nothing when the shopper cancels typing', (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.text('Type items'));
      await tester.enterText(find.byType(TextField), 'milk');
      await tester.pump();
      await tester.tapAndSettle(find.text('Cancel'));

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Milk'), findsNothing);
    });

    testWidgets('corrects an item to what the shopper types', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Edit'));
      await tester.enterText(find.byType(TextField), '2 oat milk');
      await tester.pump();
      await tester.tapAndSettle(find.text('Save'));

      expect(find.text('2 Oat milk'), findsOneWidget);
      expect(find.text('Milk'), findsNothing);
    });

    testWidgets('lists each product an edit names on its own line', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'eggs');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Edit'));
      await tester.enterText(find.byType(TextField), 'milk and bread');
      await tester.pump();
      await tester.tapAndSettle(find.text('Save'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Bread'), findsOneWidget);
    });

    testWidgets('offers the item as it stands to correct', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = '2 milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Edit'));

      expect(find.widgetWithText(TextField, '2 Milk'), findsOneWidget);
    });

    testWidgets('keeps a counted item as it was when saved unchanged', (
      tester,
    ) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = '2 bottles of wine',
      );
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Edit'));
      await tester.tapAndSettle(find.text('Save'));

      expect(find.text('2 bottles · Wine'), findsOneWidget);
    });

    testWidgets('keeps a large amount as it was when saved unchanged', (
      tester,
    ) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = '1250 ml milk',
      );
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Edit'));
      await tester.tapAndSettle(find.text('Save'));

      expect(find.text('1,250 mL Milk'), findsOneWidget);
    });

    testWidgets('says when the microphone heard nothing', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech());

      await tapMicrophone(tester);

      expect(
        find.text('Nothing heard. Tap the microphone and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows that it is listening', (tester) async {
      final speech = ScriptedSpeech()..pending = Completer();
      await pumpShoppingApp(tester, speech: speech);

      await tester.tap(find.byIcon(Icons.mic));
      await tester.pump();

      expect(find.text('Listening…'), findsOneWidget);
      speech.pending!.complete(null);
    });

    testWidgets('starts listening from the launcher shortcut', (tester) async {
      final speech = ScriptedSpeech()..pending = Completer();
      final shortcuts = RecordedShortcuts();
      await pumpShoppingApp(tester, speech: speech, shortcuts: shortcuts);

      expect(shortcuts.title, 'Speak');
      shortcuts.dictate();
      await tester.pump();
      await tester.pump();

      expect(find.text('Listening…'), findsOneWidget);
      speech.pending!.complete(null);
    });

    testWidgets('shows what is left to find on the home screen widget', (
      tester,
    ) async {
      final homeScreen = RecordedHomeScreen();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        homeScreen: homeScreen,
      );

      await tapMicrophone(tester);

      final milk = homeScreen.list!.items.single;
      expect(homeScreen.title, 'Dec 2026');
      expect(milk.text, 'Milk');
      expect(milk.tick, 'Tick off Milk');
      expect(milk.menu, 'More for Milk');
      expect(milk.id, isNotEmpty);
    });

    testWidgets('says on the home screen widget when nothing is left to find', (
      tester,
    ) async {
      final homeScreen = RecordedHomeScreen();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        homeScreen: homeScreen,
      );
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byType(Checkbox));

      expect(homeScreen.list!.items, isEmpty);
      expect(homeScreen.list!.empty, 'Nothing left to find');
      expect(homeScreen.list!.emptyHint, 'Tap the microphone to add something');
    });

    testWidgets('ticks off what was ticked on the widget when back', (
      tester,
    ) async {
      final homeScreen = RecordedHomeScreen();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        homeScreen: homeScreen,
      );
      await tapMicrophone(tester);
      homeScreen.ticked.add(homeScreen.list!.items.single.id);

      // Away and back, through the states Android goes through.
      <AppLifecycleState>[
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pumpAndSettle();

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    });

    testWidgets("opens the item's menu from the widget", (tester) async {
      final homeScreen = RecordedHomeScreen();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        homeScreen: homeScreen,
      );
      await tapMicrophone(tester);

      homeScreen.open(homeScreen.list!.items.single.id);
      await tester.pumpAndSettle();

      expect(find.text('Move to another shop'), findsOneWidget);
    });

    testWidgets("opens the item's menu once the item is shown", (tester) async {
      final homeScreen = RecordedHomeScreen();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        homeScreen: homeScreen,
      );
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byTooltip('Settings'));

      homeScreen.open(homeScreen.list!.items.single.id);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Move to another shop'), findsOneWidget);
    });

    testWidgets('names the home screen widget after the app before a list', (
      tester,
    ) async {
      final homeScreen = RecordedHomeScreen();

      await pumpShoppingApp(tester, homeScreen: homeScreen);

      expect(homeScreen.title, 'OrdoCart');
    });

    testWidgets("starts listening from the home screen widget's microphone", (
      tester,
    ) async {
      final speech = ScriptedSpeech()..pending = Completer();
      final homeScreen = RecordedHomeScreen();
      await pumpShoppingApp(tester, speech: speech, homeScreen: homeScreen);

      expect(homeScreen.speak, 'Speak');
      homeScreen.dictate();
      await tester.pump();
      await tester.pump();

      expect(find.text('Listening…'), findsOneWidget);
      speech.pending!.complete(null);
    });

    testWidgets('stops listening when tapped again', (tester) async {
      final speech = ScriptedSpeech()..pending = Completer();
      await pumpShoppingApp(tester, speech: speech);
      await tester.tap(find.byIcon(Icons.mic));
      await tester.pump();

      await tester.tapAndSettle(find.text('Listening…'));

      expect(find.text('Speak'), findsOneWidget);
    });

    testWidgets('writes each item with a capital letter', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');

      await tapMicrophone(tester);

      expect(find.text('Milk'), findsOneWidget);
    });

    testWidgets('shows how many the shopper asked for', (tester) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'two apples',
      );

      await tapMicrophone(tester);

      expect(find.text('2 Apples'), findsOneWidget);
    });

    testWidgets('shows the unit the shopper asked in', (tester) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'two kilos of potatoes',
      );

      await tapMicrophone(tester);

      expect(find.text('2 kg Potatoes'), findsOneWidget);
    });

    testWidgets('counts packs as packs', (tester) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'three packs of crisps',
      );

      await tapMicrophone(tester);

      expect(find.text('3 packs of Crisps'), findsOneWidget);
    });

    testWidgets('ticks off what the shopper says to tick', (tester) async {
      final speech = ScriptedSpeech()..heard = 'lait';
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: speech,
      );
      await tapMicrophone(tester);

      speech.heard = 'coche le lait';
      await tapMicrophone(tester);

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    });

    testWidgets('unticks what the shopper says to untick', (tester) async {
      final speech = ScriptedSpeech()..heard = 'lait';
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: speech,
      );
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox));

      speech.heard = 'décoche le lait';
      await tapMicrophone(tester);

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    });

    testWidgets('counts bottles as bottles', (tester) async {
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: ScriptedSpeech()..heard = 'une bouteille de vin rouge',
      );

      await tapMicrophone(tester);

      expect(find.text('1 bouteille · Vin rouge'), findsOneWidget);
    });

    testWidgets('counts a bottle asked with "a"', (tester) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'a bottle of wine',
      );

      await tapMicrophone(tester);

      expect(find.text('1 bottle · Wine'), findsOneWidget);
    });

    testWidgets('counts cans as cans', (tester) async {
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: ScriptedSpeech()..heard = 'deux boîtes de thon',
      );

      await tapMicrophone(tester);

      expect(find.text('2 boîtes · Thon'), findsOneWidget);
    });

    testWidgets('counts jars as jars', (tester) async {
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: ScriptedSpeech()..heard = 'un pot de confiture',
      );

      await tapMicrophone(tester);

      expect(find.text('1 pot · Confiture'), findsOneWidget);
    });

    testWidgets('counts bags as bags', (tester) async {
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: ScriptedSpeech()..heard = 'un sachet de gruyère râpé',
      );

      await tapMicrophone(tester);

      expect(find.text('1 sachet · Gruyère râpé'), findsOneWidget);
    });

    testWidgets('names a new list after the month it was opened in', (
      tester,
    ) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        today: DateTime(2026, 12, 14),
      );

      await tapMicrophone(tester);

      expect(find.text('Dec 2026'), findsOneWidget);
    });

    testWidgets('renames the list the way the shopper wants', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.text('Dec 2026'));
      await tester.enterText(find.byType(TextField), 'Party');
      await tester.pump();
      await tester.tapAndSettle(find.text('Save'));

      expect(find.text('Party'), findsOneWidget);
    });

    testWidgets('will not leave the list without a name', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.text('Dec 2026'));
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();

      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );
    });

    testWidgets("moves an item to another shop's list", (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'bread');
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Bakery');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);
      await pickShop(tester, 'Market');

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Move to another shop'));
      await tester.tapAndSettle(
        find.descendant(
          of: find.byType(ShopPicker),
          matching: find.text('Bakery'),
        ),
      );

      expect(find.text('Bread'), findsNothing);
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await tester.tapAndSettle(find.text('Market'));
      await tester.tapAndSettle(find.text('Bakery').last);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Bread'), findsOneWidget);
    });

    testWidgets("switches to another shop's list", (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'bread');
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Bakery');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);
      await pickShop(tester, 'Market');

      await tester.tapAndSettle(find.byTooltip('Shop'));
      await tester.tapAndSettle(
        find.descendant(
          of: find.byType(ShopPicker),
          matching: find.text('Bakery'),
        ),
      );

      expect(find.text('Bread'), findsNothing);
    });

    testWidgets('asks which shop a new list is for', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'bread');
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Bakery');
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tapMicrophone(tester);
      await pickShop(tester, 'Bakery');

      expect(find.text('Bread'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ShopSwitcher),
          matching: find.text('Bakery'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('sets up the aisles of a new shop, not of the first one', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      speech.heard = 'milk';
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Leclerc');
      await removeAisle(tester, 'Dairy');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tapAndSettle(find.byTooltip('Shop'));
      await pickShop(tester, mappedShop);

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Dairy'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('files an item under the aisle it is dragged onto', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      for (final heard in ['milk', 'bread']) {
        speech.heard = heard;
        await tapMicrophone(tester);
      }

      await dragOnto(tester, 'Milk', aisle: 'Bakery');

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Bakery'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('files an item under an aisle that held nothing yet', (
      tester,
    ) async {
      final speech = ScriptedSpeech()..heard = 'milk';
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);

      await dragOnto(tester, 'Milk', aisle: 'Bakery');

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Bakery'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('does not offer items with no aisle as a place to drop', (
      tester,
    ) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tapAndSettle(find.text('Type items'));
      await tester.enterText(find.byType(TextField), 'milk, birthday card');
      await tester.pump();
      await tester.tapAndSettle(find.text('Add'));

      final hold = await tester.startGesture(
        tester.getCenter(find.text('Milk')),
      );
      await tester.pump(const Duration(seconds: 1));
      final unfiled = tester.getCenter(
        find.widgetWithText(Card, 'Birthday card'),
      );
      await hold.moveTo(unfiled);
      await tester.pump(const Duration(milliseconds: 50));
      await hold.moveTo(unfiled + const Offset(0, 1));
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        tester.widget<Card>(find.widgetWithText(Card, 'Birthday card')).color,
        isNull,
      );
      await hold.up();
      await tester.pumpAndSettle();
    });

    testWidgets('asks which shop only once, even when nothing was heard', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Leclerc');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);
      await pickShop(tester, 'Leclerc');

      await tapMicrophone(tester);

      expect(find.byType(ShopPicker), findsNothing);
    });

    testWidgets('adds nothing when the shop question is dismissed', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'bread');
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Bakery');
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tapMicrophone(tester);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();

      expect(find.text('Bread'), findsNothing);
    });

    testWidgets('asks which shop before dictating from the launcher shortcut', (
      tester,
    ) async {
      final shortcuts = RecordedShortcuts();
      await pumpShoppingApp(tester, shortcuts: shortcuts);
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Bakery');
      await tester.pageBack();
      await tester.pumpAndSettle();

      shortcuts.dictate();
      await tester.pumpAndSettle();

      expect(find.byType(ShopPicker), findsOneWidget);
    });

    testWidgets('asks which shop before typing a new list', (tester) async {
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await createShop(tester, 'Market');
      await createShop(tester, 'Bakery');
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tapAndSettle(find.text('Type items'));
      await pickShop(tester, 'Bakery');
      await tester.enterText(find.byType(TextField), 'bread');
      await tester.pump();
      await tester.tapAndSettle(find.text('Add'));

      expect(find.text('Bread'), findsOneWidget);
    });

    testWidgets('ticks an item off once it is in the basket', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byType(Checkbox));

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    });

    testWidgets('names the item its tick box is for to a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      expect(
        tester.getSemantics(find.byType(Checkbox)),
        isSemantics(label: 'Milk', hasCheckedState: true),
      );
      semantics.dispose();
    });

    testWidgets('keeps the screen on once shopping has started', (
      tester,
    ) async {
      final screen = RecordedScreen();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk and bread',
        screen: screen,
      );
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byType(Checkbox).first);

      expect(screen.awake, isTrue);
    });

    testWidgets('offers a new list once everything is in the basket', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byType(Checkbox));

      expect(find.text('Start a new list'), findsOneWidget);
    });

    testWidgets('starts the new list it offered', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox));

      await tester.tapAndSettle(find.text('Start a new list'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsNothing);
    });

    testWidgets('lists again with one tap what a past list held', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox));
      await tester.tapAndSettle(find.text('Start a new list'));

      await tester.tapAndSettle(find.widgetWithText(ActionChip, 'Milk'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
    });

    testWidgets('offers no new list while something is left to find', (
      tester,
    ) async {
      final speech = ScriptedSpeech()..heard = 'milk and bread';
      await pumpShoppingApp(tester, speech: speech);
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byType(Checkbox).first);

      expect(find.text('Start a new list'), findsNothing);
    });

    testWidgets('shows how much of the list is in the basket', (tester) async {
      final speech = ScriptedSpeech()..heard = 'milk and bread';
      await pumpShoppingApp(tester, speech: speech);
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byType(Checkbox).first);

      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('puts an item back on the list when unticked', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox));

      await tester.tapAndSettle(find.byType(Checkbox));

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    });

    testWidgets('deletes an item listed by mistake', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Delete'));

      expect(find.text('Milk'), findsNothing);
    });

    testWidgets('shares what is left to find as text', (tester) async {
      final sharing = RecordedSharing();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk and two kilos of potatoes',
        sharing: sharing,
      );
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Share the list'));

      expect(sharing.shared, <String>['Dec 2026\n- Milk\n- 2 kg Potatoes']);
    });

    testWidgets('shares nothing already in the basket', (tester) async {
      final sharing = RecordedSharing();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk and bread',
        sharing: sharing,
      );
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox).first);

      await tester.tapAndSettle(find.byTooltip('Share the list'));

      expect(sharing.shared.single, isNot(contains('Milk')));
    });

    testWidgets('deletes an item swiped to the left', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.drag(find.text('Milk'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Milk'), findsNothing);
    });

    testWidgets('deletes an item through a screen reader action', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await performCustomAction(tester, 'Delete');

      expect(find.text('Milk'), findsNothing);
      semantics.dispose();
    });

    testWidgets('puts back an item deleted by mistake', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.drag(find.text('Milk'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('Milk'), findsOneWidget);
    });

    testWidgets('stops offering to put an item back after a few seconds', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.drag(find.text('Milk'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('carries an item swiped to the right to the next list', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.drag(find.text('Milk'), const Offset(600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Not in the shop today'), findsOneWidget);
    });

    testWidgets('carries an item to the next list through a screen reader '
        'action', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await performCustomAction(tester, 'Next list');

      expect(find.text('Not in the shop today'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('shows what a swipe to the left does before it is done', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      final swipe = await tester.startGesture(
        tester.getCenter(find.text('Milk')),
      );
      await swipe.moveBy(const Offset(-40, 0));
      await swipe.moveBy(const Offset(-80, 0));
      await tester.pump();

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      await swipe.up();
    });

    testWidgets('shows what a swipe to the right does before it is done', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      final swipe = await tester.startGesture(
        tester.getCenter(find.text('Milk')),
      );
      await swipe.moveBy(const Offset(40, 0));
      await swipe.moveBy(const Offset(80, 0));
      await tester.pump();

      expect(find.byIcon(Icons.redo), findsOneWidget);
      await swipe.up();
    });

    testWidgets('reaches the last item of a long list', (tester) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      for (var n = 1; n <= 12; n++) {
        speech.heard = 'item$n';
        await tapMicrophone(tester);
      }
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();

      await tester.tapAndSettle(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Item12'),
          matching: find.byIcon(Icons.more_vert),
        ),
      );
      await tester.tapAndSettle(find.text('Delete'));

      expect(find.text('Item12'), findsNothing);
    });

    testWidgets('flags an item the shop does not have today', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Not in the shop today'));

      expect(
        find.widgetWithText(ListTile, 'Not in the shop today'),
        findsOneWidget,
      );
    });

    testWidgets('asks before dropping what is not in the basket', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Finish shopping'));

      expect(find.text('Finish shopping?'), findsOneWidget);
    });

    testWidgets('offers no finish before there is a list', (tester) async {
      await pumpShoppingApp(tester);

      final finish = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.done_all),
      );

      expect(finish.onPressed, isNull);
    });

    testWidgets('says how many items finishing drops', (tester) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk and bread',
      );
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Finish shopping'));

      expect(
        find.text('2 items not in the basket will be dropped.'),
        findsOneWidget,
      );
    });

    testWidgets('finishes once the shopper agrees to drop the rest', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byTooltip('Finish shopping'));

      await tester.tapAndSettle(
        find.widgetWithText(TextButton, 'Finish shopping'),
      );

      expect(find.widgetWithText(ListTile, 'Milk'), findsNothing);
    });

    testWidgets('brings the list back when finishing is undone', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byTooltip('Finish shopping'));
      await tester.tapAndSettle(
        find.widgetWithText(TextButton, 'Finish shopping'),
      );

      await tester.tapAndSettle(find.text('Undo'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
    });

    testWidgets('stops offering to undo finishing after a few seconds', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byTooltip('Finish shopping'));
      await tester.tapAndSettle(
        find.widgetWithText(TextButton, 'Finish shopping'),
      );

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('keeps the list when the shopper changes their mind', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byTooltip('Finish shopping'));

      await tester.tapAndSettle(find.text('Cancel'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
    });

    testWidgets('carries what the shop lacked to the next list', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Not in the shop today'));

      await tester.tapAndSettle(find.byTooltip('Finish shopping'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
      expect(find.text('Not in the shop today'), findsNothing);
    });

    testWidgets('takes back that the shop lacked an item', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Not in the shop today'));

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      expect(find.text('Not in the shop today'), findsOneWidget);
      await tester.tapAndSettle(find.text('In the shop after all'));

      expect(find.text('Not in the shop today'), findsNothing);
      expect(find.text('Start a new list'), findsNothing);
    });

    testWidgets('files an item under the aisle it is found in', (tester) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await sayAndFile(tester, speech, 'candles', aisle: 'Household');

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Household'),
          matching: find.text('Candles'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('lists items in the order the shop is walked', (tester) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await sayAndFile(tester, speech, 'milk', aisle: 'Dairy');

      await sayAndFile(tester, speech, 'bread', aisle: 'Bakery');

      expect(
        tester.getTopLeft(find.text('Bread')).dy,
        lessThan(tester.getTopLeft(find.text('Milk')).dy),
      );
    });

    testWidgets('names each aisle once, above its items', (tester) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await sayAndFile(tester, speech, 'milk', aisle: 'Dairy');
      await sayAndFile(tester, speech, 'cheese', aisle: 'Dairy');

      expect(find.text('Dairy'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Dairy')).dy,
        lessThan(tester.getTopLeft(find.text('Milk')).dy),
      );
    });

    testWidgets('files what was listed once its aisle is added', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await removeAisle(tester, 'Dairy');
      await tester.pageBack();
      await tester.pumpAndSettle();
      speech.heard = 'milk';
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await scrollToLastAisle(tester);
      await tester.tapAndSettle(find.widgetWithText(ActionChip, 'Dairy'));
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Dairy'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('files what was listed once its aisle is typed back', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await removeAisle(tester, 'Dairy');
      await tester.pageBack();
      await tester.pumpAndSettle();
      speech.heard = 'milk';
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await scrollToLastAisle(tester);
      await tester.tapAndSettle(find.text('Add aisle'));
      await tester.enterText(find.byType(TextField), 'dairy');
      await tester.pump();
      await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Add'));
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Dairy'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('files again what was listed once its aisle is back', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      speech.heard = 'milk';
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await removeAisle(tester, 'Dairy');
      await scrollToLastAisle(tester);
      await tester.tapAndSettle(find.widgetWithText(ActionChip, 'Dairy'));
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Dairy'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('files again what was listed once its removal is undone', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      speech.heard = 'milk';
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await removeAisle(tester, 'Dairy');
      await tester.tapAndSettle(find.text('Undo'));
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Dairy'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('files what was listed in a shop with no aisles once it '
        'has its usual one', (tester) async {
      await pumpShoppingApp(tester, deviceLocale: const Locale('fr', 'FR'));
      await tester.tapAndSettle(find.byTooltip('Plan du magasin'));
      await tester.tapAndSettle(find.text('Nouveau magasin'));
      await tester.enterText(find.byType(TextField), 'Leclerc');
      await tester.pump();
      await tester.tapAndSettle(find.text('Créer'));
      while (find.byTooltip('Retirer le rayon').evaluate().isNotEmpty) {
        await tester.tapAndSettle(find.byTooltip('Retirer le rayon').first);
      }
      await tester.tapAndSettle(find.byType(BackButton));
      await tester.tapAndSettle(find.text('Saisir des articles'));
      await tester.enterText(find.byType(TextField), 'tomates,pommes de terre');
      await tester.pump();
      await tester.tapAndSettle(find.text('Ajouter'));

      await tester.tapAndSettle(find.byTooltip('Plan du magasin'));
      await tester.tapAndSettle(
        find.widgetWithText(ActionChip, 'Fruits et légumes'),
      );
      await tester.tapAndSettle(find.byType(BackButton));

      for (final product in ['Tomates', 'Pommes de terre']) {
        expect(
          find.descendant(
            of: find.widgetWithText(Card, 'Fruits et légumes'),
            matching: find.text(product),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('keeps a brand typed after its product on its line', (
      tester,
    ) async {
      await pumpShoppingApp(tester, deviceLocale: const Locale('fr', 'FR'));
      await tester.tapAndSettle(find.text('Saisir des articles'));
      await tester.enterText(find.byType(TextField), 'jambon herta');
      await tester.pump();
      await tester.tapAndSettle(find.text('Ajouter'));

      expect(find.text('Jambon herta'), findsOneWidget);
    });

    testWidgets('puts common products in walking order unfiled', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      speech.heard = 'milk and bread';
      await tapMicrophone(tester);

      expect(
        tester.getTopLeft(find.text('Bread')).dy,
        lessThan(tester.getTopLeft(find.text('Milk')).dy),
      );
    });

    testWidgets('remembers the aisle an item was filed under', (tester) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await sayAndFile(tester, speech, 'milk', aisle: 'Dairy');
      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Delete'));

      await tapMicrophone(tester);

      expect(
        find.descendant(
          of: find.widgetWithText(Card, 'Dairy'),
          matching: find.text('Milk'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('follows the aisles once they are rearranged', (tester) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await mapShop(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await sayAndFile(tester, speech, 'milk', aisle: 'Dairy');
      await sayAndFile(tester, speech, 'bread', aisle: 'Bakery');

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await moveAisle(tester, 'Bakery', below: 'Frozen');
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Milk')).dy,
        lessThan(tester.getTopLeft(find.text('Bread')).dy),
      );
    });
  });
}

Future<void> sayAndFile(
  WidgetTester tester,
  ScriptedSpeech speech,
  String heard, {
  required String aisle,
}) async {
  speech.heard = heard;
  await tapMicrophone(tester);
  await tester.tapAndSettle(
    find.descendant(
      of: find.widgetWithText(
        ListTile,
        heard[0].toUpperCase() + heard.substring(1),
      ),
      matching: find.byIcon(Icons.more_vert),
    ),
  );
  await tester.tapAndSettle(find.text('Aisle'));
  await tester.tapAndSettle(
    find.descendant(of: find.byType(AislePicker), matching: find.text(aisle)),
  );
}

/// Picks [shop] in the shop picker on screen.
Future<void> pickShop(WidgetTester tester, String shop) => tester.tapAndSettle(
  find.descendant(of: find.byType(ShopPicker), matching: find.text(shop)),
);
