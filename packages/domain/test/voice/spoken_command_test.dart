import 'package:domain/domain.dart';
import 'package:test/test.dart';

SpokenCommand _read(String text, [SpokenLanguage? language]) =>
    SpokenCommand.of(
      Utterance(text: text, language: language ?? SpokenLanguage.english),
    );

void main() {
  group('SpokenCommand', () {
    test('reads a removal and what it removes', () {
      final command = _read('remove milk');

      expect(command.intent, SpokenIntent.remove);
      expect(command.utterance.text, 'milk');
    });

    test('reads what is said without a command as things to add', () {
      final command = _read('milk');

      expect(command.intent, SpokenIntent.add);
      expect(command.utterance.text, 'milk');
    });

    test('reads a removal asked for politely', () {
      final command = _read('can you remove the milk');

      expect(command.intent, SpokenIntent.remove);
      expect(command.utterance.text, 'the milk');
    });

    test('reads only asking words as nothing to act on but adding', () {
      expect(_read('can you').intent, SpokenIntent.add);
    });

    test('reads what was found and put in the basket', () {
      final command = _read('got the milk');

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'the milk');
    });

    test('reads a removal in french', () {
      final command = _read('Enlève le lait', SpokenLanguage.french);

      expect(command.intent, SpokenIntent.remove);
      expect(command.utterance.text, 'le lait');
    });

    test('reads what was found in spanish', () {
      final command = _read('cogí la leche', SpokenLanguage.spanish);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'la leche');
    });

    test('reads a removal in spanish', () {
      final command = _read('quita la leche', SpokenLanguage.spanish);

      expect(command.intent, SpokenIntent.remove);
      expect(command.utterance.text, 'la leche');
    });

    test('reads a removal in german', () {
      final command = _read('Lösche die Milch', SpokenLanguage.german);

      expect(command.intent, SpokenIntent.remove);
      expect(command.utterance.text, 'die Milch');
    });

    test('reads what was found in french', () {
      final command = _read("j'ai pris le lait", SpokenLanguage.french);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'le lait');
    });

    test('reads a tick in french', () {
      final command = _read('coche le lait', SpokenLanguage.french);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'le lait');
    });

    test('reads a tick in english', () {
      expect(_read('tick the milk').intent, SpokenIntent.pickUp);
    });

    test('reads a tick in spanish', () {
      expect(
        _read('marca la leche', SpokenLanguage.spanish).intent,
        SpokenIntent.pickUp,
      );
    });

    test('reads an untick and what it unticks', () {
      final command = _read('untick the milk');

      expect(command.intent, SpokenIntent.reconsider);
      expect(command.utterance.text, 'the milk');
    });

    test('reads an untick in french and spanish', () {
      expect(
        _read('décoche le lait', SpokenLanguage.french).intent,
        SpokenIntent.reconsider,
      );
      expect(
        _read('desmarca la leche', SpokenLanguage.spanish).intent,
        SpokenIntent.reconsider,
      );
    });

    test('reads a command the recogniser wrote punctuation after', () {
      final command = _read('Coche, le lait.', SpokenLanguage.french);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'le lait.');
    });
  });
}
