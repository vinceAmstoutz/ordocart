import 'package:application/application.dart';
import 'package:infrastructure/src/persistence/app_database.dart';

/// Changes to the local SQLite store made together, in one SQL transaction.
final class DriftTransaction implements Transaction {
  /// Creates the transaction runner over [_database].
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<T> run<T>(Future<T> Function() work) => _database.transaction(work);
}
