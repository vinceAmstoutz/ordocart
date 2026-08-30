import 'package:meta/meta.dart';

/// Raised when a label carries no readable text.
class BlankItemLabel implements Exception {
  /// Creates the failure.
  const BlankItemLabel();
}

/// The human-readable name of something to buy.
@immutable
class ItemLabel {
  /// Creates a label from [raw].
  factory ItemLabel(String raw) {
    if (raw.trim().isEmpty) {
      throw const BlankItemLabel();
    }
    return ItemLabel._(raw.trim());
  }

  const ItemLabel._(this.value);

  /// The label text.
  final String value;
}
