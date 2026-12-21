import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/trip/swipe_tour.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Swipes', () {
    testWidgets('are explained on the first start', (tester) async {
      await pumpShoppingApp(tester, firstStart: true);

      expect(find.text('Swipe left to delete'), findsOneWidget);
    });

    testWidgets('are explained on the sides the shopper picked', (
      tester,
    ) async {
      await pumpShoppingApp(tester, firstStart: true);

      final gestures = tester
          .element(find.byType(SwipeTour))
          .read<GestureCubit>();
      await tester.runAsync(() => gestures.deleteOn(SwipeSide.right));
      await tester.pumpAndSettle();

      expect(find.text('Swipe right to delete'), findsOneWidget);
    });

    testWidgets('are explained only once', (tester) async {
      final root = await pumpShoppingApp(tester, firstStart: true);

      await tester.tapAndSettle(find.text('Got it'));

      expect(find.text('Swipe left to delete'), findsNothing);
      expect(await root.gestureSettings.hasSeenSwipeTour(), isTrue);
    });

    testWidgets('delete on the side the shopper picks', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('Swipe right'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);

      await tester.drag(find.text('Milk'), const Offset(600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Milk'), findsNothing);
    });

    testWidgets('say when the side picked cannot be saved', (tester) async {
      final database = AppDatabase.inMemory();
      await pumpShoppingApp(tester, database: database);
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.runAsync(
        () => database.customStatement('DROP TABLE preferences'),
      );

      await tester.tapAndSettle(find.text('Swipe right'));

      expect(find.text('This change could not be saved'), findsOneWidget);
    });

    testWidgets('show deleting on the side the shopper picks', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('Swipe right'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);

      final swipe = await tester.startGesture(
        tester.getCenter(find.text('Milk')),
      );
      await swipe.moveBy(const Offset(40, 0));
      await swipe.moveBy(const Offset(80, 0));
      await tester.pump();

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      await swipe.up();
    });
  });
}
