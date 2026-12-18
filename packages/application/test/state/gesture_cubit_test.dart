import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryGestureSettings settings;

  setUp(() => settings = InMemoryGestureSettings());

  group('GestureCubit', () {
    blocTest<GestureCubit, SwipeSide>(
      'reads the side the shopper picked before',
      setUp: () => settings.deleteOn(SwipeSide.right),
      build: () => GestureCubit(settings: settings),
      act: (cubit) => cubit.load(),
      expect: () => [SwipeSide.right],
    );

    blocTest<GestureCubit, SwipeSide>(
      'deletes on the side picked, and remembers it',
      build: () => GestureCubit(settings: settings),
      act: (cubit) => cubit.deleteOn(SwipeSide.right),
      expect: () => [SwipeSide.right],
      verify: (_) async => expect(await settings.deleteSide(), SwipeSide.right),
    );
  });
}
