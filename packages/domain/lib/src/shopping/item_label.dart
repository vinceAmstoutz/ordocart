import 'package:meta/meta.dart';

import '../shared/normalised_text.dart';

/// Raised when a label carries no readable text.
class BlankItemLabel implements Exception {
  /// Creates the failure.
  const BlankItemLabel();
}

/// The human-readable name of something to buy.
@immutable
class ItemLabel {
  /// Creates a label from [raw], normalising its whitespace.
  factory ItemLabel(String raw) {
    final String? normalised = normaliseText(raw);
    if (normalised == null) {
      throw const BlankItemLabel();
    }
    return ItemLabel._(normalised);
  }

  const ItemLabel._(this.value);

  /// The normalised label text.
  final String value;

  @override
  bool operator ==(Object other) => other is ItemLabel && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
