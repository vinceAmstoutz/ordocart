import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late InMemorySectionMemory memory;
  late FileItemUnderSection fileItem;

  final StoreLayout shop = StoreLayout(
    id: Id<StoreLayout>('shop'),
    name: SectionName('Corner shop'),
    sections: <StoreSection>[
      StoreSection(id: Id<StoreSection>('dairy'), name: SectionName('dairy')),
    ],
  );

  setUp(() async {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    memory = InMemorySectionMemory();
    fileItem = FileItemUnderSection(
      lists: lists,
      layouts: layouts,
      memory: memory,
    );

    await layouts.save(shop);
    await layouts.activate(shop.id);
    await lists.save(
      ShoppingList.opened(
        id: Id<ShoppingList>('l1'),
        name: PeriodListName(month: 8, year: 2026),
      ).add(
        ShoppingItem.pending(
          id: Id<ShoppingItem>('i1'),
          label: ItemLabel('milk'),
        ),
      ),
    );
  });

  group('FileItemUnderSection', () {
    test('files the item under the chosen section', () async {
      await fileItem(Id<ShoppingItem>('i1'), Id<StoreSection>('dairy'));

      expect(
        (await lists.findOpen())!.items.single.sectionId,
        Id<StoreSection>('dairy'),
      );
    });

    test('remembers the choice for the next time it is said', () async {
      await fileItem(Id<ShoppingItem>('i1'), Id<StoreSection>('dairy'));

      expect(
        await memory.recall(ItemLabel('milk'), shop.id),
        Id<StoreSection>('dairy'),
      );
    });
  });
}
