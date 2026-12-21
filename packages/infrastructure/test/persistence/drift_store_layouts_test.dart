import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

StoreLayout _shop(String id) => StoreLayout(
  id: Id<StoreLayout>(id),
  name: SectionName('Corner shop'),
  sections: <StoreSection>[
    StoreSection(
      id: Id<StoreSection>('$id-frozen'),
      name: SectionName('Frozen'),
      seededFrom: SeededSection.frozen,
    ),
    StoreSection(id: Id<StoreSection>('$id-tea'), name: SectionName('Tea')),
  ],
);

void main() {
  late AppDatabase database;
  late DriftStoreLayouts layouts;

  setUp(() {
    database = AppDatabase.inMemory();
    layouts = DriftStoreLayouts(database);
  });

  tearDown(() => database.close());

  group('DriftStoreLayouts', () {
    test('keeps a shop with its aisles in walking order', () async {
      await layouts.save(_shop('s1'));

      final shop = (await layouts.findAll()).single;

      expect(shop.name, SectionName('Corner shop'));
      expect(shop.sections.map((section) => section.name.value), <String>[
        'Frozen',
        'Tea',
      ]);
      expect(shop.sections.first.seededFrom, SeededSection.frozen);
    });

    test('walks the shop it was told to activate', () async {
      await layouts.save(_shop('s1'));
      await layouts.save(_shop('s2'));

      await layouts.activate(Id<StoreLayout>('s2'));

      expect((await layouts.findActive())?.id, Id<StoreLayout>('s2'));
    });

    test('forgets a removed shop and its aisles, keeping the others', () async {
      await layouts.save(_shop('s1'));
      await layouts.save(_shop('s2'));

      await layouts.remove(Id<StoreLayout>('s1'));

      final aisles = await database.select(database.storeSections).get();
      expect((await layouts.findAll()).map((shop) => shop.id.value), <String>[
        's2',
      ]);
      expect(aisles.map((aisle) => aisle.layoutId).toSet(), <String>{'s2'});
    });

    test('forgets an aisle the shop no longer has', () async {
      await layouts.save(_shop('s1'));

      await layouts.save(
        _shop('s1').withoutSection(Id<StoreSection>('s1-frozen')),
      );

      final shop = (await layouts.findAll()).single;
      expect(shop.sections.map((section) => section.name.value), <String>[
        'Tea',
      ]);
    });

    test('keeps walking a shop after its aisles are rearranged', () async {
      await layouts.save(_shop('s1'));
      await layouts.activate(Id<StoreLayout>('s1'));

      await layouts.save(
        _shop('s1').moveSection(Id<StoreSection>('s1-tea'), to: 0),
      );

      final active = await layouts.findActive();
      expect(active?.sections.first.name, SectionName('Tea'));
    });

    test('forgets where a removed shop kept things, not where the others '
        'do', () async {
      final memory = DriftSectionMemory(database);
      await layouts.save(_shop('s1'));
      await layouts.save(_shop('s2'));
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('s1-frozen'),
        Id<StoreLayout>('s1'),
      );
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('s2-frozen'),
        Id<StoreLayout>('s2'),
      );

      await layouts.remove(Id<StoreLayout>('s1'));

      expect(
        [for (final aisle in await memory.recallAll()) aisle.layoutId],
        [Id<StoreLayout>('s2')],
      );
    });

    test('reads an aisle seeded from a kind it does not know as one the '
        'shopper made', () async {
      await layouts.save(_shop('s1'));
      await database.customStatement(
        "UPDATE store_sections SET seeded_from = 'pet food'",
      );

      final shop = (await layouts.findAll()).single;

      expect(shop.sections.first.name, SectionName('Frozen'));
      expect(shop.sections.first.seededFrom, isNull);
    });
  });
}
