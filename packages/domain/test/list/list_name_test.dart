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
  });
}
