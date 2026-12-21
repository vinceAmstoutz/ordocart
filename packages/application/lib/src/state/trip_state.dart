import 'package:application/src/ports/speech_recognizer.dart';
import 'package:domain/domain.dart';
import 'package:meta/meta.dart';

/// What the shopper sees of the trip in progress.
@immutable
final class TripState {
  /// Creates a state.
  const new({
    this.list,
    this.items = const <ShoppingItem>[],
    this.suggestions = const <ItemLabel>[],
    this.isLoading = false,
    this.isListening = false,
    this.heardNothing = false,
    this.microphoneTrouble,
  });

  /// Nothing known yet: the stored list is still being read.
  const new loading() : this(isLoading: true);

  /// The list being shopped, or null when none is open.
  final ShoppingList? list;

  /// What is on it, in the order the shop is walked.
  final List<ShoppingItem> items;

  /// What past lists held and this one does not, most bought first.
  final List<ItemLabel> suggestions;

  /// Whether the stored list is still being read.
  final bool isLoading;

  /// Whether the microphone is listening to the shopper.
  final bool isListening;

  /// Whether the microphone just ended without hearing anything to list.
  final bool heardNothing;

  /// Why the microphone just could not listen, if it could not.
  final MicrophoneTrouble? microphoneTrouble;

  /// This state with the microphone listening.
  TripState listening() => TripState(
    list: list,
    items: items,
    suggestions: suggestions,
    isListening: true,
  );

  /// This state with the microphone off.
  TripState notListening() =>
      TripState(list: list, items: items, suggestions: suggestions);
}
