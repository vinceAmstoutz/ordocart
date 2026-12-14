import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  group('SystemClock', () {
    test('reads the current time', () {
      final before = DateTime.now();

      final now = const SystemClock().now();

      expect(now.isBefore(before), isFalse);
      expect(now.isAfter(DateTime.now()), isFalse);
    });
  });
}
