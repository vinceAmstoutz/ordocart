import 'package:domain/src/voice/lexicon.dart';
import 'package:domain/src/voice/utterance.dart';
import 'package:meta/meta.dart';

/// What the shopper wants done with the things they name.
enum SpokenIntent {
  /// Put them on the list: what is said without a command.
  add,

  /// Take them off the list.
  remove,

  /// Tick them off: they are in the basket.
  pickUp,

  /// Untick them: they are back among the things to find.
  reconsider,

  /// Hear what is left to find: "what's left?".
  readOut,
}

/// What was said, read as an intent and the things it is about.
@immutable
final class SpokenCommand {
  /// Creates a command to do [intent] with what [utterance] names.
  const new({required this.intent, required this.utterance});

  /// Reads [said]: a command word first, "**remove** milk", "**got** the
  /// bread", sets the intent;
  /// without one, what is said is added.
  factory of(Utterance said) {
    final lexicon = Lexicon.of(said.language);
    final words = said.text.trim().split(RegExp(r'\s+'));
    // "can you remove": the asking words before the command are skipped.
    final asking = words.takeWhile(lexicon.asks).length;
    // "What's left?": asked as a whole, so no list item reads as one, with
    // or without asking words first: "qu'est-ce" asks, yet is part of it.
    String question(Iterable<String> words) => words
        .join(' ')
        .toLowerCase()
        .replaceAll('’', "'")
        .replaceAll(RegExp('[,.;:!?¿¡]+'), '')
        .trim();
    if (lexicon.readOuts.contains(question(words)) ||
        lexicon.readOuts.contains(question(words.skip(asking)))) {
      return SpokenCommand(
        intent: SpokenIntent.readOut,
        utterance: Utterance(text: '', language: said.language),
      );
    }
    // "Coche, le lait": the recogniser may punctuate after the command.
    final command = asking < words.length
        ? words[asking].toLowerCase().replaceAll(RegExp(r'[,.;:!?]+$'), '')
        : null;
    final intent = lexicon.removals.contains(command)
        ? SpokenIntent.remove
        : lexicon.pickUps.contains(command)
        ? SpokenIntent.pickUp
        : lexicon.reconsiders.contains(command)
        ? SpokenIntent.reconsider
        : null;
    if (intent != null) {
      final about = words.skip(asking + 1).toList();
      // "Hake die Milch ab": the particle closing the verb is not the item.
      if (about.isNotEmpty &&
          lexicon.closers.contains(
            about.last.toLowerCase().replaceAll(RegExp(r'[,.;:!?]+$'), ''),
          )) {
        about.removeLast();
      }
      return SpokenCommand(
        intent: intent,
        utterance: Utterance(text: about.join(' '), language: said.language),
      );
    }
    return SpokenCommand(intent: SpokenIntent.add, utterance: said);
  }

  /// What to do.
  final SpokenIntent intent;

  /// The things it is about.
  final Utterance utterance;
}
