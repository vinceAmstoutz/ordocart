import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
  });

  ShoppingTripCubit trip() => ShoppingTripCubit(lists: lists, layouts: layouts);

  group('ShoppingTripCubit', () {
    blocTest<ShoppingTripCubit, TripState>(
      'shows that no list is being shopped yet',
      build: trip,
      act: (cubit) => cubit.load(),
      expect: () => <Matcher>[
        isA<TripState>()
            .having((state) => state.list, 'list', isNull)
            .having((state) => state.isLoading, 'isLoading', isFalse),
      ],
    );
  });
}
