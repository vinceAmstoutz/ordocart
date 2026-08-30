import 'package:domain/domain.dart';
import 'package:test/test.dart';

StoreSection _section(String id, String name) => StoreSection(
      id: Id<StoreSection>(id),
      name: SectionName(name),
    );

void main() {
  group('StoreLayout', () {
    test('keeps its sections in the order they were declared', () {
      final StoreLayout layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          _section('s1', 'produce'),
          _section('s2', 'bakery'),
        ],
      );

      expect(
        layout.sections.map((StoreSection s) => s.name.value),
        <String>['produce', 'bakery'],
      );
    });

    test('reports where a section falls in the walk', () {
      final StoreLayout layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          _section('s1', 'produce'),
          _section('s2', 'bakery'),
        ],
      );

      expect(layout.positionOf(Id<StoreSection>('s2')), 1);
    });

    test('reports no position for a section it does not contain', () {
      final StoreLayout layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[_section('s1', 'produce')],
      );

      expect(layout.positionOf(Id<StoreSection>('other')), isNull);
    });

    test('moves a section to another point in the walk', () {
      final StoreLayout layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          _section('s1', 'produce'),
          _section('s2', 'bakery'),
          _section('s3', 'frozen'),
        ],
      );

      final StoreLayout reordered =
          layout.moveSection(Id<StoreSection>('s3'), to: 0);

      expect(
        reordered.sections.map((StoreSection s) => s.name.value),
        <String>['frozen', 'produce', 'bakery'],
      );
    });
  });

  group('StoreSection', () {
    test('carries no seed key when the shopper named it', () {
      expect(_section('s1', 'my corner').seededFrom, isNull);
    });

    test('carries the key it was seeded from', () {
      final StoreSection seeded = StoreSection(
        id: Id<StoreSection>('frozen'),
        name: SectionName('frozen'),
        seededFrom: SeededSection.frozen,
      );

      expect(seeded.seededFrom, SeededSection.frozen);
    });
  });
}
