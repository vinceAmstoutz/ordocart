import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/snapshot_file.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/ports/transaction.dart';
import 'package:application/src/state/transfer_state.dart';
import 'package:application/src/usecases/export_everything.dart';
import 'package:application/src/usecases/import_everything.dart';
import 'package:bloc/bloc.dart';

/// Carries the lists and shops to a file and back, to move to another phone.
final class TransferCubit extends Cubit<TransferState> {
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
       super(const TransferIdle());

  final ExportEverything _export;
  final ImportEverything _import;

  /// Saves every list and shop to the file the shopper picks, and says how
  /// it went; does nothing while a file is being saved or read, as after a
  /// second tap.
  Future<void> export() async {
    if (state is TransferWorking) return;
    emit(const TransferWorking());
    try {
      final saved = await _export();
      emit(saved ? const TransferExported() : const TransferIdle());
      // Whatever stopped the file being written, the shopper is told.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      emit(const TransferFailed(TransferFailure.notSaved));
    }
  }

  /// Adds the lists and shops of the file the shopper picks, and says how
  /// it went; returns how many it added, or null when they picked none or
  /// it could not be added. Does nothing while a file is being saved or
  /// read, as after a second tap.
  Future<Imported?> import() async {
    if (state is TransferWorking) return null;
    emit(const TransferWorking());
    try {
      final imported = await _import();
      emit(
        imported == null ? const TransferIdle() : TransferImported(imported),
      );
      return imported;
    } on SnapshotTooLarge {
      emit(const TransferFailed(TransferFailure.tooLarge));
    } on NewerSnapshot {
      emit(const TransferFailed(TransferFailure.newerExport));
    } on FormatException {
      emit(const TransferFailed(TransferFailure.notAnExport));
      // Whatever stopped the file being added, the shopper is told.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      emit(const TransferFailed(TransferFailure.notAdded));
    }
    return null;
  }
}
