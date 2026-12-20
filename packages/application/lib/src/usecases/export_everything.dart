import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/snapshot_file.dart';
import 'package:application/src/ports/store_layout_repository.dart';

/// Saves every list and shop to a file, to carry them to another phone.
class ExportEverything {
  /// Creates the use case.
  const new({
    required this._lists,
    required this._layouts,
    required this._file,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SnapshotFile _file;

  /// Writes the snapshot to the file the shopper picks.
  Future<void> call() async {
    await _file.save(
      Snapshot(lists: await _lists.findAll(), shops: await _layouts.findAll()),
    );
  }
}
