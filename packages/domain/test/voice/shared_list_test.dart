import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('SharedList', () {
    test('reads one thing per line', () {
      expect(SharedList.of('milk\neggs').items, <String>['milk', 'eggs']);
    });

    test('leaves out bullets, boxes and numbers', () {
      expect(
        SharedList.of(
          '- milk\n* eggs\n• rice\n[ ] salt\n[x] tea\n☐ jam\n1. oil\n2) flour',
        ).items,
        <String>['milk', 'eggs', 'rice', 'salt', 'tea', 'jam', 'oil', 'flour'],
      );
    });

    test('leaves out a box behind a bullet, as in a Markdown checklist', () {
      expect(
        SharedList.of('- [ ] milk\n- [x] eggs\n* [ ] rice').items,
        <String>['milk', 'eggs', 'rice'],
      );
    });

    test('leaves out the other bullets notes apps use', () {
      expect(
        SharedList.of('◦ milk\n▪ eggs\n‣ rice\n● salt\n○ tea').items,
        <String>['milk', 'eggs', 'rice', 'salt', 'tea'],
      );
    });

    test('keeps an amount that is not a number of the list', () {
      expect(SharedList.of('2 bread').items, <String>['2 bread']);
    });

    test('keeps an amount with a decimal point', () {
      expect(SharedList.of('1.5 kg apples').items, <String>['1.5 kg apples']);
    });

    test('leaves out blank lines and the spaces around things', () {
      expect(SharedList.of('  milk  \n\n   \neggs\r').items, <String>[
        'milk',
        'eggs',
      ]);
    });

    test('reads lines ended as on Windows', () {
      expect(SharedList.of('milk\r\neggs\r\n').items, <String>['milk', 'eggs']);
    });

    test('leaves out the bullets of an indented list', () {
      expect(SharedList.of('- dairy\n  - milk\n\t• eggs').items, <String>[
        'dairy',
        'milk',
        'eggs',
      ]);
    });

    test('finds nothing in bullets and boxes alone', () {
      expect(SharedList.of('-\n- [ ]\n☐\n1. ').items, isEmpty);
    });

    test('keeps a word that only starts like a marker', () {
      expect(SharedList.of('x-ray film\n7up').items, <String>[
        'x-ray film',
        '7up',
      ]);
    });

    test('reads as the shopper would type it', () {
      expect(SharedList.of('- milk\n- 2 bread').typed, 'milk, 2 bread');
    });
  });
}
