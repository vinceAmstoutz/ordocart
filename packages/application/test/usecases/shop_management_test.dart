import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryStoreLayouts layouts;
  late SequentialIds ids;

  setUp(() {
    layouts = InMemoryStoreLayouts();
    ids = SequentialIds();
  });

  group('CreateShop', () {
    test('seeds a new shop with the usual aisles', () async {
      final shop = await CreateShop(layouts: layouts, ids: ids)(
        SectionName('Lidl'),
      );

      expect(shop.sections.map((s) => s.seededFrom), SeededSection.values);
    });

    test('seeds them in the order a supermarket is usually walked', () async {
      final shop = await CreateShop(layouts: layouts, ids: ids)(
        SectionName('Lidl'),
      );

      expect(shop.sections.first.seededFrom, SeededSection.produce);
      expect(shop.sections.last.seededFrom, SeededSection.pets);
    });

    test('makes the first shop the one being walked', () async {
      await CreateShop(layouts: layouts, ids: ids)(SectionName('Lidl'));

      expect(await layouts.findActive(), isNotNull);
    });

    test(
      'leaves the shop being walked alone when there already is one',
      () async {
        final createShop = CreateShop(layouts: layouts, ids: ids);
        final first = await createShop(SectionName('Lidl'));

        await createShop(SectionName('Aldi'));

        expect((await layouts.findActive())!.id, first.id);
      },
    );
  });

  group('MoveSection', () {
    test('moves an aisle within the shop being walked', () async {
      final shop = await CreateShop(layouts: layouts, ids: ids)(
        SectionName('Lidl'),
      );
      final frozen = shop.sections
          .firstWhere((s) => s.seededFrom == SeededSection.frozen)
          .id;

      final moved = await MoveSection(layouts: layouts)(shop.id, frozen, to: 0);

      expect(moved.sections.first.id, frozen);
    });

    test('refuses to move an aisle in a shop that does not exist', () async {
      expect(
        () => MoveSection(layouts: layouts)(
          Id<StoreLayout>('nowhere'),
          Id<StoreSection>('frozen'),
          to: 0,
        ),
        throwsA(isA<NoSuchShop>()),
      );
    });
  });

  group('RenameShop', () {
    test('gives a shop another name', () async {
      final shop = await CreateShop(layouts: layouts, ids: ids)(
        SectionName('Corner market'),
      );

      await RenameShop(layouts: layouts)(shop.id, SectionName('Lidl'));

      expect((await layouts.findAll()).single.name, SectionName('Lidl'));
    });
  });

  group('DuplicateShop', () {
    late StoreLayout original;

    setUp(() async {
      original = await CreateShop(layouts: layouts, ids: ids)(
        SectionName('Corner market'),
      );
      await RemoveSection(layouts: layouts)(
        original.id,
        original.sections.first.id,
      );
    });

    test('walks a copy with the same aisles in the same order', () async {
      await DuplicateShop(layouts: layouts, ids: ids)(
        original.id,
        SectionName('Lidl'),
      );

      final copy = (await layouts.findActive())!;
      final kept = (await layouts.shop(original.id)).sections;
      expect(copy.name, SectionName('Lidl'));
      expect(copy.sections.map((s) => s.name), kept.map((s) => s.name));
      expect(
        copy.sections.map((s) => s.seededFrom),
        kept.map((s) => s.seededFrom),
      );
    });

    test('gives the copy aisles of its own', () async {
      await DuplicateShop(layouts: layouts, ids: ids)(
        original.id,
        SectionName('Lidl'),
      );

      final copy = (await layouts.findActive())!;
      final kept = (await layouts.shop(original.id)).sections;
      expect(copy.id, isNot(original.id));
      expect(
        copy.sections
            .map((s) => s.id)
            .toSet()
            .intersection(kept.map((s) => s.id).toSet()),
        isEmpty,
      );
    });
  });

  group('DeleteShop', () {
    test('forgets the shop and keeps the others', () async {
      final create = CreateShop(layouts: layouts, ids: ids);
      final gone = await create(SectionName('Corner market'));
      final kept = await create(SectionName('Lidl'));

      await DeleteShop(layouts: layouts, lists: InMemoryShoppingLists())(
        gone.id,
      );

      expect((await layouts.findAll()).map((s) => s.id), [kept.id]);
    });

    test('walks a shop that is left when the walked one goes', () async {
      final create = CreateShop(layouts: layouts, ids: ids);
      final gone = await create(SectionName('Corner market'));
      final kept = await create(SectionName('Lidl'));

      await DeleteShop(layouts: layouts, lists: InMemoryShoppingLists())(
        gone.id,
      );

      expect((await layouts.findActive())?.id, kept.id);
    });

    test('keeps walking its shop when another one goes', () async {
      final create = CreateShop(layouts: layouts, ids: ids);
      await create(SectionName('Corner market'));
      final walked = await create(SectionName('Lidl'));
      final gone = await create(SectionName('Aldi'));
      await layouts.activate(walked.id);

      await DeleteShop(layouts: layouts, lists: InMemoryShoppingLists())(
        gone.id,
      );

      expect((await layouts.findActive())?.id, walked.id);
    });

    test('keeps its lists, tied to no shop', () async {
      final lists = InMemoryShoppingLists();
      final gone = await CreateShop(layouts: layouts, ids: ids)(
        SectionName('Corner market'),
      );
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('weekly'),
          name: CustomListName('Weekly'),
          shopId: gone.id,
        ),
      );

      await DeleteShop(layouts: layouts, lists: lists)(gone.id);

      expect((await lists.findAll()).single.shopId, isNull);
    });

    test('puts its open list on that of the shop walked next', () async {
      final lists = InMemoryShoppingLists();
      final create = CreateShop(layouts: layouts, ids: ids);
      final gone = await create(SectionName('Corner market'));
      final kept = await create(SectionName('Lidl'));
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('lidl'),
          name: CustomListName('Lidl'),
          shopId: kept.id,
        ).add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('milk'),
            label: ItemLabel('milk'),
          ),
        ),
      );
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('corner'),
          name: CustomListName('Corner'),
          shopId: gone.id,
        ).add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('bread'),
            label: ItemLabel('bread'),
          ),
        ),
      );

      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('last week'),
          name: CustomListName('Last week'),
          shopId: gone.id,
        ).close().list,
      );

      await DeleteShop(layouts: layouts, lists: lists)(gone.id);

      final open = await lists.findOpen();
      expect(open.map((list) => list.id), [Id<ShoppingList>('lidl')]);
      final past = (await lists.findAll()).firstWhere(
        (list) => list.status == ListStatus.closed,
      );
      expect(past.shopId, isNull);
      expect(open.single.items.map((item) => item.label.value), [
        'milk',
        'bread',
      ]);
    });

    test('leaves the list of the shop walked next as it was', () async {
      final lists = InMemoryShoppingLists();
      final create = CreateShop(layouts: layouts, ids: ids);
      final gone = await create(SectionName('Corner market'));
      final kept = await create(SectionName('Lidl'));
      final lidl = ShoppingList.opened(
        id: Id<ShoppingList>('lidl'),
        name: CustomListName('Lidl'),
        shopId: kept.id,
      );
      await lists.save(lidl);

      await DeleteShop(layouts: layouts, lists: lists)(gone.id);

      expect(await lists.findAll(), [lidl]);
    });
  });

  group('ChooseShop', () {
    test('changes which shop is being walked', () async {
      final createShop = CreateShop(layouts: layouts, ids: ids);
      await createShop(SectionName('Lidl'));
      final second = await createShop(SectionName('Aldi'));

      await ChooseShop(layouts: layouts)(second.id);

      expect((await layouts.findActive())!.id, second.id);
    });
  });
}
