import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late InMemorySectionMemory memory;
  late ShopAgain again;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    memory = InMemorySectionMemory();
    again = ShopAgain(
      lists: lists,
      layouts: layouts,
      memory: memory,
      catalogue: const ProductCatalogue(
        <SpokenLanguage, Map<String, SeededSection>>{},
      ),
      clock: FixedClock(DateTime(2026, 8, 30)),
      ids: SequentialIds(),
    );
  });

  Future<ShoppingList> shopAgain(ShoppingList past) =>
      again(past, SpokenLanguage.english);

  /// A trip finished with [quantity] milk in the basket, found in [aisle] of
  /// [shop], with [note] jotted down about it.
  ShoppingList pastTrip({
    Id<StoreLayout>? shop,
    Id<StoreSection>? aisle,
    Quantity quantity = Quantity.single,
    String note = '',
  }) {
    final milk = Id<ShoppingItem>('milk');
    var past = ShoppingList.opened(
      id: Id<ShoppingList>('past'),
      name: PeriodListName(month: 7, year: 2026),
      shopId: shop,
    );
    past = past.add(
      ShoppingItem.pending(
        id: milk,
        label: ItemLabel('milk'),
        quantity: quantity,
        sectionId: aisle,
      ),
    );
    return past.note(milk, note).pickUp(milk).close().list;
  }

  /// Walks into a shop called [name], with [aisles] mapped.
  Future<Id<StoreLayout>> walkInto(
    String name, {
    List<String> aisles = const [],
  }) async {
    final shop = StoreLayout(
      id: Id<StoreLayout>(name),
      name: SectionName(name),
      sections: [
        for (final aisle in aisles)
          StoreSection(id: Id<StoreSection>(aisle), name: SectionName(aisle)),
      ],
    );
    await layouts.save(shop);
    await layouts.activate(shop.id);
    return shop.id;
  }

  group('ShopAgain', () {
    test(
      'puts what a past list held back on the list, still to find',
      () async {
        final list = await shopAgain(pastTrip());

        expect(list.status, ListStatus.open);
        expect(list.items.single.label, ItemLabel('milk'));
        expect(list.items.single.status, ItemStatus.pending);
        expect((await lists.findOpen()).single.items, list.items);
      },
    );

    test('keeps how much was bought', () async {
      final twoLitres = Quantity(2, MeasurementUnit.litre);

      final list = await shopAgain(pastTrip(quantity: twoLitres));

      expect(list.items.single.quantity, twoLitres);
    });

    test('keeps the note jotted down about an item', () async {
      final list = await shopAgain(pastTrip(note: 'lactose-free'));

      expect(list.items.single.note, 'lactose-free');
    });

    test('keeps the aisle an item was found in, in the same shop', () async {
      final shop = await walkInto('Corner shop');
      final dairy = Id<StoreSection>('dairy');

      final list = await shopAgain(pastTrip(shop: shop, aisle: dairy));

      expect(list.items.single.sectionId, dairy);
    });

    test('leaves unfiled what was found in another shop', () async {
      await walkInto('Corner shop');

      final list = await shopAgain(
        pastTrip(
          shop: Id<StoreLayout>('Market'),
          aisle: Id<StoreSection>('dairy'),
        ),
      );

      expect(list.items.single.sectionId, isNull);
    });

    test(
      'files what was found in another shop where this one keeps it',
      () async {
        final shop = await walkInto('Corner shop', aisles: ['fridge']);
        await memory.remember(
          ItemLabel('milk'),
          Id<StoreSection>('fridge'),
          shop,
        );

        final list = await shopAgain(
          pastTrip(
            shop: Id<StoreLayout>('Market'),
            aisle: Id<StoreSection>('dairy'),
          ),
        );

        expect(list.items.single.sectionId, Id<StoreSection>('fridge'));
      },
    );
  });
}
