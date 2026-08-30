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

    test('splits two things joined by the spoken conjunction', () {
      final List<ParsedItem> items = _parse('milk and bread');

      expect(
        items.map((ParsedItem i) => i.label.value),
        <String>['milk', 'bread'],
      );
    });

    test('splits on a comma', () {
      final List<ParsedItem> items = _parse('milk, bread, cheese');

      expect(items, hasLength(3));
    });

    test('takes a leading figure as the amount', () {
      final ParsedItem item = _parse('3 apples').single;

      expect(item.quantity, Quantity(3, MeasurementUnit.piece));
      expect(item.label, ItemLabel('apples'));
    });

    test('takes a spelled-out number as the amount', () {
      final ParsedItem item = _parse('three apples').single;

      expect(item.quantity, Quantity(3, MeasurementUnit.piece));
      expect(item.label, ItemLabel('apples'));
    });

    test('takes a spelled-out number in the spoken language', () {
      final ParsedItem item = _parse('trois pommes', SpokenLanguage.french).single;

      expect(item.quantity, Quantity(3, MeasurementUnit.piece));
      expect(item.label, ItemLabel('pommes'));
    });

    test('reads a number written with its accents', () {
      final ParsedItem item = _parse('fünf Äpfel', SpokenLanguage.german).single;

      expect(item.quantity, Quantity(5, MeasurementUnit.piece));
    });

    test('takes the word after the amount as its unit', () {
      final ParsedItem item = _parse('two litres milk').single;

      expect(item.quantity, Quantity(2, MeasurementUnit.litre));
      expect(item.label, ItemLabel('milk'));
    });

    test('reads an abbreviated unit', () {
      expect(
        _parse('500 g flour').single.quantity,
        Quantity(500, MeasurementUnit.gram),
      );
    });

    test('does not mistake the thing itself for a unit', () {
      final ParsedItem item = _parse('two apples').single;

      expect(item.quantity, Quantity(2, MeasurementUnit.piece));
      expect(item.label, ItemLabel('apples'));
    });

    test('drops words that carry no meaning on a list', () {
      expect(_parse('two litres of milk').single.label, ItemLabel('milk'));
    });

    test('understands nothing from a fragment of only filler', () {
      expect(_parse('milk and some of the'), hasLength(1));
    });
  });
}
