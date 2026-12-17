import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late WalkTheList walkTheList;

  setUp(() async {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    walkTheList = WalkTheList(lists: lists, layouts: layouts);

    await lists.save(
      ShoppingList.opened(
            id: Id<ShoppingList>('l1'),
            name: PeriodListName(month: 8, year: 2026),
          )
          .add(
            ShoppingItem.pending(
              id: Id<ShoppingItem>('i1'),
              label: ItemLabel('peas'),
            ).filedUnder(Id<StoreSection>('frozen')),
          )
          .add(
            ShoppingItem.pending(
              id: Id<ShoppingItem>('i2'),
              label: ItemLabel('apples'),
            ).filedUnder(Id<StoreSection>('produce')),
          ),
    );
  });

  List<String> labelsOf(List<ShoppingItem> items) =>
      items.map((item) => item.label.value).toList();

  group('WalkTheList', () {
    test('orders the list by the shop being walked', () async {
      final shop = StoreLayout(
        id: Id<StoreLayout>('shop'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          StoreSection(
            id: Id<StoreSection>('produce'),
            name: SectionName('produce'),
          ),
          StoreSection(
            id: Id<StoreSection>('frozen'),
            name: SectionName('frozen'),
          ),
        ],
      );
      await layouts.save(shop);
      await layouts.activate(shop.id);
      final thoughtOf = (await lists.findOpen()).single;
      await lists.save(
        ShoppingList.restored(
          id: Id<ShoppingList>('l2'),
          name: thoughtOf.name,
          status: ListStatus.open,
          items: thoughtOf.items,
          shopId: shop.id,
        ),
      );

      expect(labelsOf(await walkTheList()), <String>['apples', 'peas']);
    });

    test(
      'keeps the order things were thought of when no shop is chosen',
      () async {
        expect(labelsOf(await walkTheList()), <String>['peas', 'apples']);
      },
    );

    test('has nothing to walk when no list is open', () async {
      final empty = WalkTheList(
        lists: InMemoryShoppingLists(),
        layouts: layouts,
      );

      expect(await empty(), isEmpty);
    });
  });
}
