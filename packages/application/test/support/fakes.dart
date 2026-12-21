/// In-memory implementations of the ports.
///
/// Real implementations rather than mocks: they behave like the thing they
/// stand in for, so a test that passes against them is evidence about the use
/// case rather than evidence about how the test was configured.
library;

import 'dart:async';

import 'package:application/application.dart';
import 'package:domain/domain.dart';

/// Shopping lists held in memory.
class InMemoryShoppingLists implements ShoppingListRepository {
  final Map<String, ShoppingList> _byId = <String, ShoppingList>{};

  /// A list whose writes fail, as a full disk would make them.
  Id<ShoppingList>? unwritable;

  /// Newest first, as stored: a list saved again keeps its place.
  @override
  Future<List<ShoppingList>> findAll() async =>
      _byId.values.toList(growable: false).reversed.toList(growable: false);

  @override
  Future<List<ShoppingList>> findOpen() async => _byId.values
      .where((list) => list.status == ListStatus.open)
      .toList(growable: false);

  /// What every write throws, as a database that went away would.
  Error? writeFailure;

  @override
  Future<void> save(ShoppingList list) async {
    if (writeFailure case final failure?) {
      throw failure;
    }
    _byId[list.id.value] = list;
  }

  @override
  Future<void> saveAll(List<ShoppingList> lists) async {
    // All or nothing, like a database transaction.
    if (lists.any((list) => list.id == unwritable)) {
      throw StateError('disk full');
    }
    for (final list in lists) {
      await save(list);
    }
  }

  @override
  Future<void> discard(
    Id<ShoppingList> discarded, {
    ShoppingList? keeping,
  }) async {
    _byId.remove(discarded.value);
    if (keeping != null) await save(keeping);
  }
}

/// Store layouts held in memory.
class InMemoryStoreLayouts implements StoreLayoutRepository {
  final Map<String, StoreLayout> _byId = <String, StoreLayout>{};
  String? _activeId;

  @override
  Future<void> activate(Id<StoreLayout> layoutId) async {
    _activeId = layoutId.value;
  }

  @override
  Future<List<StoreLayout>> findAll() async =>
      _byId.values.toList(growable: false);

  @override
  Future<StoreLayout?> findActive() async =>
      _activeId == null ? null : _byId[_activeId];

  @override
  Future<void> save(StoreLayout layout) async {
    _byId[layout.id.value] = layout;
  }

  @override
  Future<void> remove(Id<StoreLayout> layoutId) async {
    _byId.remove(layoutId.value);
  }
}

/// Remembered sections held in memory.
class InMemorySectionMemory implements SectionMemory {
  final Map<String, Id<StoreSection>> _byKey = <String, Id<StoreSection>>{};

  @override
  Future<Id<StoreSection>?> recall(
    ItemLabel label,
    Id<StoreLayout> layoutId,
  ) async => _byKey[_key(label, layoutId)];

  @override
  Future<void> remember(
    ItemLabel label,
    Id<StoreSection> sectionId,
    Id<StoreLayout> layoutId,
  ) async {
    _byKey[_key(label, layoutId)] = sectionId;
  }

  @override
  Future<List<RememberedAisle>> recallAll() async => [
    for (final MapEntry(:key, :value) in _byKey.entries)
      RememberedAisle(
        label: ItemLabel(key.split('::').last),
        sectionId: value,
        layoutId: Id<StoreLayout>(key.split('::').first),
      ),
  ];

  String _key(ItemLabel label, Id<StoreLayout> layoutId) =>
      '${layoutId.value}::${label.value.toLowerCase()}';
}

/// Changes to the in-memory stores made together: what work that fails
/// changed is undone, as a database rolls a transaction back.
class InMemoryTransaction implements Transaction {
  /// Creates the transaction over [_lists], [_layouts] and [_memory].
  new(this._lists, this._layouts, this._memory);

  final InMemoryShoppingLists _lists;
  final InMemoryStoreLayouts _layouts;
  final InMemorySectionMemory _memory;

  @override
  Future<T> run<T>(Future<T> Function() work) async {
    final lists = {..._lists._byId};
    final layouts = {..._layouts._byId};
    final active = _layouts._activeId;
    final memory = {..._memory._byKey};
    try {
      return await work();
    } on Object {
      _lists._byId
        ..clear()
        ..addAll(lists);
      _layouts._byId
        ..clear()
        ..addAll(layouts);
      _layouts._activeId = active;
      _memory._byKey
        ..clear()
        ..addAll(memory);
      rethrow;
    }
  }
}

/// A clock stopped at a chosen moment.
class FixedClock implements Clock {
  /// Creates a clock reading [_moment].
  const new(this._moment);

  final DateTime _moment;

  @override
  DateTime now() => _moment;
}

/// Identifiers handed out in order, so assertions can name them.
class SequentialIds implements IdFactory {
  int _next = 0;

  @override
  Id<T> create<T>() => Id<T>('id-${++_next}');
}

class InMemoryLanguageSettings implements LanguageSettings {
  SpokenLocale? _chosen;

