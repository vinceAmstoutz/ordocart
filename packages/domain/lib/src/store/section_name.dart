import 'package:domain/src/shared/normalised_text.dart';
import 'package:meta/meta.dart';

/// Raised when a section name carries no readable text.
class BlankSectionName implements Exception {
  /// Creates the failure.
  const new();
}

/// What a part of a shop is called: produce, frozen, bakery.
@immutable
class SectionName {
  /// Creates a section name from [raw], normalising its whitespace.
  factory(String raw) {
    final normalised = normaliseText(raw);
    if (normalised == null) {
      throw const BlankSectionName();
    }
    return SectionName._(normalised);
  }

  const new _(this.value);

  /// The normalised name.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is SectionName && other.value.toLowerCase() == value.toLowerCase();

  @override
  int get hashCode => value.toLowerCase().hashCode;

  @override
  String toString() => value;
}
