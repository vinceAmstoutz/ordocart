import 'package:meta/meta.dart';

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
    final String normalised = raw.trim().replaceAll(_whitespaceRun, ' ');
    if (normalised.isEmpty) {
      throw const BlankItemLabel();
    }
    return ItemLabel._(normalised);
  }

  const ItemLabel._(this.value);

  static final RegExp _whitespaceRun = RegExp(r'\s+');

  /// The normalised label text.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is ItemLabel && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
