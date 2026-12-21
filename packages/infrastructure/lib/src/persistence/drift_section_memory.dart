import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/persistence/app_database.dart';

/// Remembered aisles kept in the local SQLite store.
final class DriftSectionMemory implements SectionMemory {
  /// Creates the memory over [_database].
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<Id<StoreSection>?> recall(
    ItemLabel label,
    Id<StoreLayout> layoutId,
  ) async {
    final query = _database.select(_database.sectionMemories)
      ..where(
        (memory) =>
            memory.label.equals(_key(label)) &
            memory.layoutId.equals(layoutId.value),
      );
    final row = await query.getSingleOrNull();
    return row == null ? null : Id<StoreSection>(row.sectionId);
  }

  @override
  Future<void> remember(
    ItemLabel label,
    Id<StoreSection> sectionId,
    Id<StoreLayout> layoutId,
  ) => _database
      .into(_database.sectionMemories)
      .insertOnConflictUpdate(
        SectionMemoriesCompanion.insert(
          label: _key(label),
          layoutId: layoutId.value,
          sectionId: sectionId.value,
        ),
      );

  @override
  Future<List<RememberedAisle>> recallAll() async => <RememberedAisle>[
    for (final row in await _database.select(_database.sectionMemories).get())
      RememberedAisle(
        label: ItemLabel(row.label),
        sectionId: Id<StoreSection>(row.sectionId),
        layoutId: Id<StoreLayout>(row.layoutId),
      ),
  ];

  /// A thing is the same whatever its case: the keyboard capitalises what is
  /// typed, the recogniser writes what is said in lower case.
  String _key(ItemLabel label) => label.value.toLowerCase();
}
