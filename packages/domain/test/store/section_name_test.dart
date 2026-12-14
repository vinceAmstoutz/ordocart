import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('SectionName', () {
    test('rejects a name that is only whitespace', () {
      expect(() => SectionName('  '), throwsA(isA<BlankSectionName>()));
    });

    test('normalises its whitespace', () {
      expect(SectionName('  frozen   food ').value, 'frozen food');
    });

    test('equals another name that normalises to the same text', () {
      expect(SectionName(' Frozen '), equals(SectionName('Frozen')));
    });

    test('hashes alike when equal whatever the case', () {
      expect(<SectionName>{
        SectionName('Dairy'),
        SectionName('dairy'),
      }, hasLength(1));
    });
  });
}
