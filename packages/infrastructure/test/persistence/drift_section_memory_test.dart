import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  late AppDatabase database;
  late DriftSectionMemory memory;

  setUp(() {
    database = AppDatabase.inMemory();
    memory = DriftSectionMemory(database);
  });

  tearDown(() => database.close());

  group('DriftSectionMemory', () {
    test('recalls the aisle a thing was filed under', () async {
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('dairy'),
        Id<StoreLayout>('s1'),
      );

      expect(
        await memory.recall(ItemLabel('milk'), Id<StoreLayout>('s1')),
        Id<StoreSection>('dairy'),
      );
    });

    test('recalls the aisle of a thing written with another case', () async {
      await memory.remember(
        ItemLabel('Lessive Skip'),
        Id<StoreSection>('household'),
        Id<StoreLayout>('s1'),
      );

      expect(
        await memory.recall(ItemLabel('LESSIVE skip'), Id<StoreLayout>('s1')),
        Id<StoreSection>('household'),
      );
    });

    test('recalls nothing for a shop it was not filed in', () async {
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('dairy'),
        Id<StoreLayout>('s1'),
      );

      expect(
        await memory.recall(ItemLabel('milk'), Id<StoreLayout>('s2')),
        isNull,
      );
    });

    test('recalls the latest aisle when a thing moved', () async {
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('dairy'),
        Id<StoreLayout>('s1'),
      );
      await memory.remember(
        ItemLabel('milk'),
        Id<StoreSection>('fridge'),
        Id<StoreLayout>('s1'),
      );

      expect(
        await memory.recall(ItemLabel('milk'), Id<StoreLayout>('s1')),
        Id<StoreSection>('fridge'),
      );
    });

    test('recalls every aisle it remembers, in every shop', () async {
      await memory.remember(
        ItemLabel('Milk'),
        Id<StoreSection>('dairy'),
        Id<StoreLayout>('s1'),
      );
      await memory.remember(
        ItemLabel('bread'),
        Id<StoreSection>('bakery'),
        Id<StoreLayout>('s2'),
      );

      final all = await memory.recallAll();

      expect([
        for (final aisle in all)
          [
            aisle.label.value,
            aisle.sectionId.value,
            aisle.layoutId.value,
          ].join(' '),
      ], unorderedEquals(['milk dairy s1', 'bread bakery s2']));
    });
  });
}
