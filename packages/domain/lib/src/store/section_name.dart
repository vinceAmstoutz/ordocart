import 'package:meta/meta.dart';

import '../shared/normalised_text.dart';

/// Raised when a section name carries no readable text.
class BlankSectionName implements Exception {
  /// Creates the failure.
  const BlankSectionName();
}

/// What a part of a shop is called: produce, frozen, bakery.
@immutable
class SectionName {
  /// Creates a section name from [raw], normalising its whitespace.
  factory SectionName(String raw) {
    final String? normalised = normaliseText(raw);
    if (normalised == null) {
      throw const BlankSectionName();
    }
    return SectionName._(normalised);
  }

  const SectionName._(this.value);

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
