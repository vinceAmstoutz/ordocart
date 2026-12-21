import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:quick_actions_platform_interface/quick_actions_platform_interface.dart';

/// The launcher, keeping what it was offered and who to call back.
class _RecordingLauncher extends QuickActionsPlatform
    with MockPlatformInterfaceMixin {
  QuickActionHandler? handler;
  List<ShortcutItem> offered = <ShortcutItem>[];
  final List<String> types = <String>[];

  @override
  Future<void> initialize(QuickActionHandler handler) async =>
      this.handler = handler;

  @override
  Future<void> setShortcutItems(List<ShortcutItem> items) async {
    offered = items;
    types.addAll(items.map((item) => item.type));
  }
}

void main() {
  late _RecordingLauncher launcher;
  late AppDatabase database;

  setUp(() {
    QuickActionsPlatform.instance = launcher = _RecordingLauncher();
    database = AppDatabase.inMemory();
  });

  tearDown(() => database.close());

  test('offers a dictation shortcut under the given title', () async {
    await DeviceLauncherShortcuts(database)
        .offerDictation('Add by voice', () {});

    expect(launcher.offered.single.localizedTitle, 'Add by voice');
  });

  test('shows the dictation shortcut with a microphone', () async {
    await DeviceLauncherShortcuts(database)
        .offerDictation('Add by voice', () {});

    // The name of the app's drawable resource, not Android's default icon.
    expect(launcher.offered.single.icon, 'shortcut_dictate');
  });

  test('calls back when the dictation shortcut is used', () async {
    var dictated = 0;
    await DeviceLauncherShortcuts(database)
        .offerDictation('Add by voice', () => dictated++);

    launcher.handler!(launcher.offered.single.type);

    expect(dictated, 1);
  });

  test('ignores a shortcut it did not offer', () async {
    var dictated = 0;
    await DeviceLauncherShortcuts(database)
        .offerDictation('Add by voice', () => dictated++);

    launcher.handler!('something else');

    expect(dictated, 0);
  });

  test('offers the dictation shortcut under 128 random bits', () async {
    await DeviceLauncherShortcuts(database)
        .offerDictation('Add by voice', () {});

    // 16 bytes, base64url without padding: no other app can guess it.
    expect(
      launcher.offered.single.type,
      matches(RegExp(r'^dictate\.[A-Za-z0-9_-]{22}$')),
    );
  });

  test('ignores a launch under the type it used to offer', () async {
    var dictated = 0;
    await DeviceLauncherShortcuts(database)
        .offerDictation('Add by voice', () => dictated++);

    launcher.handler!('dictate');

    expect(dictated, 0);
  });

  test('offers the same shortcut after a restart', () async {
    await DeviceLauncherShortcuts(database).offerDictation('Speak', () {});
    final first = launcher.offered.single.type;

    var dictated = 0;
    await DeviceLauncherShortcuts(database)
        .offerDictation('Speak', () => dictated++);
    // A shortcut the launcher kept from the earlier run.
    launcher.handler!(first);

    expect(launcher.offered.single.type, first);
    expect(dictated, 1);
  });

  test('offers another shortcut on another install', () async {
    final other = AppDatabase.inMemory();
    addTearDown(other.close);
    await DeviceLauncherShortcuts(database).offerDictation('Speak', () {});
    final mine = launcher.offered.single.type;

    await DeviceLauncherShortcuts(other).offerDictation('Speak', () {});

    expect(launcher.offered.single.type, isNot(mine));
  });

  test('offers a single shortcut when first offered twice at once', () async {
    // The title is offered again as soon as the language is known.
    await Future.wait(<Future<void>>[
      DeviceLauncherShortcuts(database).offerDictation('Speak', () {}),
      DeviceLauncherShortcuts(database).offerDictation('Sprich', () {}),
    ]);
    await DeviceLauncherShortcuts(database).offerDictation('Speak', () {});

    expect(launcher.types.toSet(), hasLength(1));
  });
}
