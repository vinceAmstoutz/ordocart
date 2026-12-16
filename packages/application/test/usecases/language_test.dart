import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late InMemoryLanguageSettings settings;

  setUp(() => settings = InMemoryLanguageSettings());

  group('ResolveLanguage', () {
    test('follows the device when nothing was chosen', () async {
      expect(
        (await ResolveLanguage(settings: settings)(
          deviceLanguageCode: 'fr',
          deviceCountryCode: 'FR',
        )).locale,
        SpokenLocale.frenchFrance,
      );
    });

    test('follows the region of the device too', () async {
      expect(
        (await ResolveLanguage(settings: settings)(
          deviceLanguageCode: 'en',
          deviceCountryCode: 'GB',
        )).locale,
        SpokenLocale.englishUk,
      );
    });

    test('keeps to the language the shopper chose', () async {
      await settings.choose(SpokenLocale.germanGermany);

      expect(
        (await ResolveLanguage(settings: settings)(
          deviceLanguageCode: 'fr',
          deviceCountryCode: 'FR',
        )).locale,
        SpokenLocale.germanGermany,
      );
    });

    test('falls back to English on a device in another language', () async {
      expect(
        (await ResolveLanguage(settings: settings)(
          deviceLanguageCode: 'it',
          deviceCountryCode: 'IT',
        )).locale,
        SpokenLocale.englishUs,
      );
    });
  });

  group('ChooseLanguage', () {
    test('makes the app speak the chosen language from then on', () async {
      await ChooseLanguage(settings: settings)(SpokenLocale.spanishSpain);

      expect(
        (await ResolveLanguage(settings: settings)(
          deviceLanguageCode: 'fr',
          deviceCountryCode: 'FR',
        )).locale,
        SpokenLocale.spanishSpain,
      );
    });
  });
}
