import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('PeriodListName', () {
    test('rejects a month outside the calendar', () {
      expect(
        () => PeriodListName(month: 13, year: 2026),
        throwsA(isA<MonthOutOfRange>()),
      );
    });

    test('rejects a month below january', () {
      expect(
        () => PeriodListName(month: 0, year: 2026),
        throwsA(isA<MonthOutOfRange>()),
      );
    });

    test('equals another name for the same month and year', () {
      expect(
        PeriodListName(month: 8, year: 2026),
        equals(PeriodListName(month: 8, year: 2026)),
      );
    });

    test('differs from the same month in another year', () {
      expect(
        PeriodListName(month: 8, year: 2026),
        isNot(equals(PeriodListName(month: 8, year: 2025))),
      );
    });

    test('hashes alike when equal, so it can key a map', () {
      expect(<ListName>{
        PeriodListName(month: 8, year: 2026),
        PeriodListName(month: 8, year: 2026),
      }, hasLength(1));
    });
  });

  group('CustomListName', () {
    test('rejects a name that is only whitespace', () {
      expect(() => CustomListName('  '), throwsA(isA<BlankListName>()));
    });

    test('normalises its whitespace', () {
      expect(CustomListName('  party   food ').value, 'party food');
    });

    test('equals another name with the same text', () {
      expect(
        CustomListName('party food'),
        equals(CustomListName(' party food')),
      );
    });

    test('hashes alike when equal, so it can key a map', () {
      expect(<ListName>{
        CustomListName('party food'),
        CustomListName('party food'),
      }, hasLength(1));
    });
  });
}
