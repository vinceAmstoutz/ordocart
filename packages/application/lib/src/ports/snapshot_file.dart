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

/// A file the shopper picks on the phone, to save a snapshot to or read one
/// from.
abstract interface class SnapshotFile {
  /// Writes [snapshot] to a file the shopper picks.
  Future<void> save(Snapshot snapshot);

  /// Reads the snapshot in a file the shopper picks, or null when they pick
  /// none.
  Future<Snapshot?> open();
}
