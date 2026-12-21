import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  group('Starting the app', () {
    testWidgets('shows it is reading the lists until they are read', (
      tester,
    ) async {
      await pumpShoppingApp(tester, settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byTooltip('Settings'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byTooltip('Settings'), findsOneWidget);
    });

    testWidgets('says the lists could not be read when the store fails', (
      tester,
    ) async {
      final database = AppDatabase.inMemory();
      await database.customStatement('DROP TABLE store_layouts');

      await pumpShoppingApp(tester, database: database);

      expect(find.text('Your lists could not be opened'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
