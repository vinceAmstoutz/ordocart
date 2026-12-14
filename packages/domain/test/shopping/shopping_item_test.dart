import 'package:domain/domain.dart';
import 'package:test/test.dart';

ShoppingItem _item() =>
    ShoppingItem.pending(id: Id<ShoppingItem>('i1'), label: ItemLabel('milk'));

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
      final picked = _item().pickedUp();

      expect(picked.label, ItemLabel('milk'));
      expect(picked.quantity, Quantity.single);
    });

    test('is unavailable when the shop does not have it', () {
      expect(_item().notStocked().status, ItemStatus.unavailable);
    });

    test('goes back to being pending when reconsidered', () {
      expect(_item().notStocked().reconsidered().status, ItemStatus.pending);
    });

    test('accumulates a further quantity of the same unit', () {
      final more = _item().alsoWanting(Quantity(2, MeasurementUnit.piece));

      expect(more.quantity, Quantity(3, MeasurementUnit.piece));
    });

    test('belongs to no section until one is chosen', () {
      expect(_item().sectionId, isNull);
    });

    test('remembers the section it was filed under', () {
      final filed = _item().filedUnder(Id<StoreSection>('frozen'));

      expect(filed.sectionId, Id<StoreSection>('frozen'));
    });

    test('is restored exactly as it was stored', () {
      final restored = ShoppingItem.restored(
        id: Id<ShoppingItem>('i1'),
        label: ItemLabel('milk'),
        quantity: Quantity(2, MeasurementUnit.litre),
        status: ItemStatus.unavailable,
        sectionId: Id<StoreSection>('dairy'),
      );

      expect(restored.status, ItemStatus.unavailable);
      expect(restored.sectionId, Id<StoreSection>('dairy'));
    });
  });
}
