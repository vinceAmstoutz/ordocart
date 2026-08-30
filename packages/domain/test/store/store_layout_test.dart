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
  });
}
