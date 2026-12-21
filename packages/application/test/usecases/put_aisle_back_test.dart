import 'package:application/application.dart';
import 'package:application/src/usecases/aisle_finder.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryStoreLayouts layouts;
  late InMemorySectionMemory memory;
  late StoreLayout shop;
  late StoreSection dairy;

  setUp(() async {
    layouts = InMemoryStoreLayouts();
    memory = InMemorySectionMemory();
    shop = await CreateShop(layouts: layouts, ids: SequentialIds())(
      SectionName('Lidl'),
    );
    dairy = shop.sections.firstWhere(
      (section) => section.seededFrom == SeededSection.dairy,
    );
  });

  Future<AisleRemoval> takeDairyOff() =>
      TakeAisleOff(layouts: layouts)(shop.id, dairy.id);

  PutAisleBack putBack() => PutAisleBack(layouts: layouts);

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
