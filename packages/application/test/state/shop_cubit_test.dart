import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryStoreLayouts layouts;

  setUp(() => layouts = InMemoryStoreLayouts());

  ShopCubit shops() => ShopCubit(layouts: layouts, ids: SequentialIds());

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
  });
}
