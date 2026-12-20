import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late CorrectItem correctItem;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    correctItem = CorrectItem(
      lists: lists,
      layouts: layouts,
      ids: SequentialIds(),
      memory: InMemorySectionMemory(),
      catalogue: const ProductCatalogue(
        <SpokenLanguage, Map<String, SeededSection>>{
          SpokenLanguage.english: <String, SeededSection>{
            'milk': SeededSection.dairy,
            'bread': SeededSection.bakery,
          },
        },
      ),
    );
  });

  Future<ShoppingList> givenAnOpenListWith(String label) async {
    final list =
        ShoppingList.opened(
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

    test('put an item in the basket', () async {
      await givenAnOpenListWith('milk');

      await PickUpItem(lists: lists)(Id<ShoppingItem>('i1'));

      expect(
        (await lists.findOpen()).single.items.single.status,
        ItemStatus.inBasket,
      );
    });

    test('keep a note on an item', () async {
      await givenAnOpenListWith('milk');

      await NoteItem(lists: lists)(Id<ShoppingItem>('i1'), 'lactose-free');

      expect(
        (await lists.findOpen()).single.items.single.note,
        'lactose-free',
      );
    });

    test('take a mistaken item off the list', () async {
      await givenAnOpenListWith('milk');

      await RemoveItem(lists: lists)(Id<ShoppingItem>('i1'));

      expect((await lists.findOpen()).single.items, isEmpty);
    });

    test('put a removed item back on the list', () async {
      await givenAnOpenListWith('milk');
      final removal = await RemoveItem(lists: lists)(Id<ShoppingItem>('i1'));

      await PutItemBack(lists: lists)(removal);

      expect(
        (await lists.findOpen()).single.items.single.label,
        ItemLabel('milk'),
      );
    });

    test('put nothing back once the trip it was on is over', () async {
      await givenAnOpenListWith('milk');
      final removal = await RemoveItem(lists: lists)(Id<ShoppingItem>('i1'));
      await lists.save((await lists.findOpen()).single.close().list);

      await PutItemBack(lists: lists)(removal);

      expect((await lists.findAll()).single.items, isEmpty);
    });

    test('flag an item the shop did not stock', () async {
      await givenAnOpenListWith('capers');

      await MarkItemNotStocked(lists: lists)(Id<ShoppingItem>('i1'));

      expect(
        (await lists.findOpen()).single.items.single.status,
        ItemStatus.unavailable,
      );
    });

    test('put a flagged item back among those still to find', () async {
      await givenAnOpenListWith('capers');
      await MarkItemNotStocked(lists: lists)(Id<ShoppingItem>('i1'));

      await ReconsiderItem(lists: lists)(Id<ShoppingItem>('i1'));

      expect(
        (await lists.findOpen()).single.items.single.status,
        ItemStatus.pending,
      );
    });
  });

  group('CorrectItem', () {
    test('refuses to correct when no list is being shopped', () async {
      expect(
        () => correctItem(
          Id<ShoppingItem>('i1'),
          const Utterance(text: 'oat milk', language: SpokenLanguage.english),
        ),
        throwsA(isA<NoListBeingShopped>()),
      );
    });

    test(
      'keeps the item as it was when the correction names nothing',
      () async {
        await givenAnOpenListWith('milk');

        await correctItem(
          Id<ShoppingItem>('i1'),
          const Utterance(text: 'please', language: SpokenLanguage.english),
        );

        expect(
          (await lists.findOpen()).single.items.single.label,
          ItemLabel('milk'),
        );
      },
    );

    test('lists each other product the edit names on its own line', () async {
      await givenAnOpenListWith('eggs');

      await correctItem(
        Id<ShoppingItem>('i1'),
        const Utterance(text: 'milk bread', language: SpokenLanguage.english),
      );

      expect(
        (await lists.findOpen()).single.items.map((item) => item.label),
        <ItemLabel>[ItemLabel('milk'), ItemLabel('bread')],
      );
    });

    test('files the item in the aisle of what it now is', () async {
      final shop = StoreLayout(
        id: Id<StoreLayout>('shop'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          StoreSection(
            id: Id<StoreSection>('fridge'),
            name: SectionName('Fridge'),
            seededFrom: SeededSection.dairy,
          ),
          StoreSection(
            id: Id<StoreSection>('oven'),
            name: SectionName('Oven'),
            seededFrom: SeededSection.bakery,
          ),
        ],
      );
      await layouts.save(shop);
      await layouts.activate(shop.id);
      await lists.save(
        (await givenAnOpenListWith('milk'))
            .fileUnder(Id<ShoppingItem>('i1'), Id<StoreSection>('fridge')),
      );

      await correctItem(
        Id<ShoppingItem>('i1'),
        const Utterance(text: 'bread', language: SpokenLanguage.english),
      );

      expect(
        (await lists.findOpen()).single.items.single.sectionId,
        Id<StoreSection>('oven'),
      );
    });
  });

  group('RenameList', () {
    test('refuses to rename when no list is being shopped', () async {
      expect(
        () => RenameList(lists: lists, layouts: InMemoryStoreLayouts())(
          CustomListName('Party'),
        ),
        throwsA(isA<NoListBeingShopped>()),
      );
    });
  });

  group('MoveItemToShop', () {
    Future<void> moveToBakery() =>
        MoveItemToShop(
          lists: lists,
          layouts: layouts,
          memory: InMemorySectionMemory(),
          catalogue: const ProductCatalogue(
            <SpokenLanguage, Map<String, SeededSection>>{
              SpokenLanguage.english: <String, SeededSection>{
                'bread': SeededSection.bakery,
              },
            },
          ),
          clock: FixedClock(DateTime(2026, 8, 3)),
          ids: SequentialIds(),
        )(
          Id<ShoppingItem>('i1'),
          Id<StoreLayout>('bakery'),
          SpokenLanguage.english,
        );

    test("files the item in the other shop's usual aisle for it", () async {
      await layouts.save(
        StoreLayout(
          id: Id<StoreLayout>('bakery'),
          name: SectionName('Bakery'),
          sections: <StoreSection>[
            StoreSection(
              id: Id<StoreSection>('oven'),
              name: SectionName('Oven'),
              seededFrom: SeededSection.bakery,
            ),
          ],
        ),
      );
      await lists.save(
        (await givenAnOpenListWith('bread')).fileUnder(
          Id<ShoppingItem>('i1'),
          Id<StoreSection>('corner shop shelf'),
        ),
      );

      await moveToBakery();

      expect(
        [
          for (final list in await lists.findOpen())
            for (final item in list.items) item.sectionId,
        ],
        [Id<StoreSection>('oven')],
      );
    });

    test('joins the list the other shop already has', () async {
      await givenAnOpenListWith('bread');
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('bakery list'),
          name: PeriodListName(month: 8, year: 2026),
          shopId: Id<StoreLayout>('bakery'),
        ),
      );

      await moveToBakery();

      expect([
        for (final list in await lists.findOpen())
          (list.id.value, list.items.length),
      ], unorderedEquals([('l1', 0), ('bakery list', 1)]));
    });

    test('keeps the item where it was when the move fails', () async {
      await givenAnOpenListWith('bread');
      lists.unwritable = Id<ShoppingList>('id-1');

      await expectLater(moveToBakery(), throwsStateError);

      expect(
        [
          for (final list in await lists.findOpen())
            (list.id.value, list.items.length),
        ],
        [('l1', 1)],
      );
    });
  });
}
