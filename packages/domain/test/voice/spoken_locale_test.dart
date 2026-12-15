import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('SpokenLocale', () {
    test('matches the language and region of the device', () {
      expect(SpokenLocale.matching('en', 'GB'), SpokenLocale.englishUk);
    });

    test('falls back to the language when the region is not listed', () {
      expect(SpokenLocale.matching('fr', 'BE'), SpokenLocale.frenchFrance);
    });

    test('matches nothing for a language the app does not speak', () {
      expect(SpokenLocale.matching('it', 'IT'), isNull);
    });
  });
}
