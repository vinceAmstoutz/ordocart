import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/persistence/app_database.dart';

/// Shop layouts kept in the local SQLite store.
final class DriftStoreLayouts implements StoreLayoutRepository {
  /// Creates the repository over [_database].
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<StoreLayout?> findActive() async {
    final query = _database.select(_database.storeLayouts)
      ..where((layout) => layout.isActive.equals(true));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toLayout(row, await _sectionsByLayout());
  }

  @override
  Future<List<StoreLayout>> findAll() async {
    final rows = await _database.select(_database.storeLayouts).get();
    final sections = await _sectionsByLayout();
    return <StoreLayout>[for (final row in rows) _toLayout(row, sections)];
  }

  @override
  Future<void> save(StoreLayout layout) => _database.transaction(() async {
    await _database
        .into(_database.storeLayouts)
        .insertOnConflictUpdate(
          StoreLayoutsCompanion.insert(
            id: layout.id.value,
            name: layout.name.value,
          ),
        );
    await (_database.delete(
      _database.storeSections,
    )..where((section) => section.layoutId.equals(layout.id.value))).go();
    await _database.batch(
      (batch) =>
          batch.insertAll(_database.storeSections, <StoreSectionsCompanion>[
            for (final (position, section) in layout.sections.indexed)
              StoreSectionsCompanion.insert(
                id: section.id.value,
                layoutId: layout.id.value,
                position: position,
                name: section.name.value,
                seededFrom: Value(section.seededFrom?.name),
              ),
          ]),
    );
  });

  @override
  Future<void> remove(Id<StoreLayout> layoutId) =>
      _database.transaction(() async {
        await (_database.delete(
          _database.sectionMemories,
        )..where((memory) => memory.layoutId.equals(layoutId.value))).go();
        await (_database.delete(
          _database.storeSections,
        )..where((section) => section.layoutId.equals(layoutId.value))).go();
        await (_database.delete(
          _database.storeLayouts,
        )..where((layout) => layout.id.equals(layoutId.value))).go();
      });

  @override
  Future<void> activate(Id<StoreLayout> layoutId) => _database
      .update(_database.storeLayouts)
      .write(
        StoreLayoutsCompanion.custom(
          isActive: _database.storeLayouts.id.equals(layoutId.value),
        ),
      );

  StoreLayout _toLayout(
    StoreLayoutRow row,
    Map<String, List<StoreSection>> sections,
  ) => StoreLayout(
    id: Id<StoreLayout>(row.id),
    name: SectionName(row.name),
    sections: sections[row.id] ?? const <StoreSection>[],
  );

  Future<Map<String, List<StoreSection>>> _sectionsByLayout() async {
    final query = _database.select(_database.storeSections)
      ..orderBy(<OrderClauseGenerator<StoreSections>>[
        (section) => OrderingTerm.asc(section.position),
      ]);
    final byLayout = <String, List<StoreSection>>{};
    for (final row in await query.get()) {
      (byLayout[row.layoutId] ??= <StoreSection>[]).add(
        StoreSection(
          id: Id<StoreSection>(row.id),
          name: SectionName(row.name),
          // A kind written by a newer app reads as an aisle the shopper
          // made.
          seededFrom: SeededSection.values.asNameMap()[row.seededFrom],
        ),
      );
    }
    return byLayout;
  }
}
