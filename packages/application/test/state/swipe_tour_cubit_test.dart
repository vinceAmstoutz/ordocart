import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryGestureSettings settings;

  setUp(() => settings = InMemoryGestureSettings());

  group('SwipeTourCubit', () {
    blocTest<SwipeTourCubit, bool>(
      'is due on the first start',
      build: () => SwipeTourCubit(settings: settings),
      act: (cubit) => cubit.load(),
      expect: () => [true],
    );

    blocTest<SwipeTourCubit, bool>(
      'is not due once seen',
      setUp: () => settings.sawSwipeTour(),
      build: () => SwipeTourCubit(settings: settings),
      act: (cubit) => cubit.load(),
      expect: () => [false],
    );

    blocTest<SwipeTourCubit, bool>(
      'records the tour as seen',
      build: () => SwipeTourCubit(settings: settings),
      act: (cubit) async {
        await cubit.load();
        await cubit.seen();
      },
      expect: () => [true, false],
      verify: (_) async => expect(await settings.hasSeenSwipeTour(), isTrue),
    );
  });
}
