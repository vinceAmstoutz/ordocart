import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  group('Shop map', () {
    testWidgets('maps a new shop with the usual aisles', (tester) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await tester.tapAndSettle(find.text('New shop'));
      await tester.enterText(find.byType(TextField), 'Corner market');
      await tester.pump();
      await tester.tapAndSettle(find.text('Create'));

      expect(find.text('Frozen'), findsOneWidget);
    });

    testWidgets('renames the shop being walked', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);

      await tester.tapAndSettle(find.byTooltip('Shop options'));
      await tester.tapAndSettle(find.text('Rename'));
      await tester.enterText(find.byType(TextField), 'Lidl');
      await tester.pump();
      await tester.tapAndSettle(find.text('Save'));

      expect(find.text('Lidl'), findsOneWidget);
      expect(find.text(mappedShop), findsNothing);
    });

    testWidgets('walks a copy of the shop with its aisles', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);

      await tester.tapAndSettle(find.byTooltip('Shop options'));
      await tester.tapAndSettle(find.text('Duplicate'));
      await tester.enterText(find.byType(TextField), 'Lidl');
      await tester.pump();
      await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Duplicate'));

      expect(find.text('Lidl'), findsOneWidget);
      expect(find.text('Fish'), findsOneWidget);
    });

    testWidgets('deletes the shop being walked once confirmed', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);

      await tester.tapAndSettle(find.byTooltip('Shop options'));
      await tester.tapAndSettle(find.text('Delete'));
      await tester.tapAndSettle(find.widgetWithText(FilledButton, 'Delete'));

      expect(find.text(mappedShop), findsNothing);
    });

    testWidgets('keeps the shop when its deletion is cancelled', (
      tester,
    ) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);

      await tester.tapAndSettle(find.byTooltip('Shop options'));
      await tester.tapAndSettle(find.text('Delete'));
      await tester.tapAndSettle(find.text('Cancel'));

      expect(find.text(mappedShop), findsOneWidget);
    });

    testWidgets('shows a long shop name whole beside the shop switch', (
      tester,
    ) async {
      const name = 'Hypermarché du centre commercial de la Part-Dieu';
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Shop map'));

      await createShop(tester, name);

      expect(tester.takeException(), isNull);
      expect(find.text('Shop'), findsOneWidget);
      expect(find.text(name), findsOneWidget);
    });

    testWidgets('numbers each aisle in the order it is walked', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);

      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Bakery'),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('keeps a two-digit aisle number on one line in large text', (
      tester,
    ) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('10'), 200);

      expect(
        tester.getSize(find.text('10')).height,
        tester.getSize(find.text('9')).height,
      );
    });

    testWidgets('moves an aisle to where it is walked', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);

      await tester.timedDrag(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Bakery'),
          matching: find.byIcon(Icons.drag_handle),
        ),
        Offset(0, tester.getSize(find.byType(ListTile).first).height * 1.5),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Bakery')).dy,
        greaterThan(tester.getTopLeft(find.text('Butcher')).dy),
      );
    });

    testWidgets('moves an aisle held down anywhere on its row', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      final rowHeight = tester.getSize(find.byType(ListTile).first).height;

      final hold = await tester.startGesture(
        tester.getCenter(find.text('Bakery')),
      );
      await tester.pump(const Duration(seconds: 1));
      for (var step = 0; step < 6; step++) {
        await hold.moveBy(Offset(0, rowHeight / 4));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await hold.up();
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Bakery')).dy,
        greaterThan(tester.getTopLeft(find.text('Butcher')).dy),
      );
    });

    testWidgets('says when a change to the shops cannot be saved', (
      tester,
    ) async {
      final database = AppDatabase.inMemory();
      await pumpShoppingApp(tester, database: database);
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await tester.runAsync(
        () => database.customStatement('DROP TABLE store_sections'),
      );

      await createShop(tester, mappedShop);

      expect(find.text('This change could not be saved'), findsOneWidget);
    });

    testWidgets('says when a change to the aisles cannot be saved', (
      tester,
    ) async {
      final database = AppDatabase.inMemory();
      await pumpShoppingApp(tester, database: database);
      await mapShop(tester);
      await scrollToLastAisle(tester);
      await tester.runAsync(
        () => database.customStatement('DROP TABLE store_sections'),
      );

      await removeAisle(tester, 'Pets');

      expect(find.text('This change could not be saved'), findsOneWidget);
    });

    testWidgets('says when a change to the shop cannot be saved', (
      tester,
    ) async {
      final database = AppDatabase.inMemory();
      await pumpShoppingApp(tester, database: database);
      await mapShop(tester);
      await tester.runAsync(
        () => database.customStatement('DROP TABLE store_sections'),
      );

      await tester.tapAndSettle(find.byTooltip('Shop options'));
      await tester.tapAndSettle(find.text('Rename'));
      await tester.enterText(find.byType(TextField), 'Lidl');
      await tester.pump();
      await tester.tapAndSettle(find.text('Save'));

      expect(find.text('This change could not be saved'), findsOneWidget);
    });

    testWidgets('waits for a name before mapping a shop', (tester) async {
      await pumpShoppingApp(tester);
      await tester.tapAndSettle(find.byTooltip('Shop map'));
      await tester.tapAndSettle(find.text('New shop'));

      await tester.tapAndSettle(find.text('Create'));

      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('walks the shop the shopper picks', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await createShop(tester, 'Hypermarket');

      await tester.tapAndSettle(find.text('Hypermarket'));
      await tester.tapAndSettle(find.text(mappedShop).last);

      expect(find.text('Hypermarket'), findsNothing);
    });

    testWidgets('removes an aisle the shop does not have', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await tester.drag(
        find.byType(ReorderableListView),
        const Offset(0, -800),
      );
      await tester.pumpAndSettle();

      await removeAisle(tester, 'Pets');

      expect(find.widgetWithText(ListTile, 'Pets'), findsNothing);
    });

    testWidgets('removes an aisle at once, saying so', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await scrollToLastAisle(tester);

      await removeAisle(tester, 'Pets');

      expect(find.widgetWithText(ListTile, 'Pets'), findsNothing);
      expect(find.text('Aisle removed'), findsOneWidget);
    });

    testWidgets('puts a removed aisle back where it was when undone', (
      tester,
    ) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await removeAisle(tester, 'Dairy');

      await tester.tapAndSettle(find.text('Undo'));

      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Dairy'),
          matching: find.text('5'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('adds an aisle of its own to the shop', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await scrollToLastAisle(tester);

      await tester.tapAndSettle(find.text('Add aisle'));
      await tester.enterText(find.byType(TextField), 'Organic');
      await tester.pump();
      await tester.tapAndSettle(find.text('Add'));

      await scrollToLastAisle(tester);
      expect(find.widgetWithText(ListTile, 'Organic'), findsOneWidget);
    });

    testWidgets('brings back a usual aisle picked among the missing ones', (
      tester,
    ) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await scrollToLastAisle(tester);
      await removeAisle(tester, 'Pets');

      await tester.tapAndSettle(find.widgetWithText(ActionChip, 'Pets'));

      await scrollToLastAisle(tester);
      expect(find.widgetWithText(ListTile, 'Pets'), findsOneWidget);
    });

    testWidgets(
      'brings back a usual aisle once when its chip is tapped twice',
      (tester) async {
        await pumpShoppingApp(tester);
        await mapShop(tester);
        await scrollToLastAisle(tester);
        await removeAisle(tester, 'Pets');

        await tester.tap(find.widgetWithText(ActionChip, 'Pets'));
        await tester.tap(find.widgetWithText(ActionChip, 'Pets'));
        await tester.pumpAndSettle();

        await scrollToLastAisle(tester);
        expect(find.widgetWithText(ListTile, 'Pets'), findsOneWidget);
      },
    );

    testWidgets('keeps the aisles of each shop to itself', (tester) async {
      await pumpShoppingApp(tester);
      await mapShop(tester);
      await scrollToLastAisle(tester);
      await removeAisle(tester, 'Pets');

      await createShop(tester, 'Hypermarket');

      await scrollToLastAisle(tester);
      expect(find.widgetWithText(ListTile, 'Pets'), findsOneWidget);
    });
  });
}
