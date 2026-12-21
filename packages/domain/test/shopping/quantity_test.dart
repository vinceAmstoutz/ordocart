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

    test('rejects an endless amount', () {
      expect(
        () => Quantity(double.infinity, MeasurementUnit.piece),
        throwsA(isA<UnmeasurableQuantity>()),
      );
    });

    test('rejects an amount that is not a number', () {
      expect(
        () => Quantity(double.nan, MeasurementUnit.piece),
        throwsA(isA<UnmeasurableQuantity>()),
      );
    });

    test('refuses a sum too large to measure', () {
      expect(
        () => Quantity(
          double.maxFinite,
          MeasurementUnit.piece,
        ).plus(Quantity(double.maxFinite, MeasurementUnit.piece)),
        throwsA(isA<UnmeasurableQuantity>()),
      );
    });

    test('adds another amount measured in the same unit', () {
      final total = Quantity(
        2,
        MeasurementUnit.litre,
      ).plus(Quantity(3, MeasurementUnit.litre));

      expect(total.amount, 5);
      expect(total.unit, MeasurementUnit.litre);
    });

    test('refuses to add an amount measured in a different unit', () {
      expect(
        () => Quantity(
          2,
          MeasurementUnit.litre,
        ).plus(Quantity(3, MeasurementUnit.gram)),
        throwsA(isA<MismatchedUnits>()),
      );
    });

    test('names the units it could not add, in the order given', () {
      expect(
        () => Quantity(
          2,
          MeasurementUnit.litre,
        ).plus(Quantity(3, MeasurementUnit.gram)),
        throwsA(
          isA<MismatchedUnits>()
              .having((e) => e.left, 'left', MeasurementUnit.litre)
              .having((e) => e.right, 'right', MeasurementUnit.gram),
        ),
      );
    });

    test('equals another quantity with the same amount and unit', () {
      expect(
        Quantity(2, MeasurementUnit.litre),
        equals(Quantity(2, MeasurementUnit.litre)),
      );
    });

    test('differs from the same amount in another unit', () {
      expect(
        Quantity(2, MeasurementUnit.litre),
        isNot(equals(Quantity(2, MeasurementUnit.gram))),
      );
    });

    test('differs from another amount in the same unit', () {
      expect(
        Quantity(2, MeasurementUnit.litre),
        isNot(equals(Quantity(3, MeasurementUnit.litre))),
      );
    });

    test('hashes alike when equal, so it can key a map', () {
      expect(<Quantity>{
        Quantity(2, MeasurementUnit.litre),
        Quantity(2, MeasurementUnit.litre),
      }, hasLength(1));
    });
  });
}
