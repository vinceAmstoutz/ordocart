import 'package:domain/domain.dart';
import 'package:test/test.dart';

ShoppingList _openList() => ShoppingList.opened(
  id: Id<ShoppingList>('l1'),
  name: PeriodListName(month: 8, year: 2026),
);

ShoppingItem _item(
  String id,
  String label, {
  Quantity quantity = Quantity.single,
}) => ShoppingItem.pending(
  id: Id<ShoppingItem>(id),
  label: ItemLabel(label),
  quantity: quantity,
);

void main() {
  group('ShoppingList', () {
    test('opens with nothing on it', () {
      expect(_openList().items, isEmpty);
    });

    test('opens ready to be shopped', () {
      expect(_openList().status, ListStatus.open);
    });

    test('puts an added item on the list', () {
      final list = _openList().add(_item('i1', 'milk'));

      expect(list.items.single.label, ItemLabel('milk'));
    });

    test(
      'accumulates an item already on the list rather than repeating it',
      () {
        final list = _openList()
            .add(
              _item('i1', 'milk', quantity: Quantity(1, MeasurementUnit.litre)),
            )
            .add(
              _item('i2', 'milk', quantity: Quantity(2, MeasurementUnit.litre)),
            );

        expect(list.items, hasLength(1));
        expect(list.items.single.quantity, Quantity(3, MeasurementUnit.litre));
      },
    );

    test('lists again an item already in the basket', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .pickUp(Id<ShoppingItem>('i1'))
          .add(_item('i2', 'milk'));

      expect(list.items.map((item) => item.status), <ItemStatus>[
        ItemStatus.inBasket,
        ItemStatus.pending,
      ]);
    });

    test('keeps a note on one of its items', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .note(Id<ShoppingItem>('i1'), 'lactose-free');

      expect(list.items.single.note, 'lactose-free');
    });

    test('lists again an item the shop lacked', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .markNotStocked(Id<ShoppingItem>('i1'))
          .add(_item('i2', 'milk'));

      expect(list.items.map((item) => item.status), <ItemStatus>[
        ItemStatus.unavailable,
        ItemStatus.pending,
      ]);
    });

    test('accumulates an item whatever its capitals', () {
      final list = _openList()
          .add(_item('i1', 'Milk'))
          .add(_item('i2', 'MILK'));

      expect(list.items, hasLength(1));
    });

    test('keeps the same label measured differently as its own line', () {
      final list = _openList()
          .add(
            _item('i1', 'milk', quantity: Quantity(1, MeasurementUnit.litre)),
          )
          .add(
            _item('i2', 'milk', quantity: Quantity(500, MeasurementUnit.gram)),
          );

      expect(list.items, hasLength(2));
    });

    test('takes an item off the list when it was a mistake', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .add(_item('i2', 'bread'))
          .remove(Id<ShoppingItem>('i1'));

      expect(list.items.single.label, ItemLabel('bread'));
    });

    test('puts a removed item back where it was', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .add(_item('i2', 'bread'))
          .putBack(_item('i3', 'eggs'), at: 1);

      expect(list.items.map((item) => item.label), <ItemLabel>[
        ItemLabel('milk'),
        ItemLabel('eggs'),
        ItemLabel('bread'),
      ]);
    });

    test('puts a removed item back last when the list has shrunk since', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .putBack(_item('i2', 'eggs'), at: 3);

      expect(list.items.last.label, ItemLabel('eggs'));
    });

    test('puts an item in the basket', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .pickUp(Id<ShoppingItem>('i1'));

      expect(list.items.single.status, ItemStatus.inBasket);
    });

    test('flags an item the shop did not stock', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .markNotStocked(Id<ShoppingItem>('i1'));

      expect(list.items.single.status, ItemStatus.unavailable);
    });

    test('puts a found item back among those still to find', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .pickUp(Id<ShoppingItem>('i1'))
          .reconsider(Id<ShoppingItem>('i1'));

      expect(list.items.single.status, ItemStatus.pending);
    });

    test('files an item under a section of the shop', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .fileUnder(Id<ShoppingItem>('i1'), Id<StoreSection>('dairy'));

      expect(list.items.single.sectionId, Id<StoreSection>('dairy'));
    });

    test('corrects what an item is, how many and where it is found', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .correct(
            Id<ShoppingItem>('i1'),
            label: ItemLabel('oat milk'),
            quantity: Quantity(2, MeasurementUnit.litre),
            sectionId: Id<StoreSection>('drinks'),
          );

      expect(list.items.single.label, ItemLabel('oat milk'));
      expect(list.items.single.quantity, Quantity(2, MeasurementUnit.litre));
      expect(list.items.single.sectionId, Id<StoreSection>('drinks'));
    });

    test('takes the name the shopper gives it', () {
      final list = _openList().renamed(CustomListName('Party'));

      expect(list.name, CustomListName('Party'));
    });

    test('moves to a shop, keeping what it holds', () {
      final list = _openList()
          .add(_item('i1', 'milk'))
          .walkedIn(Id<StoreLayout>('s1'));

      expect(list.shopId, Id<StoreLayout>('s1'));
      expect(list.items.single.label, ItemLabel('milk'));
    });

    test('leaves its shop, keeping its name, state and items', () {
      final walked = _openList()
          .renamed(CustomListName('Party'))
          .add(_item('i1', 'milk'))
          .walkedIn(Id<StoreLayout>('s1'));

      final list = walked.close().list.withoutShop();

      expect(list.shopId, isNull);
      expect(list.id, walked.id);
      expect(list.name, CustomListName('Party'));
      expect(list.status, ListStatus.closed);
      expect(list.items.single.label, ItemLabel('milk'));
    });

    test('stays tied to the shop it was opened for', () {
      final list = ShoppingList.opened(
        id: Id<ShoppingList>('l1'),
        name: PeriodListName(month: 12, year: 2026),
        shopId: Id<StoreLayout>('s1'),
      ).add(_item('i1', 'milk'));

      expect(list.shopId, Id<StoreLayout>('s1'));
    });

    test('refuses to act on an item it does not have', () {
      expect(
        () => _openList().pickUp(Id<ShoppingItem>('missing')),
        throwsA(isA<ItemNotOnList>()),
      );
    });

    test('refuses a new item once it has been closed', () {
      final closed = _openList().close().list;

      expect(
        () => closed.add(_item('i1', 'milk')),
        throwsA(isA<ListAlreadyClosed>()),
      );
    });

    test('is closed after closing', () {
      expect(_openList().close().list.status, ListStatus.closed);
    });

    test('hands back what the shop did not stock when closing', () {
      final closure = _openList()
          .add(_item('i1', 'milk'))
          .add(_item('i2', 'capers'))
          .pickUp(Id<ShoppingItem>('i1'))
          .markNotStocked(Id<ShoppingItem>('i2'))
          .close();

      expect(closure.notStocked.map((i) => i.label), <ItemLabel>[
        ItemLabel('capers'),
      ]);
    });

    test('hands back nothing when everything was found', () {
      final closure = _openList()
          .add(_item('i1', 'milk'))
          .pickUp(Id<ShoppingItem>('i1'))
          .close();

      expect(closure.notStocked, isEmpty);
    });

    test('is restored exactly as it was stored', () {
      final restored = ShoppingList.restored(
        id: Id<ShoppingList>('l1'),
        name: PeriodListName(month: 8, year: 2026),
        status: ListStatus.closed,
        items: <ShoppingItem>[_item('i1', 'milk')],
      );

      expect(restored.status, ListStatus.closed);
      expect(restored.items.single.id, Id<ShoppingItem>('i1'));
    });
  });
}
