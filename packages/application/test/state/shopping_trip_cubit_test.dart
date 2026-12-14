import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryShoppingLists lists;
  late InMemoryStoreLayouts layouts;
  late ScriptedSpeech speech;

  setUp(() {
    lists = InMemoryShoppingLists();
    layouts = InMemoryStoreLayouts();
    speech = ScriptedSpeech();
  });

  ShoppingTripCubit trip() => ShoppingTripCubit(
    lists: lists,
    layouts: layouts,
    memory: InMemorySectionMemory(),
    clock: FixedClock(DateTime(2026, 12, 14)),
    ids: SequentialIds(),
    speech: speech,
  );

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

    blocTest<ShoppingTripCubit, TripState>(
      'puts what the shopper said on the list',
      build: trip,
      setUp: () => speech.heard = 'milk and bread',
      act: (cubit) => cubit.listen(SpokenLanguage.english),
      expect: () => <Matcher>[
        isA<TripState>().having(
          (state) => state.isListening,
          'listening',
          isTrue,
        ),
        isA<TripState>().having(
          (state) => state.items.map((item) => item.label.value),
          'items',
          <String>['milk', 'bread'],
        ),
      ],
    );

    blocTest<ShoppingTripCubit, TripState>(
      'stops listening without a list when nothing was heard',
      build: trip,
      act: (cubit) => cubit.listen(SpokenLanguage.english),
      skip: 1,
      expect: () => <Matcher>[
        isA<TripState>()
            .having((state) => state.isListening, 'listening', isFalse)
            .having((state) => state.list, 'list', isNull),
      ],
    );
  });
}
