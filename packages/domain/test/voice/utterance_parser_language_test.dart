import 'package:domain/domain.dart';
import 'package:test/test.dart';

List<ParsedItem> _parse(String text, SpokenLanguage language) =>
    const UtteranceParser().parse(Utterance(text: text, language: language));

void main() {
  group('UtteranceParser across the supported languages', () {
    test('drops the list named as the destination in french', () {
      expect(
        _parse('ajoute du lait à la liste', SpokenLanguage.french).single.label,
        ItemLabel('lait'),
      );
    });

    test('drops the list named as the destination in spanish', () {
      expect(
        _parse('añade leche a la lista', SpokenLanguage.spanish).single.label,
        ItemLabel('leche'),
      );
    });

    test('drops the list named as the destination in german', () {
      expect(
        _parse(
          'schreib Milch auf die Einkaufsliste',
          SpokenLanguage.german,
        ).single.label,
        ItemLabel('Milch'),
      );
    });

    test('drops the bare list named as the destination in german', () {
      expect(
        _parse(
          'schreib Milch auf die Liste',
          SpokenLanguage.german,
        ).single.label,
        ItemLabel('Milch'),
      );
    });

    test('reads a decimal comma as part of the amount', () {
      expect(
        _parse('1,5 kg de pommes', SpokenLanguage.french).single.quantity,
        Quantity(1.5, MeasurementUnit.kilogram),
      );
    });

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

    test('takes ten as 10 in English', () {
      expect(
        _parse('ten eggs', SpokenLanguage.english).single.quantity.amount,
        10,
      );
    });

    test('takes eleven as 11 in English', () {
      expect(
        _parse('eleven eggs', SpokenLanguage.english).single.quantity.amount,
        11,
      );
    });

    test('takes twelve as 12 in English', () {
      expect(
        _parse('twelve eggs', SpokenLanguage.english).single.quantity.amount,
        12,
      );
    });

    test('takes dix as 10 in French', () {
      expect(
        _parse('dix œufs', SpokenLanguage.french).single.quantity.amount,
        10,
      );
    });

    test('takes onze as 11 in French', () {
      expect(
        _parse('onze œufs', SpokenLanguage.french).single.quantity.amount,
        11,
      );
    });

    test('takes douze as 12 in French', () {
      expect(
        _parse('douze œufs', SpokenLanguage.french).single.quantity.amount,
        12,
      );
    });

    test('takes diez as 10 in Spanish', () {
      expect(
        _parse('diez huevos', SpokenLanguage.spanish).single.quantity.amount,
        10,
      );
    });

    test('takes once as 11 in Spanish', () {
      expect(
        _parse('once huevos', SpokenLanguage.spanish).single.quantity.amount,
        11,
      );
    });

    test('takes doce as 12 in Spanish', () {
      expect(
        _parse('doce huevos', SpokenLanguage.spanish).single.quantity.amount,
        12,
      );
    });

    test('takes zehn as 10 in German', () {
      expect(
        _parse('zehn Eier', SpokenLanguage.german).single.quantity.amount,
        10,
      );
    });

    test('takes elf as 11 in German', () {
      expect(
        _parse('elf Eier', SpokenLanguage.german).single.quantity.amount,
        11,
      );
    });

    test('takes zwölf as 12 in German', () {
      expect(
        _parse('zwölf Eier', SpokenLanguage.german).single.quantity.amount,
        12,
      );
    });

    test('takes zwoelf as 12 in German', () {
      expect(
        _parse('zwoelf Eier', SpokenLanguage.german).single.quantity.amount,
        12,
      );
    });

    test('drops an English request', () {
      expect(
        _parse('I need eggs', SpokenLanguage.english).single.label.value,
        'eggs',
      );
    });

    test('drops a Spanish request', () {
      expect(
        _parse('necesito huevos', SpokenLanguage.spanish).single.label.value,
        'huevos',
      );
    });

    test('drops a German request', () {
      expect(
        _parse('ich brauche Eier', SpokenLanguage.german).single.label.value,
        'Eier',
      );
    });
  });
}