  @override
  Future<SpokenLocale?> chosen() async => _chosen;

  @override
  Future<void> choose(SpokenLocale locale) async => _chosen = locale;

  @override
  Future<void> forgetChoice() async => _chosen = null;
}

/// A microphone that hears whatever the test says it heard.
/// Swipe preferences held in memory.
class InMemoryGestureSettings implements GestureSettings {
  SwipeSide? _deleteSide;

  @override
  Future<SwipeSide> deleteSide() async => _deleteSide ?? SwipeSide.left;

  @override
  Future<void> deleteOn(SwipeSide side) async => _deleteSide = side;

  bool _sawSwipeTour = false;

  @override
  Future<bool> hasSeenSwipeTour() async => _sawSwipeTour;

  @override
  Future<void> sawSwipeTour() async => _sawSwipeTour = true;
}

class ScriptedSpeech implements SpeechRecognizer {
  String? heard;

  /// When set, the listen lasts until the test completes it.
  Completer<String?>? talking;
  Exception? failure;
  SpokenLocale? listenedIn;
  bool stopped = false;

  @override
  Future<String?> listen(SpokenLocale locale) async {
    listenedIn = locale;
    if (failure case final Exception failure) {
      throw failure;
    }
    if (talking case final Completer<String?> talking) {
      return await talking.future;
    }
    return heard;
  }

  @override
  Future<void> stop() async => stopped = true;
}

/// A launcher that keeps the shortcut it was offered, for the test to use.
class RecordedShortcuts implements LauncherShortcuts {
  /// The title of the dictation shortcut, once offered.
  String? title;

  /// What the shortcut does when used.
  void Function()? onDictate;

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async {
    this.title = title;
    this.onDictate = onDictate;
  }
}

/// A share sheet that keeps what it was handed instead of showing it.
class RecordedSharing implements TextSharing {
  /// Every text shared, in order.
  final List<String> shared = <String>[];

  @override
  Future<void> share(String text) async => shared.add(text);
}

/// A file the shopper would pick, kept in memory instead of on the phone.
class KeptFile implements SnapshotFile {
  /// What was last saved, if anything.
  Snapshot? saved;

  /// What the shopper picks when asked to open a file; null as if they
  /// backed out.
  Snapshot? picked;

  /// Whether the shopper backs out of naming the file to save.
  bool backsOut = false;

  /// What saving or opening throws, as a full disk or a foreign file would.
  Exception? failure;

  /// Holds saving and opening until completed, as the file dialogs do while
  /// the shopper picks.
  Completer<void>? dialog;

  /// How many times the shopper was asked to pick a file.
  int asked = 0;

  @override
  Future<bool> save(Snapshot snapshot) async {
    await _pick();
    if (backsOut) return false;
    saved = snapshot;
    return true;
  }

  @override
  Future<Snapshot?> open() async {
    await _pick();
    return picked;
  }

  Future<void> _pick() async {
    asked++;
    await dialog?.future;
    if (failure case final failure?) throw failure;
  }
}

/// A voice that keeps what it was asked to say instead of saying it.
class RecordedSpeaker implements Speaker {
  /// Everything said, in order, with the language it was said in.
  final List<(String, SpokenLocale)> said = <(String, SpokenLocale)>[];

  @override
  Future<void> speak(String text, SpokenLocale locale) async =>
      said.add((text, locale));
}

/// A home screen widget that keeps what it was given instead of drawing it.
class RecordedHomeScreen implements HomeScreenWidget {
  /// Every list shown, in order.
  final List<HomeScreenList> shown = <HomeScreenList>[];

  /// What a tap on the widget's microphone does, once offered.
  void Function()? onDictate;

  /// What a tap on an item's menu on the widget does, once listened to.
  void Function(String id)? _onOpened;

  @override
  void onItemOpened(void Function(String id) opened) => _onOpened = opened;

  /// Taps the menu of the item [id] on the widget.
  void open(String id) => _onOpened!(id);

  /// The ids of what was ticked on the widget, not yet taken by the app.
  final List<String> ticked = <String>[];

  @override
  Future<List<String>> tickedIds() async => [...ticked];

  @override
  Future<void> forgetTicked(List<String> ids) async =>
      ticked.removeWhere(ids.contains);

  @override
  Future<void> show(HomeScreenList list) async => shown.add(list);

  @override
  Future<void> offerDictation(String title, void Function() onDictate) async =>
      this.onDictate = onDictate;
}

/// Text shared to the app, handed over when the test says.
class OfferedShares implements SharedTexts {
  void Function(String text)? _onShared;

  @override
  void listen(void Function(String text) onShared) => _onShared = onShared;

  /// Shares [text] to the app, as another app's share sheet would.
  void share(String text) => _onShared!(text);
}

/// A screen that keeps every request to stay on or sleep, in order.
class RecordedScreen implements ScreenWake {
  /// Each request, `true` to stay on.
  final List<bool> requests = <bool>[];

  @override
  Future<void> keepAwake({required bool awake}) async => requests.add(awake);
}
