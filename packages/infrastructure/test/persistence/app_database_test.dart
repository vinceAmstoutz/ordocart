import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:sqlite3/sqlite3.dart';

/// The lists as the first release stored them, before lists had a shop.
const String _firstReleaseLists =
    '''
CREATE TABLE shopping_lists (
  id TEXT NOT NULL PRIMARY KEY,
  status TEXT NOT NULL,
  period_month INTEGER,
  period_year INTEGER,
  custom_name TEXT
);
$_itemsBeforeNotes
$_shops
$_memories
INSERT INTO shopping_lists VALUES ('l1', 'open', 12, 2026, NULL);
INSERT INTO shopping_lists VALUES ('l0', 'closed', 11, 2026, NULL);
PRAGMA user_version = 1;
''';

/// A first-release store where the shopper walks a shop.
const String _firstReleaseWithAShop =
    '''
$_firstReleaseLists
INSERT INTO store_layouts VALUES ('s1', 'Market', 1);
''';

/// A store from before items had notes: its lists already have a shop.
const String _storeBeforeNotes =
    '''
CREATE TABLE shopping_lists (
  id TEXT NOT NULL PRIMARY KEY,
  status TEXT NOT NULL,
  period_month INTEGER,
  period_year INTEGER,
  custom_name TEXT,
  shop_id TEXT
);
$_itemsBeforeNotes
$_shops
$_memories
INSERT INTO shopping_lists VALUES ('l1', 'open', 12, 2026, NULL, NULL);
INSERT INTO shopping_items
  VALUES ('i1', 'l1', 0, 'milk', 1, 'piece', 'pending', NULL);
PRAGMA user_version = 2;
''';

/// A store from before the items of a list were indexed, still remembering
/// where a shop removed since kept tea.
const String _storeBeforeIndex =
    '''
CREATE TABLE shopping_lists (
  id TEXT NOT NULL PRIMARY KEY,
  status TEXT NOT NULL,
  period_month INTEGER,
  period_year INTEGER,
  custom_name TEXT,
  shop_id TEXT
);
$_itemsBeforeNotes
ALTER TABLE shopping_items ADD COLUMN note TEXT;
$_shops
$_memories
INSERT INTO store_layouts VALUES ('s1', 'Market', 1);
INSERT INTO section_memories VALUES ('milk', 's1', 'dairy');
INSERT INTO section_memories VALUES ('tea', 'gone', 'hot-drinks');
PRAGMA user_version = 3;
''';

/// The items table of the stores from before notes.
const String _itemsBeforeNotes = '''
CREATE TABLE shopping_items (
  id TEXT NOT NULL PRIMARY KEY,
  list_id TEXT NOT NULL,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  amount REAL NOT NULL,
  unit TEXT NOT NULL,
  status TEXT NOT NULL,
  section_id TEXT
);
''';

/// The table of where each shop keeps things, in every release.
const String _memories = '''
CREATE TABLE section_memories (
  label TEXT NOT NULL,
  layout_id TEXT NOT NULL,
  section_id TEXT NOT NULL,
  PRIMARY KEY (label, layout_id)
);
''';

/// The shops table of every release.
const String _shops = '''
CREATE TABLE store_layouts (
  id TEXT NOT NULL PRIMARY KEY,
  name TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT FALSE
);
''';

/// A first-release store missing its shops table, so that handing its open
/// list to a shop fails half way through the upgrade.
final String _firstReleaseWithoutShops = _firstReleaseLists.replaceFirst(
  _shops,
  '',
);

/// A first-release store whose upgrade by an earlier app was cut short after
/// adding its new columns, before writing the version it reached.
const String _firstReleaseCutShort =
    '''
CREATE TABLE shopping_lists (
  id TEXT NOT NULL PRIMARY KEY,
  status TEXT NOT NULL,
  period_month INTEGER,
  period_year INTEGER,
  custom_name TEXT,
  shop_id TEXT
);
$_itemsBeforeNotes
ALTER TABLE shopping_items ADD COLUMN note TEXT;
$_shops
$_memories
INSERT INTO shopping_lists VALUES ('l1', 'open', 12, 2026, NULL, NULL);
INSERT INTO shopping_items
  VALUES ('i1', 'l1', 0, 'milk', 1, 'piece', 'pending', NULL, 'organic');
PRAGMA user_version = 1;
''';

/// The items of one list, found through the index on their list.
const String _searchedByList =
    'SEARCH shopping_items USING INDEX shopping_items_by_list (list_id=?)';

/// How [database] goes about finding the items of one list.
Future<String> _howItemsOfAListAreFound(AppDatabase database) async => [
  for (final step
      in await database
          .customSelect(
            'EXPLAIN QUERY PLAN '
            "SELECT * FROM shopping_items WHERE list_id = 'l1'",
          )
          .get())
    step.read<String>('detail'),
].join('\n');

