import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('SpokenLanguage', () {
    test('is found by its ISO 639-1 code', () {
      expect(SpokenLanguage.byCode('de'), SpokenLanguage.german);
    });

    test('is unknown for a code the app does not speak', () {
      expect(SpokenLanguage.byCode('it'), isNull);
    });
  });
}
