import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  late AppDatabase database;
  late DriftGestureSettings settings;

  setUp(() {
    database = AppDatabase.inMemory();
    settings = DriftGestureSettings(database);
  });

  tearDown(() => database.close());

  group('DriftGestureSettings', () {
    test('deletes on the left until the shopper picks a side', () async {
      expect(await settings.deleteSide(), SwipeSide.left);
    });

    test('remembers the side the shopper picked last', () async {
      await settings.deleteOn(SwipeSide.right);
      await settings.deleteOn(SwipeSide.left);
      await settings.deleteOn(SwipeSide.right);

      expect(await settings.deleteSide(), SwipeSide.right);
    });

    test('has shown no tour of the swipes on the first start', () async {
      expect(await settings.hasSeenSwipeTour(), isFalse);
    });

    test('remembers the tour of the swipes was seen', () async {
      await settings.sawSwipeTour();

      expect(await settings.hasSeenSwipeTour(), isTrue);
    });

    test('deletes on the left when the side kept is one it does not '
        'know', () async {
      await database.customStatement(
        "INSERT INTO preferences VALUES ('deleteSide', 'up')",
      );

      expect(await settings.deleteSide(), SwipeSide.left);
    });
  });
}
