import 'package:application/application.dart';
import 'package:infrastructure/infrastructure.dart';

/// Builds every adapter and state machine the app runs on, by hand.
///
/// The one place that knows every package exists (ADR-0008). Everything else
/// receives its collaborators through its constructor.
final class CompositionRoot {
  /// Wires the app over [_database] and the microphone [speech].
  new({required AppDatabase database, required this.speech})
    : _database = database,
      lists = DriftShoppingLists(database),
      layouts = DriftStoreLayouts(database),
      memory = DriftSectionMemory(database),
      languageSettings = DriftLanguageSettings(database);

  /// Wires the app over the device's own store and microphone.
  new onDevice()
    : this(database: AppDatabase.onDevice(), speech: DeviceSpeechRecognizer());

  final AppDatabase _database;

  /// The microphone.
  final SpeechRecognizer speech;

  /// The stored shopping lists.
  final ShoppingListRepository lists;

  /// The stored shop layouts.
  final StoreLayoutRepository layouts;

  /// Where things were found, per shop.
  final SectionMemory memory;

  /// The chosen app language.
  final LanguageSettings languageSettings;

  /// The trip the shopper drives.
  ShoppingTripCubit trip() => ShoppingTripCubit(
    lists: lists,
    layouts: layouts,
    memory: memory,
    clock: SystemClock(),
    ids: UuidIdFactory(),
    speech: speech,
  );

  /// The language the app speaks and listens in.
  LanguageCubit language() => LanguageCubit(settings: languageSettings);

  /// Releases the store.
  Future<void> dispose() => _database.close();
}
