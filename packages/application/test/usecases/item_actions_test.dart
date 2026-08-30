import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;

  setUp(() => lists = InMemoryShoppingLists());

  Future<ShoppingList> givenAnOpenListWith(String label) async {
    final ShoppingList list = ShoppingList.opened(
      id: Id<ShoppingList>('l1'),
      name: PeriodListName(month: 8, year: 2026),
    ).add(
      ShoppingItem.pending(
        id: Id<ShoppingItem>('i1'),
        label: ItemLabel(label),
      ),
    );
    await lists.save(list);
    return list;
  }

  group('item actions', () {
    test('refuse to act when no list is being shopped', () async {
      expect(
        () => PickUpItem(lists: lists)(Id<ShoppingItem>('i1')),
        throwsA(isA<NoListBeingShopped>()),
      );
    });
  });
}
