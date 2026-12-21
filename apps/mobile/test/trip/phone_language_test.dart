import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/offered_shares.dart';
import '../support/recorded_shortcuts.dart';
import '../support/scripted_speech.dart';

void main() {
  group('On a phone set to French', () {
    testWidgets('the launcher shortcut listens in French', (tester) async {
      final speech = ScriptedSpeech()..pending = Completer();
      final shortcuts = RecordedShortcuts();
      await pumpShoppingApp(
        tester,
        speech: speech,
        shortcuts: shortcuts,
        deviceLocale: const Locale('fr', 'FR'),
      );

      shortcuts.dictate();
      await tester.pump();
      await tester.pump();

      expect(speech.listenedIn, SpokenLocale.frenchFrance);
      speech.pending!.complete(null);
    });

    testWidgets('a shortcut that opened the app listens in French', (
      tester,
    ) async {
      final speech = ScriptedSpeech()..pending = Completer();
      await pumpShoppingApp(
        tester,
        speech: speech,
        shortcuts: RecordedShortcuts(opened: true),
        deviceLocale: const Locale('fr', 'FR'),
      );

      expect(speech.listenedIn, SpokenLocale.frenchFrance);
      speech.pending!.complete(null);
    });

    testWidgets('shared text is read in French', (tester) async {
      final shares = OfferedShares();
      await pumpShoppingApp(
        tester,
        shares: shares,
        deviceLocale: const Locale('fr', 'FR'),
      );

      shares.share('- deux pommes');
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, '2 Pommes'), findsOneWidget);
    });

    testWidgets('text shared to open the app is read in French', (
      tester,
    ) async {
      await pumpShoppingApp(
        tester,
        shares: OfferedShares(opened: '- deux pommes'),
        deviceLocale: const Locale('fr', 'FR'),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ListTile, '2 Pommes'), findsOneWidget);
    });
  });
}
