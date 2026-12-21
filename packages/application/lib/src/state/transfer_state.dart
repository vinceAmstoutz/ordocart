import 'package:application/src/usecases/import_everything.dart';
import 'package:meta/meta.dart';

/// Where moving the lists to a file, or back, has got to.
@immutable
sealed class TransferState {
  const new();
}

/// Nothing under way and nothing to tell.
final class TransferIdle extends TransferState {
  /// Creates the state.
  const new();
}

/// A file being saved or read: another is not started meanwhile.
final class TransferWorking extends TransferState {
  /// Creates the state.
  const new();
}

/// The lists and shops were saved to the file the shopper named.
final class TransferExported extends TransferState {
  /// Creates the state.
  const new();
}

/// The lists and shops of a file were added: [imported] says how many.
final class TransferImported extends TransferState {
  /// Creates the state.
  const new(this.imported);

  /// How many lists and shops the file added.
  final Imported imported;
}

/// Why a file could not be saved or added.
enum TransferFailure {
  /// The file could not be written.
  notSaved,

  /// The file picked is not one the app saved.
  notAnExport,

  /// The file picked is far too large to be one the app saved: it was not
  /// read.
  tooLarge,

  /// A newer version of the app saved the file: updating reads it.
  newerExport,

  /// The file could not be added; nothing of it was.
  notAdded,
}

/// Saving or adding a file failed, for [reason].
final class TransferFailed extends TransferState {
  /// Creates the state.
  const new(this.reason);

  /// What went wrong.
  final TransferFailure reason;
}
