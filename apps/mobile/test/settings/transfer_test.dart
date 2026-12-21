import 'dart:io';

import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/kept_file.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Moving lists to another phone', () {
    testWidgets('saves the lists to a file', (tester) async {
      final file = KeptFile();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        file: file,
      );
      await tapMicrophone(tester);
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Export lists and shops'));

      expect(file.saved!.lists.single.items.single.label.value, 'milk');
    });

    testWidgets('says the file was saved', (tester) async {
      await pumpShoppingApp(tester);
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Export lists and shops'));

      expect(find.text('Lists and shops exported'), findsOneWidget);
    });

    testWidgets('says nothing when the shopper backs out of saving', (
      tester,
    ) async {
      await pumpShoppingApp(tester, file: _UnsavedFile());
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Export lists and shops'));

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('says so when the file cannot be saved', (tester) async {
      await pumpShoppingApp(tester, file: _BrokenFile());
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Export lists and shops'));

      expect(
        find.text('The lists and shops could not be exported'),
        findsOneWidget,
      );
    });

    testWidgets('adds the lists of a file to those on the phone', (
      tester,
    ) async {
      final bread = Id<ShoppingItem>('bread');
      final file = KeptFile()
        ..picked = Snapshot(
          lists: [
            ShoppingList.opened(
              id: Id<ShoppingList>('from-the-old-phone'),
              name: PeriodListName(month: 11, year: 2026),
            ).add(ShoppingItem.pending(id: bread, label: ItemLabel('bread'))),
          ],
          shops: const [],
        );
      await pumpShoppingApp(tester, file: file);
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Import lists and shops'));
      expect(find.text('Added 1 list and 0 shops'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, 'Bread'), findsOneWidget);
    });

    testWidgets('says so when the file is not one it saved', (tester) async {
      await pumpShoppingApp(tester, file: KeptFile()..unreadable = true);
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Import lists and shops'));

      expect(find.text('This file was not saved by OrdoCart'), findsOneWidget);
    });

    testWidgets('says so when the file cannot be added', (tester) async {
      await pumpShoppingApp(tester, file: _BrokenFile());
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Import lists and shops'));

      expect(find.text('This file could not be imported'), findsOneWidget);
    });

    testWidgets('asks to update when a newer app saved the file', (
      tester,
    ) async {
      await pumpShoppingApp(tester, file: _NewerFile());
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Import lists and shops'));

      expect(
        find.text(
          'A newer OrdoCart saved this file: update the app to import it',
        ),
        findsOneWidget,
      );
    });

    testWidgets('adds nothing when no file is picked', (tester) async {
      await pumpShoppingApp(tester);
      await openExportAndImport(tester);

      await tester.tapAndSettle(find.text('Import lists and shops'));

      expect(find.byType(SnackBar), findsNothing);
    });
  });
}

/// A file the shopper backs out of naming.
class _UnsavedFile extends KeptFile {
  @override
  Future<bool> save(Snapshot snapshot) async => false;
}

/// A file the phone fails to write or read, as when storage is full.
class _BrokenFile extends KeptFile {
  @override
  Future<bool> save(Snapshot snapshot) async =>
      throw const FileSystemException('No space left on device');

  @override
  Future<Snapshot?> open() async =>
      throw const FileSystemException('Permission denied');
}

/// A file saved by a newer version of the app.
class _NewerFile extends KeptFile {
  @override
  Future<Snapshot?> open() async => throw const NewerSnapshot();
}

/// Opens the screen to export and import from the settings, keeping the
/// settings themselves short.
Future<void> openExportAndImport(WidgetTester tester) async {
  await tester.tapAndSettle(find.byTooltip('Settings'));
  expect(find.text('Export lists and shops'), findsNothing);
  await tester.tapAndSettle(find.text('Export and import'));
}
