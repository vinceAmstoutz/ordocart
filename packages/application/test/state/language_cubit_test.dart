import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryLanguageSettings settings;

  setUp(() => settings = InMemoryLanguageSettings());

  group('LanguageCubit', () {
    blocTest<LanguageCubit, SpokenLocale?>(
      'starts in the language of the device',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) =>
          cubit.start(deviceLanguageCode: 'de', deviceCountryCode: 'DE'),
      expect: () => <SpokenLocale>[SpokenLocale.germanGermany],
    );

    blocTest<LanguageCubit, SpokenLocale?>(
      'starts in the regional variant of the device',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) =>
          cubit.start(deviceLanguageCode: 'en', deviceCountryCode: 'GB'),
      expect: () => <SpokenLocale>[SpokenLocale.englishUk],
    );

    blocTest<LanguageCubit, SpokenLocale?>(
      'switches to the language the shopper chose, and keeps it',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) => cubit.choose(SpokenLocale.spanishSpain),
      expect: () => <SpokenLocale>[SpokenLocale.spanishSpain],
      verify: (_) async =>
          expect(await settings.chosen(), SpokenLocale.spanishSpain),
    );
  });
}
