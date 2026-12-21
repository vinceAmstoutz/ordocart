import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/snapshot_file.dart';
import 'package:application/src/ports/store_layout_repository.dart';

/// Saves every list and shop, and what the shops learned, to a file, to
/// carry them to another phone.
class ExportEverything {
  /// Creates the use case.
  const new({
    required this._lists,
    required this._layouts,
    required this._memory,
    required this._file,
  });

  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SectionMemory _memory;
  final SnapshotFile _file;

  /// Writes the snapshot to the file the shopper picks; says whether it
  /// was written, which it is not when they back out.
  Future<bool> call() async {
    return await _file.save(
      Snapshot(
        lists: await _lists.findAll(),
        shops: await _layouts.findAll(),
        aisles: await _memory.recallAll(),
      ),
    );
  }
}
