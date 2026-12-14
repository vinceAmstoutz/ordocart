import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

class _Thing;

void main() {
  group('UuidIdFactory', () {
    test('allocates a different identifier every time', () {
      final ids = UuidIdFactory();

      expect(ids.create<_Thing>(), isNot(equals(ids.create<_Thing>())));
    });
  });
}
