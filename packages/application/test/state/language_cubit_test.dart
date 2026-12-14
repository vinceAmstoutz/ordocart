import 'package:application/application.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryLanguageSettings settings;

  setUp(() => settings = InMemoryLanguageSettings());

  group('LanguageCubit', () {
    blocTest<LanguageCubit, SpokenLanguage?>(
      'starts in the language of the device',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) => cubit.start(deviceLanguageCode: 'de'),
      expect: () => <SpokenLanguage>[SpokenLanguage.german],
    );

    blocTest<LanguageCubit, SpokenLanguage?>(
      'switches to the language the shopper chose, and keeps it',
      build: () => LanguageCubit(settings: settings),
      act: (cubit) => cubit.choose(SpokenLanguage.spanish),
      expect: () => <SpokenLanguage>[SpokenLanguage.spanish],
      verify: (_) async =>
          expect(await settings.chosen(), SpokenLanguage.spanish),
    );
  });
}