/// The store kept in [raw], opened by the app; [raw] stays open after.
AppDatabase _openedOver(Database raw) =>
    AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppDatabase', () {
    test('keeps the store on the device, in its documents folder', () async {
      final documents = Directory.systemTemp.createTempSync('ordocart');
      addTearDown(() => documents.deleteSync(recursive: true));
      const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(pathProvider, (_) async => documents.path);
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(pathProvider, null),
      );

      final database = AppDatabase.onDevice();
      await database.customSelect('SELECT 1').get();
      await database.close();

      expect(File('${documents.path}/ordocart.sqlite').existsSync(), isTrue);
    });

    test('opens an empty store held in memory', () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);

      expect(await DriftShoppingLists(database).findAll(), isEmpty);
    });

    test(
      'keeps the lists of a store from the first release, and their shop',
      () async {
        final database = AppDatabase(
          NativeDatabase.memory(
            setup: (raw) => raw.execute(_firstReleaseLists),
          ),
        );
        addTearDown(database.close);

        final lists = DriftShoppingLists(database);
        await lists.save(
          ShoppingList.opened(
            id: Id<ShoppingList>('l2'),
            name: PeriodListName(month: 1, year: 2027),
            shopId: Id<StoreLayout>('s1'),
          ),
        );

        expect(
          [
            for (final list in await lists.findAll())
              (list.id.value, list.shopId),
          ],
          [('l2', Id<StoreLayout>('s1')), ('l0', null), ('l1', null)],
        );
      },
    );

    test('hands the open list of a first-release store to the shop being '
        'walked', () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) => raw.execute(_firstReleaseWithAShop),
        ),
      );
      addTearDown(database.close);

      expect(
        [
          for (final list in await DriftShoppingLists(database).findAll())
            (list.id.value, list.shopId),
        ],
        [('l0', null), ('l1', Id<StoreLayout>('s1'))],
      );
    });

    test('takes notes on the items of a store from before notes', () async {
      final database = AppDatabase(
        NativeDatabase.memory(setup: (raw) => raw.execute(_storeBeforeNotes)),
      );
      addTearDown(database.close);
      final lists = DriftShoppingLists(database);

      final open = (await lists.findOpen()).single;
      await lists.save(open.note(Id<ShoppingItem>('i1'), 'lactose-free'));

      expect((await lists.findOpen()).single.items.single.note, 'lactose-free');
    });

    test('runs an upgrade cut short by a failing step again on the next '
        'launch', () async {
      final raw = sqlite3.openInMemory()..execute(_firstReleaseWithoutShops);
      addTearDown(raw.close);
      final failed = _openedOver(raw);
      await expectLater(
        DriftShoppingLists(failed).findAll(),
        throwsA(isA<SqliteException>()),
      );
      await failed.close();

      raw.execute(_shops);
      final database = _openedOver(raw);
      addTearDown(database.close);

      expect(
        [
          for (final list in await DriftShoppingLists(database).findAll())
            list.id.value,
        ],
        ['l0', 'l1'],
      );
    });

    test(
      'keeps each step of an upgrade done before a later one fails',
      () async {
        final raw = sqlite3.openInMemory()
          ..execute(_firstReleaseLists.replaceFirst(_itemsBeforeNotes, ''));
        addTearDown(raw.close);
        final failed = _openedOver(raw);
        await expectLater(
          DriftShoppingLists(failed).findAll(),
          throwsA(isA<SqliteException>()),
        );
        await failed.close();

        expect(raw.userVersion, 2);
      },
    );

    test('opens a store whose upgrade was cut short after adding its '
        'columns', () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) => raw.execute(_firstReleaseCutShort),
        ),
      );
      addTearDown(database.close);

      final open = (await DriftShoppingLists(database).findOpen()).single;

      expect(open.items.single.note, 'organic');
    });

    test('finds the items of a list without reading every item', () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);

      expect(await _howItemsOfAListAreFound(database), _searchedByList);
    });

    for (final (version, store) in [
      (1, _firstReleaseLists),
      (2, _storeBeforeNotes),
      (3, _storeBeforeIndex),
    ]) {
      test('finds the items of a list without reading every item, once '
          'upgraded from version $version', () async {
        final database = AppDatabase(
          NativeDatabase.memory(setup: (raw) => raw.execute(store)),
        );
        addTearDown(database.close);

        expect(await _howItemsOfAListAreFound(database), _searchedByList);
      });
    }

    test('refuses an item of a list it does not keep', () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);

      await expectLater(
        database
            .into(database.shoppingItems)
            .insert(
              ShoppingItemsCompanion.insert(
                id: 'i1',
                listId: 'nowhere',
                position: 0,
                label: 'milk',
                amount: 1,
                unit: 'piece',
                status: 'pending',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('forgets where the shops removed before kept things', () async {
      final database = AppDatabase(
        NativeDatabase.memory(setup: (raw) => raw.execute(_storeBeforeIndex)),
      );
      addTearDown(database.close);

      expect(
        [
          for (final aisle in await DriftSectionMemory(database).recallAll())
            aisle.label,
        ],
        [ItemLabel('milk')],
      );
    });
  });
}
