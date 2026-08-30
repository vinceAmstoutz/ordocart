import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Quantity', () {
    test('defaults to a single piece', () {
      expect(Quantity.single.amount, 1);
      expect(Quantity.single.unit, MeasurementUnit.piece);
    });

    test('rejects an amount of zero', () {
      expect(
        () => Quantity(0, MeasurementUnit.litre),
        throwsA(isA<NonPositiveQuantity>()),
      );
    });

    test('rejects a negative amount', () {
      expect(
        () => Quantity(-1, MeasurementUnit.litre),
        throwsA(isA<NonPositiveQuantity>()),
      );
    });
  });
}
