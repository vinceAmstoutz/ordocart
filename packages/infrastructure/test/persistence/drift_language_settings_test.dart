import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  late AppDatabase database;
  late DriftLanguageSettings settings;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    settings = DriftLanguageSettings(database);
  });

  tearDown(() => database.close());

  group('DriftLanguageSettings', () {
    test('remembers the language the shopper chose', () async {
      await settings.choose(SpokenLanguage.french);
      await settings.choose(SpokenLanguage.german);

      expect(await settings.chosen(), SpokenLanguage.german);
    });
  });
}
