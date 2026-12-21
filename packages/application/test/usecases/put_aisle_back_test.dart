import 'package:application/application.dart';
import 'package:application/src/usecases/aisle_finder.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryStoreLayouts layouts;
  late InMemoryShoppingLists lists;
  late InMemorySectionMemory memory;
  late StoreLayout shop;
  late StoreSection dairy;

  setUp(() async {
    layouts = InMemoryStoreLayouts();
    lists = InMemoryShoppingLists();
    memory = InMemorySectionMemory();
    shop = await CreateShop(layouts: layouts, ids: SequentialIds())(
      SectionName('Lidl'),
    );
    dairy = shop.sections.firstWhere(
      (section) => section.seededFrom == SeededSection.dairy,
    );
  });

  /// Lists milk, filed under dairy, and bread, for the shop.
  Future<void> listMilkInDairy() => lists.save(
    ShoppingList.opened(
          id: Id<ShoppingList>('l1'),
          name: PeriodListName(month: 12, year: 2026),
          shopId: shop.id,
        )
        .add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('milk'),
            label: ItemLabel('milk'),
            sectionId: dairy.id,
          ),
        )
        .add(
          ShoppingItem.pending(
            id: Id<ShoppingItem>('bread'),
            label: ItemLabel('bread'),
          ),
        ),
  );

  /// Files [itemId] under the shop's first aisle, as filing what waits for
  /// an aisle may do once dairy is gone.
  Future<void> refile(Id<ShoppingItem> itemId) async {
    final list = (await lists.findOpen()).single;
    await lists.save(list.fileUnder(itemId, shop.sections.first.id));
  }

  Future<ShoppingItem?> item(String id) async => (await lists.findOpen())
      .single
      .items
      .where((item) => item.id == Id<ShoppingItem>(id))
      .firstOrNull;

  Future<AisleRemoval> takeDairyOff() =>
      TakeAisleOff(layouts: layouts, lists: lists)(shop.id, dairy.id);

  PutAisleBack putBack() => PutAisleBack(layouts: layouts, lists: lists);

  group('TakeAisleOff', () {
    test('takes the aisle off the shop', () async {
      await takeDairyOff();

      expect((await layouts.shop(shop.id)).positionOf(dairy.id), isNull);
    });
  });

  group('PutAisleBack', () {
    test('puts the aisle back as it was, where it was', () async {
      final removal = await takeDairyOff();

      await putBack()(removal);

      final back = await layouts.shop(shop.id);
      expect(back.sections.map((section) => section.id), [
        for (final section in shop.sections) section.id,
      ]);
      expect(back.sections[shop.positionOf(dairy.id)!].name, dairy.name);
    });

    test('files again under it what was filed there', () async {
      await listMilkInDairy();
      final removal = await takeDairyOff();
      await refile(Id<ShoppingItem>('milk'));

      await putBack()(removal);

      expect((await item('milk'))?.sectionId, dairy.id);
      expect((await item('bread'))?.sectionId, isNull);
    });

    test('leaves alone what was taken off the list since', () async {
      await listMilkInDairy();
      final removal = await takeDairyOff();
      final list = (await lists.findOpen()).single;
      await lists.save(list.remove(Id<ShoppingItem>('milk')));

      await putBack()(removal);

      expect(await item('milk'), isNull);
    });

    test('finds again what was found in it', () async {
      await memory.remember(ItemLabel('milk'), dairy.id, shop.id);
      final removal = await takeDairyOff();

      await putBack()(removal);

      final aisle =
          await AisleFinder(
            memory: memory,
            catalogue: const ProductCatalogue(
              <SpokenLanguage, Map<String, SeededSection>>{},
            ),
          ).aisleOf(
            ItemLabel('milk'),
            SpokenLanguage.english,
            await layouts.shop(shop.id),
          );
      expect(aisle, dairy.id);
    });
  });
}
