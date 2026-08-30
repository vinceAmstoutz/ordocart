import 'package:meta/meta.dart';

/// Raised when an identifier carries no value.
class BlankIdentifier implements Exception {
  /// Creates the failure.
  const BlankIdentifier();
}

/// The identity of an entity of type [T].
///
/// Typed rather than a bare string so that a section identifier cannot be
/// passed where an item identifier is expected. That mistake is invisible in
/// review and obvious to the compiler.
@immutable
class Id<T> {
  /// Creates an identifier from [value].
  factory Id(String value) {
    if (value.trim().isEmpty) {
      throw const BlankIdentifier();
    }
    return Id<T>._(value.trim());
  }

  const Id._(this.value);

  /// The underlying value.
  final String value;

  @override
  bool operator ==(Object other) => other is Id<T> && other.value == value;

  @override
  int get hashCode => Object.hash(T, value);

  @override
  String toString() => value;
}
