import 'package:application/src/ports/section_memory.dart';
import 'package:domain/domain.dart';

/// Every list and shop at one moment, to carry to another phone.
final class Snapshot {
  /// Takes [lists], [shops] and the [aisles] they remember as they stand.
  const new({
    required this.lists,
    required this.shops,
    this.aisles = const <RememberedAisle>[],
  });

  /// The lists, finished or not.
  final List<ShoppingList> lists;

  /// The shops, with their aisles.
  final List<StoreLayout> shops;

  /// Where each shop keeps what the shopper filed there.
  final List<RememberedAisle> aisles;
}

/// Raised when a file was saved by a newer version of the app, in a shape
/// this one cannot read: updating the app reads it.
final class NewerSnapshot extends FormatException {
  /// Creates the failure.
  const new() : super('Saved by a newer OrdoCart');
}

/// Raised when a file is far larger than any the app saves: it is not read,
/// so it cannot use up the phone's memory.
final class SnapshotTooLarge extends FormatException {
  /// Creates the failure.
  const new() : super('Too large to be an OrdoCart file');
}

/// A file the shopper picks on the phone, to save a snapshot to or read one
/// from.
abstract interface class SnapshotFile {
  /// Writes [snapshot] to a file the shopper picks; says whether it was
  /// written, which it is not when they back out.
  Future<bool> save(Snapshot snapshot);

  /// Reads the snapshot in a file the shopper picks, or null when they pick
  /// none.
  ///
  /// Throws a [FormatException] when the file is not one the app saved, a
  /// [SnapshotTooLarge] when it is too large to be one, a [NewerSnapshot]
  /// when a newer version of the app saved it.
  Future<Snapshot?> open();
}
