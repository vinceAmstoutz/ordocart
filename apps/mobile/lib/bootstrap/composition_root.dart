import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:infrastructure/infrastructure.dart';

/// Builds every adapter and state machine the app runs on, by hand.
///
/// The one place that knows every package exists (ADR-0008). Everything else
/// receives its collaborators through its constructor.
final class CompositionRoot {
  /// Wires the app over [_database], the microphone [speech], the share
  /// sheet [sharing] and [clock].
  new({
    required AppDatabase database,
    required this.speech,
    required this.shortcuts,
    required this.sharing,
    required this.homeScreen,
    required this.shares,
    required this.screen,
    required this.file,
    required this.speaker,
    required this.clock,
  }) : _database = database,
       lists = DriftShoppingLists(database),
       layouts = DriftStoreLayouts(database),
       memory = DriftSectionMemory(database),
       languageSettings = DriftLanguageSettings(database),
       gestureSettings = DriftGestureSettings(database);

  /// Wires the app over the device's own store and microphone.
  factory onDevice() {
    final database = AppDatabase.onDevice();
    return CompositionRoot(
      database: database,
      speech: DeviceSpeechRecognizer(),
      // The shortcut's secret type is kept in the store.
      shortcuts: DeviceLauncherShortcuts(database),
      sharing: DeviceTextSharing(),
      homeScreen: DeviceHomeScreenWidget(),
      shares: DeviceSharedTexts(),
      screen: DeviceScreenWake(),
      file: DeviceSnapshotFile(),
      speaker: DeviceSpeaker(),
      clock: SystemClock(),
    );
  }

  final AppDatabase _database;

  /// The microphone.
  final SpeechRecognizer speech;

  /// The launcher's shortcuts.
  final LauncherShortcuts shortcuts;

  /// The share sheet.
  final TextSharing sharing;

  /// The list widget on the home screen.
  final HomeScreenWidget homeScreen;

  /// Text other apps share to this one.
  final SharedTexts shares;

  /// The screen, kept on while shopping.
  final ScreenWake screen;

  /// The file lists are moved to another phone in.
  final SnapshotFile file;

  /// The voice that reads the list out.
  final Speaker speaker;

  /// The time of day.
  final Clock clock;

  /// The stored shopping lists.
  final ShoppingListRepository lists;

  /// The stored shop layouts.
  final StoreLayoutRepository layouts;

  /// Where things were found, per shop.
  final SectionMemory memory;

  /// The chosen app language.
  final LanguageSettings languageSettings;

  /// How the shopper swipes items away.
  final GestureSettings gestureSettings;

  /// The trip the shopper drives.
  ShoppingTripCubit trip() => ShoppingTripCubit(
    lists: lists,
    layouts: layouts,
    memory: memory,
    clock: clock,
    ids: UuidIdFactory(),
    catalogue: const ProductCatalogue(
      openFoodFactsAisles,
      brands: openFoodFactsBrands,
    ),
    speech: speech,
    shortcuts: shortcuts,
    sharing: sharing,
    homeScreen: homeScreen,
    shares: shares,
    screen: screen,
    speaker: speaker,
  );

  /// Moves the lists and shops to a file and back.
  TransferCubit transfer() => TransferCubit(
    lists: lists,
    layouts: layouts,
    memory: memory,
    file: file,
    transaction: DriftTransaction(_database),
    ids: UuidIdFactory(),
  );

  /// The shops the shopper has mapped.
  ShopCubit shop() =>
      ShopCubit(layouts: layouts, lists: lists, ids: UuidIdFactory());

  /// The language the app speaks and listens in.
  LanguageCubit language() => LanguageCubit(settings: languageSettings);

  /// How items are swiped away.
  GestureCubit gestures() => GestureCubit(settings: gestureSettings);

  /// The tour of the swipes, shown once.
  SwipeTourCubit swipeTour() => SwipeTourCubit(settings: gestureSettings);

  /// Releases the store.
  Future<void> dispose() => _database.close();
}
