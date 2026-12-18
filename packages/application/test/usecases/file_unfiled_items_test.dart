import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late FileUnfiledItems fileUnfiled;

  final shop = StoreLayout(
    id: Id<StoreLayout>('shop'),
    name: SectionName('Corner shop'),
    sections: <StoreSection>[
      StoreSection(
        id: Id<StoreSection>('dairy'),
        name: SectionName('Dairy'),
        seededFrom: SeededSection.dairy,
      ),
      StoreSection(id: Id<StoreSection>('bakery'), name: SectionName('Bread')),
    ],
  );

  ShoppingItem item(String id, String label, {String? section}) =>
      ShoppingItem.pending(
        id: Id<ShoppingItem>(id),
        label: ItemLabel(label),
        sectionId: section == null ? null : Id<StoreSection>(section),
      );

  Future<void> shopping(List<ShoppingItem> items) => lists.save(
    items.fold(
      ShoppingList.opened(
        id: Id<ShoppingList>('l1'),
        name: PeriodListName(month: 8, year: 2026),
        shopId: shop.id,
      ),
      (list, next) => list.add(next),
    ),
  );

  Future<List<Id<StoreSection>?>> sections() async => [
    for (final filed in (await lists.findOpen()).single.items) filed.sectionId,
  ];

  setUp(() async {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    fileUnfiled = FileUnfiledItems(
      lists: lists,
      layouts: layouts,
      memory: InMemorySectionMemory(),
      catalogue: const ProductCatalogue(
        <SpokenLanguage, Map<String, SeededSection>>{
          SpokenLanguage.english: <String, SeededSection>{
            'milk': SeededSection.dairy,
            'cheese': SeededSection.dairy,
          },
        },
      ),
    );
    await layouts.save(shop);
    await layouts.activate(shop.id);
  });

  group('FileUnfiledItems', () {
    test('files an item under the aisle the shop now has for it', () async {
      await shopping([item('i1', 'milk')]);

      await fileUnfiled(SpokenLanguage.english);

      expect(await sections(), [Id<StoreSection>('dairy')]);
    });

    test('leaves what the shopper filed where they filed it', () async {
      await shopping([item('i1', 'cheese', section: 'bakery')]);

      await fileUnfiled(SpokenLanguage.english);

      expect(await sections(), [Id<StoreSection>('bakery')]);
    });

    test('leaves unfiled what the shop has no aisle for', () async {
      await shopping([item('i1', 'candles')]);

      await fileUnfiled(SpokenLanguage.english);

      expect(await sections(), [null]);
    });

    test('changes nothing while no list is being shopped', () async {
      await fileUnfiled(SpokenLanguage.english);

      expect(await lists.findOpen(), isEmpty);
    });

    test('changes nothing while no shop is being walked', () async {
      layouts = InMemoryStoreLayouts();
      fileUnfiled = FileUnfiledItems(
        lists: lists,
        layouts: layouts,
        memory: InMemorySectionMemory(),
        catalogue: const ProductCatalogue(
          <SpokenLanguage, Map<String, SeededSection>>{},
        ),
      );
      await lists.save(
        ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 8, year: 2026),
        ).add(item('i1', 'milk')),
      );

      await fileUnfiled(SpokenLanguage.english);

      expect(await sections(), [null]);
    });
  });
}
