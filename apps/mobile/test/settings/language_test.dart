import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Language', () {
    testWidgets('starts in the language of the device', (tester) async {
      await pumpShoppingApp(tester, deviceLocale: const Locale('fr', 'FR'));

      expect(
        find.text("Touchez le micro et dites ce qu'il vous faut."),
        findsOneWidget,
      );
    });

    testWidgets('switches to the language the shopper picks', (tester) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('System'));
      await tester.tapAndSettle(find.text('Español').last);

      expect(find.text('Ajustes'), findsOneWidget);
    });

    testWidgets('says when the language picked cannot be saved', (
      tester,
    ) async {
      final database = AppDatabase.inMemory();
      await pumpShoppingApp(tester, database: database);
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.runAsync(
        () => database.customStatement('DROP TABLE preferences'),
      );

      await tester.tapAndSettle(find.text('System'));
      await tester.tapAndSettle(find.text('Deutsch').last);

      expect(find.text('This change could not be saved'), findsOneWidget);
    });

    testWidgets('offers the languages beside their title', (tester) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.byTooltip('Settings'));
      final tile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Language'),
          matching: find.byType(ListTile),
        ),
      );

      expect(tile.trailing, isA<DropdownButton<SpokenLocale?>>());
    });

    testWidgets('understands the shopper in their language', (tester) async {
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: ScriptedSpeech()..heard = 'deux pommes',
      );

      await tapMicrophone(tester);

      expect(find.text('2 Pommes'), findsOneWidget);
    });

    testWidgets('listens in the English of the device region', (tester) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('en', 'GB'),
        speech: speech,
      );

      await tapMicrophone(tester);

      expect(speech.listenedIn, SpokenLocale.englishUk);
    });

    testWidgets('listens in the English variant the shopper picks', (
      tester,
    ) async {
      final speech = ScriptedSpeech();
      await pumpShoppingApp(tester, speech: speech);
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('System'));
      await tester.tapAndSettle(find.text('English (UK)').last);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tapMicrophone(tester);

      expect(speech.listenedIn, SpokenLocale.englishUk);
    });

    testWidgets('follows the device when its language changes', (tester) async {
      await pumpShoppingApp(tester, deviceLocale: const Locale('fr', 'FR'));
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);

      tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
      await tester.pumpAndSettle();

      expect(
        find.text('Tippe auf das Mikrofon und sag, was du brauchst.'),
        findsOneWidget,
      );
    });

    testWidgets('goes back to the device language from the settings', (
      tester,
    ) async {
      await pumpShoppingApp(tester, deviceLocale: const Locale('fr', 'FR'));
      await tester.tapAndSettle(find.byTooltip('Réglages'));
      await tester.tapAndSettle(find.text('Système'));
      await tester.tapAndSettle(find.text('English (US)').last);

      await tester.tapAndSettle(find.text('English (US)'));
      await tester.tapAndSettle(find.text('System').last);

      expect(find.text('Réglages'), findsOneWidget);
    });
  });
}
