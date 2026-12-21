import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/snapshot_file.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/ports/transaction.dart';
import 'package:application/src/usecases/export_everything.dart';
import 'package:application/src/usecases/import_everything.dart';
import 'package:bloc/bloc.dart';

/// Carries the lists and shops to a file and back, to move to another phone.
final class TransferCubit extends Cubit<void> {
  /// Creates the cubit over the stored [lists], [layouts] and the aisles in
  /// [memory], and the [file] the shopper picks; a file is added in one
  /// [transaction], its items given fresh [ids] where the phone has the same.
  new({
    required ShoppingListRepository lists,
    required StoreLayoutRepository layouts,
    required SectionMemory memory,
    required SnapshotFile file,
    required Transaction transaction,
    required IdFactory ids,
  }) : _export = ExportEverything(
         lists: lists,
         layouts: layouts,
         memory: memory,
         file: file,
       ),
       _import = ImportEverything(
         lists: lists,
         layouts: layouts,
         memory: memory,
         file: file,
         transaction: transaction,
         ids: ids,
       ),
       super(null);

  final ExportEverything _export;
  final ImportEverything _import;

  /// Saves every list and shop to the file the shopper picks.
  Future<void> export() => _export();

  /// Adds the lists and shops of the file the shopper picks; says how many,
  /// or null when they picked none.
  ///
  /// Throws a [FormatException] when the file is not one this app saved.
  Future<Imported?> import() => _import();
}
