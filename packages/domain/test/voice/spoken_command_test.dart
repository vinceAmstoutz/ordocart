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

    test('keeps what the command is about typed when it was typed', () {
      final command = SpokenCommand.of(
        const Utterance(
          text: 'remove rice cakes',
          language: SpokenLanguage.english,
          typed: true,
        ),
      );

      expect(command.utterance.typed, isTrue);
    });

    test('keeps what the command is about spoken when it was said', () {
      expect(_read('remove rice cakes').utterance.typed, isFalse);
    });

    test('reads a question about what is left as asking to hear it', () {
      expect(_read("What's left?").intent, SpokenIntent.readOut);
    });

    test('reads the question about what is left in every language', () {
      final asked = <(String, SpokenLanguage)>[
        ('what is left', SpokenLanguage.english),
        ("What's left to get", SpokenLanguage.english),
        ('Can you read the list', SpokenLanguage.english),
        ("Qu'est-ce qu'il reste ?", SpokenLanguage.french),
        ('Il reste quoi', SpokenLanguage.french),
        ('Lis la liste', SpokenLanguage.french),
        ('¿Qué falta?', SpokenLanguage.spanish),
        ('qué queda', SpokenLanguage.spanish),
        ('Was fehlt noch?', SpokenLanguage.german),
        ('Lies die Liste vor', SpokenLanguage.german),
      ];

      for (final (text, language) in asked) {
        expect(
          _read(text, language).intent,
          SpokenIntent.readOut,
          reason: text,
        );
      }
    });

    test('reads every French way of asking what is left', () {
      final asked = <String>[
        "Qu'est-ce qui reste ?",
        "Qu'est-ce qu'il me reste ?",
        'Que reste-t-il ?',
        'Lis-moi la liste',
      ];

      for (final text in asked) {
        expect(
          _read(text, SpokenLanguage.french).intent,
          SpokenIntent.readOut,
          reason: text,
        );
      }
    });

    test('reads an item named like the question as one to add', () {
      expect(_read('left handed scissors').intent, SpokenIntent.add);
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

    test('adds a product whose name opens with a command word', () {
      final command = _read('quita manchas', SpokenLanguage.spanish);

      expect(command.intent, SpokenIntent.add);
      expect(command.utterance.text, 'quita manchas');
    });

    test('adds a product named like a command after asking for it', () {
      final command = _read('necesito quita esmalte', SpokenLanguage.spanish);

      expect(command.intent, SpokenIntent.add);
    });

    test('reads a removal in german', () {
      final command = _read('Lösche die Milch', SpokenLanguage.german);

      expect(command.intent, SpokenIntent.remove);
      expect(command.utterance.text, 'die Milch');
    });

    test('reads what was found in german, said before the verb', () {
      for (final said in ['Milch abhaken', 'Milch gefunden.']) {
        final command = _read(said, SpokenLanguage.german);

        expect(command.intent, SpokenIntent.pickUp);
        expect(command.utterance.text, 'Milch');
      }
    });

    test('reads what goes back to be found in german', () {
      for (final (said, about) in [
        ('Milch nicht gefunden', 'Milch'),
        ('Milch zurücklegen', 'Milch'),
        ('lege die Milch zurück', 'die Milch'),
      ]) {
        final command = _read(said, SpokenLanguage.german);

        expect(command.intent, SpokenIntent.reconsider, reason: said);
        expect(command.utterance.text, about, reason: said);
      }
    });

    test('adds a name ending like a command where commands come first', () {
      final command = _read('leche de marca', SpokenLanguage.spanish);

      expect(command.intent, SpokenIntent.add);
      expect(command.utterance.text, 'leche de marca');
    });

    test('reads a removal in german, said before the verb', () {
      for (final said in [
        'Milch löschen',
        'Milch entfernen',
        'Milch streichen',
      ]) {
        final command = _read(said, SpokenLanguage.german);

        expect(command.intent, SpokenIntent.remove, reason: said);
        expect(command.utterance.text, 'Milch', reason: said);
      }
    });

    test('reads what was found in french', () {
      final command = _read("j'ai pris le lait", SpokenLanguage.french);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'le lait');
    });

    test('reads what was found with a typographic apostrophe', () {
      for (final apostrophe in ['\u2019', '\u2018', '\u02BC']) {
        final command = _read(
          'J${apostrophe}ai pris le pain',
          SpokenLanguage.french,
        );

        expect(command.intent, SpokenIntent.pickUp);
        expect(command.utterance.text, 'le pain');
      }
    });

    test('reads a tick in german, whose verb ends on its particle', () {
      final command = _read('Hake die Milch ab', SpokenLanguage.german);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'die Milch');
    });

    test('reads a tick in german said with one word', () {
      final command = _read('markiere die Milch', SpokenLanguage.german);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'die Milch');
    });

    test('reads a german tick the recogniser wrote punctuation after', () {
      final command = _read('Hake die Milch ab.', SpokenLanguage.german);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'die Milch');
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

    test('reads an untick in german', () {
      final command = _read('entmarkiere die Milch', SpokenLanguage.german);

      expect(command.intent, SpokenIntent.reconsider);
      expect(command.utterance.text, 'die Milch');
    });

    test('reads a command the recogniser wrote punctuation after', () {
      final command = _read('Coche, le lait.', SpokenLanguage.french);

      expect(command.intent, SpokenIntent.pickUp);
      expect(command.utterance.text, 'le lait.');
    });
  });
}
