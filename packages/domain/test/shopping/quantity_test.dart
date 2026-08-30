import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Quantity', () {
    test('defaults to a single piece', () {
      expect(Quantity.single.amount, 1);
      expect(Quantity.single.unit, MeasurementUnit.piece);
    });
  });
}
