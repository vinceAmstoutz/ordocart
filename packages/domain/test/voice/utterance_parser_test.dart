import 'package:domain/domain.dart';
import 'package:test/test.dart';

List<ParsedItem> _parse(String text, [SpokenLanguage language = SpokenLanguage.english]) =>
    const UtteranceParser().parse(Utterance(text: text, language: language));

void main() {
  group('UtteranceParser', () {
    test('turns a single spoken word into one item', () {
      final List<ParsedItem> items = _parse('bread');

      expect(items.single.label, ItemLabel('bread'));
    });

    test('assumes a single piece when no amount was spoken', () {
      expect(_parse('bread').single.quantity, Quantity.single);
    });

    test('understands nothing from silence', () {
      expect(_parse('   '), isEmpty);
    });
  });
}
