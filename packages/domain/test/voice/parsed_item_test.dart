import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('ParsedItem', () {
    test('equals another with the same label and quantity', () {
      expect(
        ParsedItem(label: ItemLabel('milk'), quantity: Quantity.single),
        equals(ParsedItem(label: ItemLabel('milk'), quantity: Quantity.single)),
      );
    });

    test('hashes alike when equal, so it can key a map', () {
      expect(<ParsedItem>{
        ParsedItem(label: ItemLabel('milk'), quantity: Quantity.single),
        ParsedItem(label: ItemLabel('milk'), quantity: Quantity.single),
      }, hasLength(1));
    });
  });
}
