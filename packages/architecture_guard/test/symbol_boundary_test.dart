import 'package:architecture_guard/architecture_guard.dart';
import 'package:test/test.dart';

void main() {
  group('SymbolBoundary', () {
    test('states a symbol with no allowed file as banned outright', () {
      final boundary = SymbolBoundary(symbol: 'getIt', allowedPaths: const []);

      expect(boundary.rule, 'getIt must not be used anywhere');
    });
  });
}
