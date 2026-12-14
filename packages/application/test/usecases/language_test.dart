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
  });
}
