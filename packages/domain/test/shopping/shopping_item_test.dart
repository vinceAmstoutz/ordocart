import 'package:domain/domain.dart';
import 'package:test/test.dart';

ShoppingItem _item() => ShoppingItem.pending(
      id: Id<ShoppingItem>('i1'),
      label: ItemLabel('milk'),
    );

void main() {
  group('ShoppingItem', () {
    test('starts out still to be found', () {
      expect(_item().status, ItemStatus.pending);
    });

    test('starts out at a single piece when no quantity is given', () {
      expect(_item().quantity, Quantity.single);
    });

    test('is in the basket once picked up', () {
      expect(_item().pickedUp().status, ItemStatus.inBasket);
    });

    test('keeps its label and quantity when picked up', () {
      final ShoppingItem picked = _item().pickedUp();

      expect(picked.label, ItemLabel('milk'));
      expect(picked.quantity, Quantity.single);
    });
  });
}
