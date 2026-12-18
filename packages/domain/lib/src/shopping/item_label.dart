import 'package:domain/src/shared/normalised_text.dart';
import 'package:meta/meta.dart';

/// Raised when a label carries no readable text.
class BlankItemLabel implements Exception {
  /// Creates the failure.
  const new();
}

/// The human-readable name of something to buy.
@immutable
class ItemLabel {
  /// Creates a label from [raw], normalising its whitespace.
  factory(String raw) {
    final normalised = normaliseText(raw);
    if (normalised == null) {
      throw const BlankItemLabel();
    }
    return ItemLabel._(normalised);
  }

  const new _(this.value);

  /// The normalised label text.
  final String value;

  /// Whether [other] names the same thing, however it was capitalised: the
  /// recogniser writes "Milk" at the start of a sentence.
  bool namesSameAs(ItemLabel other) =>
      other.value.toLowerCase() == value.toLowerCase();

  @override
  bool operator ==(Object other) => other is ItemLabel && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
