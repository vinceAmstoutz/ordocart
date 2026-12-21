import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  late AppDatabase database;
  late DriftLanguageSettings settings;

  setUp(() {
    database = AppDatabase.inMemory();
    settings = DriftLanguageSettings(database);
  });

  tearDown(() => database.close());

  group('DriftLanguageSettings', () {
    test('remembers the language the shopper chose', () async {
      await settings.choose(SpokenLocale.frenchFrance);
      await settings.choose(SpokenLocale.germanGermany);

      expect(await settings.chosen(), SpokenLocale.germanGermany);
    });

    test('forgets the choice once the shopper follows the device', () async {
      await settings.choose(SpokenLocale.frenchFrance);

      await settings.forgetChoice();

      expect(await settings.chosen(), isNull);
    });

    test('follows the device when the language kept is one it does not '
        'know', () async {
      await database.customStatement(
        "INSERT INTO preferences VALUES ('language', 'klingon')",
      );

      expect(await settings.chosen(), isNull);
    });
  });
}
