import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

/// The lists as the first release stored them, before lists had a shop.
const String _firstReleaseLists = '''
CREATE TABLE shopping_lists (
  id TEXT NOT NULL PRIMARY KEY,
  status TEXT NOT NULL,
  period_month INTEGER,
  period_year INTEGER,
  custom_name TEXT
);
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
INSERT INTO shopping_lists VALUES ('l1', 'open', 12, 2026, NULL);
PRAGMA user_version = 1;
''';

void main() {
  group('AppDatabase', () {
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
          [('l2', Id<StoreLayout>('s1')), ('l1', null)],
        );
      },
    );
  });
}
