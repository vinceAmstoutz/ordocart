import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late InMemorySectionMemory memory;
  late KeptFile file;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    memory = InMemorySectionMemory();
    file = KeptFile();
  });

  ShoppingList listNumbered(int n) => ShoppingList.opened(
    id: Id<ShoppingList>('list$n'),
    name: PeriodListName(month: n, year: 2026),
  );

  StoreLayout shopCalled(String name) => StoreLayout(
    id: Id<StoreLayout>(name),
    name: SectionName(name),
    sections: const <StoreSection>[],
  );

  group('ExportEverything', () {
    ExportEverything exporter() => ExportEverything(
      lists: lists,
      layouts: layouts,
      memory: memory,
      file: file,
    );

    test('saves every list and every shop to the file', () async {
      await lists.save(listNumbered(1));
      await layouts.save(shopCalled('Market'));

      await exporter()();

      expect(file.saved!.lists.single.id, Id<ShoppingList>('list1'));
      expect(file.saved!.shops.single.id, Id<StoreLayout>('Market'));
    });

    test('saves where each shop keeps what it was taught', () async {
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('dairy'),
        Id<StoreLayout>('Market'),
      );

      await exporter()();

      final aisle = file.saved!.aisles.single;
      expect(aisle.label, ItemLabel('milk'));
      expect(aisle.sectionId, Id<StoreSection>('dairy'));
      expect(aisle.layoutId, Id<StoreLayout>('Market'));
    });
  });

  group('ImportEverything', () {
    ImportEverything importer() => ImportEverything(
      lists: lists,
      layouts: layouts,
      file: file,
      memory: memory,
      transaction: InMemoryTransaction(lists, layouts, memory),
      ids: SequentialIds(),
    );

    test('adds the lists and shops of the file', () async {
      file.picked = Snapshot(
        lists: [listNumbered(1)],
        shops: [shopCalled('Market')],
      );

      final imported = await importer()();

      expect(imported, (lists: 1, shops: 1));
      expect((await lists.findAll()).single.id, Id<ShoppingList>('list1'));
      expect((await layouts.findAll()).single.id, Id<StoreLayout>('Market'));
    });

    test('adds nothing when the shopper picks no file', () async {
      expect(await importer()(), isNull);
    });

    test('leaves alone the lists and shops already on the phone', () async {
      await lists.save(listNumbered(1).renamed(CustomListName('Mine')));
      await layouts.save(shopCalled('Market'));
      file.picked = Snapshot(
        lists: [listNumbered(1), listNumbered(2)],
        shops: [shopCalled('Market'), shopCalled('Bakery')],
      );

      final imported = await importer()();

      expect(imported, (lists: 1, shops: 1));
      final mine = (await lists.findAll()).firstWhere(
        (list) => list.id == Id<ShoppingList>('list1'),
      );
      expect(mine.name, isA<CustomListName>());
    });

    test('keeps the list being shopped when the file has another', () async {
      await lists.save(listNumbered(1));
      file.picked = Snapshot(lists: [listNumbered(2)], shops: const []);

      await importer()();

      expect((await lists.findOpen()).single.id, Id<ShoppingList>('list1'));
      expect(await lists.findAll(), hasLength(2));
    });

    test('brings a list still being shopped in after finished ones', () async {
      file.picked = Snapshot(
        lists: [listNumbered(1).close().list, listNumbered(2)],
        shops: const [],
      );

      await importer()();

      expect((await lists.findOpen()).single.id, Id<ShoppingList>('list2'));
    });

    test('adds nothing when part of the file cannot be stored', () async {
      file.picked = Snapshot(
        lists: [listNumbered(1)],
        shops: [shopCalled('Market')],
      );
      lists.unwritable = Id<ShoppingList>('list1');

      await expectLater(importer().call, throwsStateError);

      expect(await layouts.findAll(), isEmpty);
    });

    test('walks a shop of the file when the phone walks none', () async {
      file.picked = Snapshot(lists: const [], shops: [shopCalled('Market')]);

      await importer()();

      expect((await layouts.findActive())?.id, Id<StoreLayout>('Market'));
    });

    test('keeps walking the shop the phone walks', () async {
      await layouts.save(shopCalled('Bakery'));
      await layouts.activate(Id<StoreLayout>('Bakery'));
      file.picked = Snapshot(lists: const [], shops: [shopCalled('Market')]);

      await importer()();

      expect((await layouts.findActive())?.id, Id<StoreLayout>('Bakery'));
    });

    test('gives a fresh identity to an item already on the phone', () async {
      // Moved to another shop's list since the last import, an item keeps
      // its identity: the file has it on a list the phone does not.
      final milk = ShoppingItem.pending(
        id: Id<ShoppingItem>('milk'),
        label: ItemLabel('milk'),
      );
      await lists.save(listNumbered(1).add(milk));
      file.picked = Snapshot(
        lists: [listNumbered(2).walkedIn(Id<StoreLayout>('Bakery')).add(milk)],
        shops: const [],
      );

      await importer()();

      final moved = (await lists.findAll()).firstWhere(
        (list) => list.id == Id<ShoppingList>('list2'),
      );
      expect(moved.items.single.id, Id<ShoppingItem>('id-1'));
      expect(moved.items.single.label, milk.label);
    });

    test('keeps the identity of an item new to the phone', () async {
      final milk = ShoppingItem.pending(
        id: Id<ShoppingItem>('milk'),
        label: ItemLabel('milk'),
      );
      file.picked = Snapshot(
        lists: [listNumbered(1).add(milk)],
        shops: const [],
      );

      await importer()();

      expect((await lists.findAll()).single.items.single.id, milk.id);
    });

    test('keeps the lists of the file newest first', () async {
      file.picked = Snapshot(
        lists: [listNumbered(2).close().list, listNumbered(1).close().list],
        shops: const [],
      );

      await importer()();

      expect((await lists.findAll()).map((list) => list.id), [
        Id<ShoppingList>('list2'),
        Id<ShoppingList>('list1'),
      ]);
    });

    test('remembers where the shops of the file keep things', () async {
      file.picked = Snapshot(
        lists: const [],
        shops: const [],
        aisles: [
          RememberedAisle(
            label: ItemLabel('milk'),
            sectionId: Id<StoreSection>('dairy'),
            layoutId: Id<StoreLayout>('Market'),
          ),
        ],
      );

      await importer()();

      expect(
        await memory.recall(ItemLabel('milk'), Id<StoreLayout>('Market')),
        Id<StoreSection>('dairy'),
      );
    });

    test('keeps where the phone remembers a thing to be', () async {
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('fridge'),
        Id<StoreLayout>('Market'),
      );
      file.picked = Snapshot(
        lists: const [],
        shops: const [],
        aisles: [
          RememberedAisle(
            label: ItemLabel('milk'),
            sectionId: Id<StoreSection>('dairy'),
            layoutId: Id<StoreLayout>('Market'),
          ),
        ],
      );

      await importer()();

      expect(
        await memory.recall(ItemLabel('milk'), Id<StoreLayout>('Market')),
        Id<StoreSection>('fridge'),
      );
    });
  });
}
