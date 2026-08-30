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
      final StoreLayout shop =
          await CreateShop(layouts: layouts, ids: ids)(SectionName('Lidl'));

      expect(
        shop.sections.map((StoreSection s) => s.seededFrom),
        SeededSection.values,
      );
    });

    test('seeds them in the order a supermarket is usually walked', () async {
      final StoreLayout shop =
          await CreateShop(layouts: layouts, ids: ids)(SectionName('Lidl'));

      expect(shop.sections.first.seededFrom, SeededSection.produce);
      expect(shop.sections.last.seededFrom, SeededSection.pets);
    });

    test('makes the first shop the one being walked', () async {
      await CreateShop(layouts: layouts, ids: ids)(SectionName('Lidl'));

      expect(await layouts.findActive(), isNotNull);
    });

    test('leaves the shop being walked alone when there already is one',
        () async {
      final CreateShop createShop = CreateShop(layouts: layouts, ids: ids);
      final StoreLayout first = await createShop(SectionName('Lidl'));

      await createShop(SectionName('Aldi'));

      expect((await layouts.findActive())!.id, first.id);
    });
  });

  group('MoveSection', () {
    test('moves an aisle within the shop being walked', () async {
      final StoreLayout shop =
          await CreateShop(layouts: layouts, ids: ids)(SectionName('Lidl'));
      final Id<StoreSection> frozen = shop.sections
          .firstWhere((StoreSection s) => s.seededFrom == SeededSection.frozen)
          .id;

      final StoreLayout moved =
          await MoveSection(layouts: layouts)(shop.id, frozen, to: 0);

      expect(moved.sections.first.id, frozen);
    });
  });

  group('ChooseShop', () {
    test('changes which shop is being walked', () async {
      final CreateShop createShop = CreateShop(layouts: layouts, ids: ids);
      await createShop(SectionName('Lidl'));
      final StoreLayout second = await createShop(SectionName('Aldi'));

      await ChooseShop(layouts: layouts)(second.id);

      expect((await layouts.findActive())!.id, second.id);
    });
  });
}
