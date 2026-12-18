import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late InMemorySectionMemory memory;
  late AddSpokenItems addSpokenItems;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    memory = InMemorySectionMemory();
    addSpokenItems = AddSpokenItems(
      lists: lists,
      layouts: layouts,
      memory: memory,
      clock: FixedClock(DateTime(2026, 8, 30)),
      ids: SequentialIds(),
      catalogue: const ProductCatalogue(
        <SpokenLanguage, Map<String, SeededSection>>{
          SpokenLanguage.english: <String, SeededSection>{
            'eggs': SeededSection.dairy,
            'bread': SeededSection.bakery,
          },
        },
      ),
    );
  });

  Utterance said(String text) =>
      Utterance(text: text, language: SpokenLanguage.english);

  group('AddSpokenItems', () {
    test('opens no list when nothing was said', () async {
      await addSpokenItems(said('   '));

      expect(await lists.findOpen(), isEmpty);
    });

    test(
      'opens a list named for the month when none is being shopped',
      () async {
        await addSpokenItems(said('milk'));

        final open = (await lists.findOpen()).single;

        expect(open.name, PeriodListName(month: 8, year: 2026));
      },
    );

    test('lists each product it knows said in a row on its own line', () async {
      await addSpokenItems(said('eggs bread'));

      expect((await lists.findOpen()).single.items, hasLength(2));
    });

    test('puts what was said on that list', () async {
      await addSpokenItems(said('milk'));

      final open = (await lists.findOpen()).single;

      expect(open.items.single.label, ItemLabel('milk'));
    });

    test(
      'adds to the list already being shopped rather than opening another',
      () async {
        await addSpokenItems(said('milk'));
        await addSpokenItems(said('bread'));

        expect(await lists.findAll(), hasLength(1));
        expect((await lists.findOpen()).single.items, hasLength(2));
      },
    );

    test('files a new item under the section it was last found in', () async {
      final layout = StoreLayout(
        id: Id<StoreLayout>('shop'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          StoreSection(
            id: Id<StoreSection>('dairy'),
            name: SectionName('dairy'),
          ),
        ],
      );
      await layouts.save(layout);
      await layouts.activate(layout.id);
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('dairy'),
        layout.id,
      );

      await addSpokenItems(said('milk'));

      expect(
        (await lists.findOpen()).single.items.single.sectionId,
        Id<StoreSection>('dairy'),
      );
    });

    test('hands the list kept before any shop to the first shop', () async {
      await addSpokenItems(said('milk'));
      final shop = StoreLayout(
        id: Id<StoreLayout>('shop'),
        name: SectionName('Corner shop'),
        sections: const <StoreSection>[],
      );
      await layouts.save(shop);
      await layouts.activate(shop.id);

      await addSpokenItems(said('bread'));

      final open = (await lists.findOpen()).single;
      expect(open.shopId, shop.id);
      expect(open.items, hasLength(2));
    });

    test(
      'files under its usual aisle what was last found in an aisle gone since',
      () async {
        final layout = StoreLayout(
          id: Id<StoreLayout>('shop'),
          name: SectionName('Corner shop'),
          sections: <StoreSection>[
            StoreSection(
              id: Id<StoreSection>('fridge'),
              name: SectionName('Fridge'),
              seededFrom: SeededSection.dairy,
            ),
          ],
        );
        await layouts.save(layout);
        await layouts.activate(layout.id);
        await memory.remember(
          ItemLabel('eggs'),
          Id<StoreSection>('gone'),
          layout.id,
        );

        await addSpokenItems(said('eggs'));

        expect(
          (await lists.findOpen()).single.items.single.sectionId,
          Id<StoreSection>('fridge'),
        );
      },
    );

    test('files a common product under its usual aisle in the shop', () async {
      final layout = StoreLayout(
        id: Id<StoreLayout>('shop'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          StoreSection(
            id: Id<StoreSection>('fridge'),
            name: SectionName('Fridge'),
            seededFrom: SeededSection.dairy,
          ),
        ],
      );
      await layouts.save(layout);
      await layouts.activate(layout.id);

      await addSpokenItems(said('eggs'));

      expect(
        (await lists.findOpen()).single.items.single.sectionId,
        Id<StoreSection>('fridge'),
      );
    });

    test(
      'does not guess an aisle the shopper named for an unknown product',
      () async {
        final layout = StoreLayout(
          id: Id<StoreLayout>('shop'),
          name: SectionName('Corner shop'),
          sections: <StoreSection>[
            StoreSection(
              id: Id<StoreSection>('organic'),
              name: SectionName('Organic corner'),
            ),
          ],
        );
        await layouts.save(layout);
        await layouts.activate(layout.id);

        await addSpokenItems(said('kumquats'));

        expect((await lists.findOpen()).single.items.single.sectionId, isNull);
      },
    );

    test(
      'leaves an item unfiled when nothing is remembered about it',
      () async {
        await addSpokenItems(said('kumquats'));

        expect((await lists.findOpen()).single.items.single.sectionId, isNull);
      },
    );
  });
}
