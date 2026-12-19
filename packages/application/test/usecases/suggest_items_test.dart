import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late SuggestItems suggest;

  setUp(() {
    lists = InMemoryShoppingLists();
    suggest = SuggestItems(lists: lists);
  });

  /// Stores a finished trip, numbered [n], on which [bought] went in the
  /// basket.
  Future<void> givenATripThatBought(int n, List<String> bought) async {
    var list = ShoppingList.opened(
      id: Id<ShoppingList>('past$n'),
      name: PeriodListName(month: n, year: 2026),
    );
    for (final (index, label) in bought.indexed) {
      final id = Id<ShoppingItem>('past$n-$index');
      list = list
          .add(ShoppingItem.pending(id: id, label: ItemLabel(label)))
          .pickUp(id);
    }
    await lists.save(list.close().list);
  }

  group('suggested items', () {
    test('are what past trips bought', () async {
      await givenATripThatBought(1, ['milk']);

      expect(await suggest(null), <ItemLabel>[ItemLabel('milk')]);
    });

    test('come most bought first', () async {
      await givenATripThatBought(1, ['milk']);
      await givenATripThatBought(2, ['bread']);
      await givenATripThatBought(3, ['bread']);

      expect(await suggest(null), <ItemLabel>[
        ItemLabel('bread'),
        ItemLabel('milk'),
      ]);
    });

    test('leave out what is already on the list', () async {
      await givenATripThatBought(1, ['milk', 'bread']);
      final open =
          ShoppingList.opened(
            id: Id<ShoppingList>('now'),
            name: PeriodListName(month: 12, year: 2026),
          ).add(
            ShoppingItem.pending(
              id: Id<ShoppingItem>('i'),
              label: ItemLabel('milk'),
            ),
          );
      await lists.save(open);

      expect(await suggest(open), <ItemLabel>[ItemLabel('bread')]);
    });

    test('count an item as one whatever its capitals', () async {
      await givenATripThatBought(1, ['bread']);
      await givenATripThatBought(2, ['Milk']);
      await givenATripThatBought(3, ['milk']);

      expect(
        (await suggest(null)).map((label) => label.value.toLowerCase()),
        <String>['milk', 'bread'],
      );
    });

    test('are few enough to take in at a glance', () async {
      await givenATripThatBought(1, [for (var i = 0; i < 9; i++) 'item $i']);

      expect(await suggest(null), hasLength(8));
    });

    test("leave out what another shop's list holds", () async {
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('elsewhere'),
          name: PeriodListName(month: 12, year: 2026),
          shopId: Id<StoreLayout>('market'),
        ).add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('i'),
            label: ItemLabel('bread'),
          ),
        ),
      );

      expect(await suggest(null), isEmpty);
    });

    test('name each item once, however often it was bought', () async {
      await givenATripThatBought(1, ['milk']);
      await givenATripThatBought(2, ['milk']);

      expect(await suggest(null), <ItemLabel>[ItemLabel('milk')]);
    });
  });
}
