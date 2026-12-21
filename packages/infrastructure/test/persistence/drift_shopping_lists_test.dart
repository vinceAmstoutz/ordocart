import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

/// An open list holding two litres of milk, in the basket.
final ShoppingList _milkInBasket =
    ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 12, year: 2026),
        )
        .add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('i1'),
            label: ItemLabel('milk'),
            quantity: Quantity(2, MeasurementUnit.litre),
          ),
        )
        .pickUp(Id<ShoppingItem>('i1'));

ShoppingList _list(String id) => ShoppingList.opened(
  id: Id<ShoppingList>(id),
  name: PeriodListName(month: 12, year: 2026),
);

void main() {
  late AppDatabase database;
  late DriftShoppingLists lists;

  setUp(() {
    database = AppDatabase.inMemory();
    lists = DriftShoppingLists(database);
  });

  tearDown(() => database.close());

  group('DriftShoppingLists', () {
    test('finds no open list when nothing was saved', () async {
      expect(await lists.findOpen(), isEmpty);
    });

    test('finds the open list it saved', () async {
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 12, year: 2026),
        ),
      );

      final found = (await lists.findOpen()).single;

      expect(found.id, Id<ShoppingList>('l1'));
      expect(found.name, PeriodListName(month: 12, year: 2026));
    });

    test('keeps the shop a list is walked in', () async {
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 12, year: 2026),
          shopId: Id<StoreLayout>('s1'),
        ),
      );

      expect((await lists.findAll()).single.shopId, Id<StoreLayout>('s1'));
    });

    test('finds the open list of every shop', () async {
      for (final shop in ['s1', 's2']) {
        await lists.save(
          ShoppingList.opened(
            id: Id<ShoppingList>('list of $shop'),
            name: PeriodListName(month: 12, year: 2026),
            shopId: Id<StoreLayout>(shop),
          ),
        );
      }

      expect([
        for (final list in await lists.findOpen()) list.shopId,
      ], unorderedEquals([Id<StoreLayout>('s1'), Id<StoreLayout>('s2')]));
    });

    test('keeps the name the shopper typed', () async {
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: CustomListName('party food'),
        ),
      );

      expect(
        (await lists.findOpen()).single.name,
        CustomListName('party food'),
      );
    });

    test('keeps the items on a list, in order and as they stand', () async {
      final list =
          ShoppingList.opened(
                id: Id<ShoppingList>('l1'),
                name: PeriodListName(month: 12, year: 2026),
              )
              .add(
                ShoppingItem.pending(
                  id: Id<ShoppingItem>('i1'),
                  label: ItemLabel('milk'),
                  quantity: Quantity(2, MeasurementUnit.litre),
                  sectionId: Id<StoreSection>('dairy'),
                ),
              )
              .add(
                ShoppingItem.pending(
                  id: Id<ShoppingItem>('i2'),
                  label: ItemLabel('bread'),
                ),
              )
              .pickUp(Id<ShoppingItem>('i2'));
      await lists.save(list);

      final items = (await lists.findOpen()).single.items;

      expect(items.map((item) => item.label.value), <String>['milk', 'bread']);
      expect(items.first.quantity, Quantity(2, MeasurementUnit.litre));
      expect(items.first.sectionId, Id<StoreSection>('dairy'));
      expect(items.last.status, ItemStatus.inBasket);
    });

    test('reads the items of an open list in their order', () async {
      await lists.save(
        _list('l1')
            .add(
              ShoppingItem.pending(
                id: Id<ShoppingItem>('i1'),
                label: ItemLabel('milk'),
              ),
            )
            .add(
              ShoppingItem.pending(
                id: Id<ShoppingItem>('i2'),
                label: ItemLabel('bread'),
              ),
            ),
      );
      // Rows are stored in any order; only their position says which is first.
      await database.customStatement(
        'UPDATE shopping_items SET position = 1 - position',
      );

      expect(
        [for (final item in (await lists.findOpen()).single.items) item.label],
        [ItemLabel('bread'), ItemLabel('milk')],
      );
    });

    test('keeps the note on an item', () async {
      await lists.save(
        _list('l1')
            .add(
              ShoppingItem.pending(
                id: Id<ShoppingItem>('i1'),
                label: ItemLabel('milk'),
              ),
            )
            .note(Id<ShoppingItem>('i1'), 'lactose-free'),
      );

      expect((await lists.findOpen()).single.items.single.note, 'lactose-free');
    });

    test('forgets an item taken off the list', () async {
      final list = _list('l1').add(
        ShoppingItem.pending(
          id: Id<ShoppingItem>('i1'),
          label: ItemLabel('milk'),
        ),
      );
      await lists.save(list);

      await lists.save(list.remove(Id<ShoppingItem>('i1')));

      expect((await lists.findOpen()).single.items, isEmpty);
    });

    test('moves an item from one list to another in one write', () async {
      final milk = ShoppingItem.pending(
        id: Id<ShoppingItem>('i1'),
        label: ItemLabel('milk'),
      );
      final from = _list('l1').add(milk);
      await lists.save(from);

      await lists.saveAll([from.remove(milk.id), _list('l2').add(milk)]);

      expect(
        {
          for (final list in await lists.findOpen())
            list.id.value: list.items.length,
        },
        {'l1': 0, 'l2': 1},
      );
    });

    test('stores none of the lists when one cannot be stored', () async {
      final milk = ShoppingItem.pending(
        id: Id<ShoppingItem>('i1'),
        label: ItemLabel('milk'),
      );
      await lists.save(_list('l1').add(milk));

      // The milk is still on l1, so l2 cannot hold it too.
      await expectLater(
        lists.saveAll([_list('l3'), _list('l2').add(milk)]),
        throwsA(anything),
      );

      expect(
        [for (final list in await lists.findOpen()) list.id.value],
        ['l1'],
      );
    });

    test('deletes the discarded list with its items', () async {
      final milk = ShoppingItem.pending(
        id: Id<ShoppingItem>('i1'),
        label: ItemLabel('milk'),
      );
      await lists.save(_list('l1').close().list);
      await lists.save(_list('l2').add(milk));

      await lists.discard(
        Id<ShoppingList>('l2'),
        keeping: _list('l1').add(milk),
      );

      final kept = (await lists.findAll()).single;
      expect(kept.id.value, 'l1');
      expect(kept.status, ListStatus.open);
      expect(kept.items.single.label, ItemLabel('milk'));
    });

    test('deletes a list with its items, keeping none', () async {
      final milk = ShoppingItem.pending(
        id: Id<ShoppingItem>('i1'),
        label: ItemLabel('milk'),
      );
      await lists.save(_list('l1').add(milk));

      await lists.discard(Id<ShoppingList>('l1'));

      expect(await lists.findAll(), isEmpty);
      // The milk went with its list: another list can now hold it.
      await lists.save(_list('l2').add(milk));
      expect((await lists.findAll()).single.items.single.id, milk.id);
    });

    test('discards nothing when the kept list cannot be stored', () async {
      final milk = ShoppingItem.pending(
        id: Id<ShoppingItem>('i1'),
        label: ItemLabel('milk'),
      );
      await lists.save(_list('l2'));
      await lists.save(_list('l3').add(milk));

      // The milk is still on l3, so l1 cannot hold it too.
      await expectLater(
        lists.discard(Id<ShoppingList>('l2'), keeping: _list('l1').add(milk)),
        throwsA(anything),
      );

      expect(
        [for (final list in await lists.findAll()) list.id.value]..sort(),
        ['l2', 'l3'],
      );
    });

    test('lists every list, newest first', () async {
      await lists.save(_list('older').close().list);
      await lists.save(_list('newer'));
      await lists.save(_list('older').close().list);

      expect((await lists.findAll()).map((list) => list.id.value), <String>[
        'newer',
        'older',
      ]);
    });

    test('lists every list with its own items', () async {
      await lists.save(
        _list('l1').add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('i1'),
            label: ItemLabel('milk'),
          ),
        ),
      );

      expect(
        (await lists.findAll()).single.items.single.label,
        ItemLabel('milk'),
      );
    });

    test('lists every list with its items in their order', () async {
      await lists.save(
        _list('l1')
            .add(
              ShoppingItem.pending(
                id: Id<ShoppingItem>('i1'),
                label: ItemLabel('milk'),
              ),
            )
            .add(
              ShoppingItem.pending(
                id: Id<ShoppingItem>('i2'),
                label: ItemLabel('bread'),
              ),
            ),
      );
      // Rows are stored in any order; only their position says which is first.
      await database.customStatement(
        'UPDATE shopping_items SET position = 1 - position',
      );

      expect(
        [for (final item in (await lists.findAll()).single.items) item.label],
        [ItemLabel('bread'), ItemLabel('milk')],
      );
    });

    test('reads an item in a state it does not know as still to find, '
        'and the rest of the store as it stands', () async {
      await lists.save(_milkInBasket);
      await database.customStatement(
        "UPDATE shopping_items SET status = 'misplaced'",
      );

      final item = (await lists.findAll()).single.items.single;

      expect(item.status, ItemStatus.pending);
      expect(item.quantity, Quantity(2, MeasurementUnit.litre));
    });

    test('reads an amount in a unit it does not know as a count, and the '
        'rest of the store as it stands', () async {
      await lists.save(_milkInBasket);
      await database.customStatement(
        "UPDATE shopping_items SET unit = 'gallon'",
      );

      final item = (await lists.findAll()).single.items.single;

      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
      expect(item.status, ItemStatus.inBasket);
    });

    test('reads a list in a state it does not know as finished, with its '
        'items', () async {
      await lists.save(_milkInBasket);
      await database.customStatement(
        "UPDATE shopping_lists SET status = 'archived'",
      );

      final list = (await lists.findAll()).single;

      expect(list.status, ListStatus.closed);
      expect(list.items.single.label, ItemLabel('milk'));
    });

    test('reads an amount too large to be a number, kept by an older app, '
        'as one', () async {
      await lists.save(_milkInBasket);
      await database.customStatement(
        'UPDATE shopping_items SET amount = 1e999',
      );

      final item = (await lists.findAll()).single.items.single;

      expect(item.quantity, Quantity(1, MeasurementUnit.litre));
      expect(item.label, ItemLabel('milk'));
    });
  });
}
