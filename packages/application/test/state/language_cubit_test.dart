import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryLanguageSettings settings;

  setUp(() => settings = InMemoryLanguageSettings());

  group('LanguageCubit', () {
    blocTest<LanguageCubit, AppLanguage?>(
      'starts in the language of the device',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) =>
          cubit.start(deviceLanguageCode: 'de', deviceCountryCode: 'DE'),
      expect: () => <AppLanguage>[
        (locale: SpokenLocale.germanGermany, followsDevice: true),
      ],
    );

    blocTest<LanguageCubit, AppLanguage?>(
      'starts in the regional variant of the device',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) =>
          cubit.start(deviceLanguageCode: 'en', deviceCountryCode: 'GB'),
      expect: () => <AppLanguage>[
        (locale: SpokenLocale.englishUk, followsDevice: true),
      ],
    );

    blocTest<LanguageCubit, AppLanguage?>(
      'switches to the language the shopper chose, and keeps it',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) => cubit.choose(SpokenLocale.spanishSpain),
      expect: () => <AppLanguage>[
        (locale: SpokenLocale.spanishSpain, followsDevice: false),
      ],
      verify: (_) async =>
          expect(await settings.chosen(), SpokenLocale.spanishSpain),
    );

    blocTest<LanguageCubit, AppLanguage?>(
      'follows the device again once the shopper asks to',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) async {
        await cubit.start(deviceLanguageCode: 'fr', deviceCountryCode: 'FR');
        await cubit.choose(SpokenLocale.spanishSpain);
        await cubit.followDevice();
      },
      skip: 2,
      expect: () => <AppLanguage>[
        (locale: SpokenLocale.frenchFrance, followsDevice: true),
      ],
      verify: (_) async => expect(await settings.chosen(), isNull),
    );

    blocTest<LanguageCubit, AppLanguage?>(
      'starts in the language the shopper chose before',
      setUp: () => settings.choose(SpokenLocale.spanishSpain),
      build: () => LanguageCubit(settings: settings),
      act: (cubit) =>
          cubit.start(deviceLanguageCode: 'de', deviceCountryCode: 'DE'),
      expect: () => <AppLanguage>[
        (locale: SpokenLocale.spanishSpain, followsDevice: false),
      ],
    );
  });
}
