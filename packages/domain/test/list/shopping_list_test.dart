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
}) =>
    ShoppingItem.pending(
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
      final ShoppingList list = _openList().add(_item('i1', 'milk'));

      expect(list.items.single.label, ItemLabel('milk'));
    });
  });
}
