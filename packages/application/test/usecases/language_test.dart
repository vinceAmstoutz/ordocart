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
        await ResolveLanguage(settings: settings)(deviceLanguageCode: 'fr'),
        SpokenLanguage.french,
      );
    });

    test('keeps to the language the shopper chose', () async {
      await settings.choose(SpokenLanguage.german);

      expect(
        await ResolveLanguage(settings: settings)(deviceLanguageCode: 'fr'),
        SpokenLanguage.german,
      );
    });

    test('falls back to English on a device in another language', () async {
      expect(
        await ResolveLanguage(settings: settings)(deviceLanguageCode: 'it'),
        SpokenLanguage.english,
      );
    });
  });

  group('ChooseLanguage', () {
    test('makes the app speak the chosen language from then on', () async {
      await ChooseLanguage(settings: settings)(SpokenLanguage.spanish);

      expect(
        await ResolveLanguage(settings: settings)(deviceLanguageCode: 'fr'),
        SpokenLanguage.spanish,
      );
    });
  });
}
