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
  });
}
