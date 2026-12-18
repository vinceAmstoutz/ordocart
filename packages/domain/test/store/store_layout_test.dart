import 'package:domain/domain.dart';
import 'package:test/test.dart';

StoreSection _section(String id, String name) =>
    StoreSection(id: Id<StoreSection>(id), name: SectionName(name));

void main() {
  group('StoreLayout', () {
    test('keeps its sections in the order they were declared', () {
      final layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          _section('s1', 'produce'),
          _section('s2', 'bakery'),
        ],
      );

      expect(layout.sections.map((s) => s.name.value), <String>[
        'produce',
        'bakery',
      ]);
    });

    test('takes a new name and keeps its aisles', () {
      final layout = StoreLayout(
        id: Id<StoreLayout>('s1'),
        name: SectionName('Corner market'),
        sections: <StoreSection>[
          StoreSection(id: Id<StoreSection>('a'), name: SectionName('Dairy')),
        ],
      );

      final renamed = layout.renamed(SectionName('Lidl'));

      expect(renamed.name, SectionName('Lidl'));
      expect(renamed.sections, layout.sections);
    });

    test('reports where a section falls in the walk', () {
      final layout = StoreLayout(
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
      final layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[_section('s1', 'produce')],
      );

      expect(layout.positionOf(Id<StoreSection>('other')), isNull);
    });

    test('moves a section to another point in the walk', () {
      final layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          _section('s1', 'produce'),
          _section('s2', 'bakery'),
          _section('s3', 'frozen'),
        ],
      );

      final reordered = layout.moveSection(Id<StoreSection>('s3'), to: 0);

      expect(reordered.sections.map((s) => s.name.value), <String>[
        'frozen',
        'produce',
        'bakery',
      ]);
    });

    test('refuses to move a section it does not contain', () {
      final layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[_section('s1', 'produce')],
      );

      expect(
        () => layout.moveSection(Id<StoreSection>('other'), to: 0),
        throwsA(isA<SectionNotInLayout>()),
      );
    });

    test('walks a new section last', () {
      final layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[_section('s1', 'produce')],
      );

      final extended = layout.withSection(_section('s2', 'organic'));

      expect(extended.sections.map((s) => s.name.value), <String>[
        'produce',
        'organic',
      ]);
    });

    test('drops a section the shop does not have', () {
      final layout = StoreLayout(
        id: Id<StoreLayout>('l1'),
        name: SectionName('Corner shop'),
        sections: <StoreSection>[
          _section('s1', 'produce'),
          _section('s2', 'pets'),
        ],
      );

      final trimmed = layout.withoutSection(Id<StoreSection>('s2'));

      expect(trimmed.sections.map((s) => s.name.value), <String>['produce']);
    });
  });

  group('StoreSection', () {
    test('carries no seed key when the shopper named it', () {
      expect(_section('s1', 'my corner').seededFrom, isNull);
    });

    test('carries the key it was seeded from', () {
      final seeded = StoreSection(
        id: Id<StoreSection>('frozen'),
        name: SectionName('frozen'),
        seededFrom: SeededSection.frozen,
      );

      expect(seeded.seededFrom, SeededSection.frozen);
    });

    test('is the same section whatever it is called', () {
      expect(_section('s1', 'dairy'), equals(_section('s1', 'milk and eggs')));
    });

    test('hashes alike when equal, so it can key a map', () {
      expect(<StoreSection>{
        _section('s1', 'dairy'),
        _section('s1', 'milk and eggs'),
      }, hasLength(1));
    });
  });
}
