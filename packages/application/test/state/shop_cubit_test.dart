import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryStoreLayouts layouts;

  setUp(() => layouts = InMemoryStoreLayouts());

  ShopCubit shops() => ShopCubit(
    layouts: layouts,
    lists: InMemoryShoppingLists(),
    ids: SequentialIds(),
  );

  group('ShopCubit', () {
    blocTest<ShopCubit, ShopState>(
      'walks a newly created shop',
      build: shops,
      act: (cubit) => cubit.create(SectionName('Lidl')),
      expect: () => <Matcher>[
        isA<ShopState>()
            .having(
              (state) => state.active?.name,
              'active',
              SectionName('Lidl'),
            )
            .having((state) => state.shops, 'shops', hasLength(1)),
      ],
    );

    blocTest<ShopCubit, ShopState>(
      'moves an aisle to where it falls in the walk',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Lidl'));
        final frozen = cubit.state.active!.sections.firstWhere(
          (section) => section.seededFrom == SeededSection.frozen,
        );
        await cubit.move(frozen.id, to: 0);
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<ShopState>().having(
          (state) => state.active?.sections.first.seededFrom,
          'first aisle',
          SeededSection.frozen,
        ),
      ],
    );

    blocTest<ShopCubit, ShopState>(
      'walks the shop the shopper picked',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Lidl'));
        await cubit.create(SectionName('Aldi'));
        await cubit.choose(
          cubit.state.shops
              .firstWhere((shop) => shop.name == SectionName('Aldi'))
              .id,
        );
      },
      skip: 2,
      expect: () => <Matcher>[
        isA<ShopState>().having(
          (state) => state.active?.name,
          'active',
          SectionName('Aldi'),
        ),
      ],
    );

    blocTest<ShopCubit, ShopState>(
      'walks an aisle the shopper adds last',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Lidl'));
        await cubit.addAisle(SectionName('Organic'));
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<ShopState>().having(
          (state) => state.active?.sections.last.name,
          'last aisle',
          SectionName('Organic'),
        ),
      ],
    );

    test('keeps both of two aisles added at once', () async {
      final cubit = shops();
      await cubit.create(SectionName('Lidl'));

      await Future.wait([
        cubit.addAisle(SectionName('Organic')),
        cubit.addAisle(SectionName('Bio')),
      ]);

      final names = (await layouts.findActive())!.sections.map((s) => s.name);
      expect(names, containsAll([SectionName('Organic'), SectionName('Bio')]));
    });

    test('keeps an aisle added while the shop is renamed', () async {
      final cubit = shops();
      await cubit.create(SectionName('Corner market'));

      await Future.wait([
        cubit.addAisle(SectionName('Organic')),
        cubit.rename(SectionName('Lidl')),
      ]);

      final shop = (await layouts.findActive())!;
      expect(shop.name, SectionName('Lidl'));
      expect(
        shop.sections.map((s) => s.name),
        contains(SectionName('Organic')),
      );
    });

    test('copies an aisle added just before the shop is duplicated', () async {
      final cubit = shops();
      await cubit.create(SectionName('Corner market'));

      await Future.wait([
        cubit.addAisle(SectionName('Organic')),
        cubit.duplicate(SectionName('Lidl')),
      ]);

      final copy = (await layouts.findActive())!;
      expect(copy.name, SectionName('Lidl'));
      expect(
        copy.sections.map((s) => s.name),
        contains(SectionName('Organic')),
      );
    });

    test('does not bring back a shop deleted as an aisle is added', () async {
      final cubit = shops();
      await cubit.create(SectionName('Corner market'));

      await Future.wait([
        cubit.delete(),
        cubit.addAisle(SectionName('Organic')),
      ]);

      expect(await layouts.findAll(), isEmpty);
    });

    blocTest<ShopCubit, ShopState>(
      'renames the shop being walked',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Corner market'));
        await cubit.rename(SectionName('Lidl'));
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<ShopState>().having(
          (state) => state.active?.name,
          'name',
          SectionName('Lidl'),
        ),
      ],
    );

    blocTest<ShopCubit, ShopState>(
      'walks a copy of the shop being walked',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Corner market'));
        await cubit.duplicate(SectionName('Lidl'));
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<ShopState>()
            .having((state) => state.active?.name, 'name', SectionName('Lidl'))
            .having((state) => state.shops, 'shops', hasLength(2)),
      ],
    );

    blocTest<ShopCubit, ShopState>(
      'forgets the shop being walked',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Corner market'));
        await cubit.delete();
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<ShopState>()
            .having((state) => state.active, 'active', isNull)
            .having((state) => state.shops, 'shops', isEmpty),
      ],
    );

    blocTest<ShopCubit, ShopState>(
      'stops walking an aisle the shop does not have',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Lidl'));
        final pets = cubit.state.active!.sections.firstWhere(
          (section) => section.seededFrom == SeededSection.pets,
        );
        await cubit.removeAisle(pets.id);
      },
      skip: 1,
      expect: () => <Matcher>[
        isA<ShopState>().having(
          (state) => state.active?.sections.map((s) => s.seededFrom),
          'aisles',
          isNot(contains(SeededSection.pets)),
        ),
      ],
    );

    blocTest<ShopCubit, ShopState>(
      'brings back a usual aisle the shopper removed',
      build: shops,
      act: (cubit) async {
        await cubit.create(SectionName('Lidl'));
        final pets = cubit.state.active!.sections.firstWhere(
          (section) => section.seededFrom == SeededSection.pets,
        );
        await cubit.removeAisle(pets.id);
        await cubit.restoreAisle(SeededSection.pets);
      },
      skip: 2,
      expect: () => <Matcher>[
        isA<ShopState>().having(
          (state) => state.active?.sections.last.seededFrom,
          'last aisle',
          SeededSection.pets,
        ),
      ],
    );

    test('puts back an aisle the shopper took off, where it was', () async {
      final cubit = shops();
      addTearDown(cubit.close);
      await cubit.create(SectionName('Lidl'));
      final before = cubit.state.active!.sections;
      final dairy = before.firstWhere(
        (section) => section.seededFrom == SeededSection.dairy,
      );
      final removal = await cubit.removeAisle(dairy.id);

      await cubit.putAisleBack(removal);

      expect(
        cubit.state.active!.sections.map((section) => section.id),
        before.map((section) => section.id),
      );
    });

    test('brings back a usual aisle once when tapped twice', () async {
      final cubit = shops();
      addTearDown(cubit.close);
      await cubit.create(SectionName('Lidl'));
      final pets = cubit.state.active!.sections.firstWhere(
        (section) => section.seededFrom == SeededSection.pets,
      );
      await cubit.removeAisle(pets.id);

      await (
        cubit.restoreAisle(SeededSection.pets),
        cubit.restoreAisle(SeededSection.pets),
      ).wait;

      expect(
        cubit.state.active!.sections.where(
          (section) => section.seededFrom == SeededSection.pets,
        ),
        hasLength(1),
      );
    });
  });
}
