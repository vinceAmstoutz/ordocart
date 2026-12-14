import 'package:domain/domain.dart';
import 'package:test/test.dart';

List<ParsedItem> _parse(String text, SpokenLanguage language) =>
    const UtteranceParser().parse(Utterance(text: text, language: language));

void main() {
  group('UtteranceParser across the supported languages', () {
    test('understands an English list', () {
      expect(
        _parse('two litres of milk and bread', SpokenLanguage.english),
        <ParsedItem>[
          ParsedItem(
            label: ItemLabel('milk'),
            quantity: Quantity(2, MeasurementUnit.litre),
          ),
          ParsedItem(label: ItemLabel('bread'), quantity: Quantity.single),
        ],
      );
    });

    test('understands a French list', () {
      expect(
        _parse('deux litres de lait et du pain', SpokenLanguage.french),
        <ParsedItem>[
          ParsedItem(
            label: ItemLabel('lait'),
            quantity: Quantity(2, MeasurementUnit.litre),
          ),
          ParsedItem(label: ItemLabel('pain'), quantity: Quantity.single),
        ],
      );
    });

    test('understands a Spanish list', () {
      expect(
        _parse('dos litros de leche y pan', SpokenLanguage.spanish),
        <ParsedItem>[
          ParsedItem(
            label: ItemLabel('leche'),
            quantity: Quantity(2, MeasurementUnit.litre),
          ),
          ParsedItem(label: ItemLabel('pan'), quantity: Quantity.single),
        ],
      );
    });

    test('understands a German list', () {
      expect(
        _parse('zwei Liter Milch und Brot', SpokenLanguage.german),
        <ParsedItem>[
          ParsedItem(
            label: ItemLabel('Milch'),
            quantity: Quantity(2, MeasurementUnit.litre),
          ),
          ParsedItem(label: ItemLabel('Brot'), quantity: Quantity.single),
        ],
      );
    });

    test('keeps the capitalisation German nouns are written with', () {
      expect(
        _parse('Milch', SpokenLanguage.german).single.label,
        ItemLabel('Milch'),
      );
    });

    test('drops a spoken please in Spanish', () {
      expect(
        _parse('pan por favor', SpokenLanguage.spanish).single.label.value,
        'pan',
      );
    });
  });
}
