import 'dart:async';

import 'package:application/src/ports/clock.dart';
import 'package:application/src/ports/home_screen_widget.dart';
import 'package:application/src/ports/id_factory.dart';
import 'package:application/src/ports/launcher_shortcuts.dart';
import 'package:application/src/ports/screen_wake.dart';
import 'package:application/src/ports/section_memory.dart';
import 'package:application/src/ports/shared_texts.dart';
import 'package:application/src/ports/shopping_list_repository.dart';
import 'package:application/src/ports/speaker.dart';
import 'package:application/src/ports/speech_recognizer.dart';
import 'package:application/src/ports/store_layout_repository.dart';
import 'package:application/src/ports/text_sharing.dart';
import 'package:application/src/state/serial_queue.dart';
import 'package:application/src/state/trip_state.dart';
import 'package:application/src/usecases/add_shared_text.dart';
import 'package:application/src/usecases/add_spoken_items.dart';
import 'package:application/src/usecases/close_trip.dart';
import 'package:application/src/usecases/correct_item.dart';
import 'package:application/src/usecases/file_item_under_section.dart';
import 'package:application/src/usecases/file_unfiled_items.dart';
import 'package:application/src/usecases/item_action.dart';
import 'package:application/src/usecases/mark_item_not_stocked.dart';
import 'package:application/src/usecases/move_item_to_shop.dart';
import 'package:application/src/usecases/note_item.dart';
import 'package:application/src/usecases/obey_spoken_command.dart';
import 'package:application/src/usecases/open_list.dart';
import 'package:application/src/usecases/open_lists.dart';
import 'package:application/src/usecases/past_lists.dart';
import 'package:application/src/usecases/pick_up_item.dart';
import 'package:application/src/usecases/put_item_back.dart';
import 'package:application/src/usecases/reconsider_item.dart';
import 'package:application/src/usecases/remove_item.dart';
import 'package:application/src/usecases/rename_list.dart';
import 'package:application/src/usecases/reopen_trip.dart';
import 'package:application/src/usecases/shop_again.dart';
import 'package:application/src/usecases/suggest_items.dart';
import 'package:application/src/usecases/take_back_share.dart';
import 'package:application/src/usecases/walk_the_list.dart';
import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

/// The shopping trip as the shopper drives it: talking items onto the list
/// and dealing with each one in the aisle.
final class ShoppingTripCubit extends Cubit<TripState> {
  /// Creates the trip over the stores it reads and writes.
  new({
    required ShoppingListRepository lists,
    required StoreLayoutRepository layouts,
    required SectionMemory memory,
    required Clock clock,
    required IdFactory ids,
    required ProductCatalogue catalogue,
    required this._speech,
    required this._shortcuts,
    required this._sharing,
    required this._homeScreen,
    required this._shares,
    required this._screen,
    required this._speaker,
  }) : _lists = lists,
       _layouts = layouts,
       _closeTrip = CloseTrip(
         lists: lists,
         layouts: layouts,
         clock: clock,
         ids: ids,
       ),
       _fileUnder = FileItemUnderSection(
         lists: lists,
         layouts: layouts,
         memory: memory,
       ),
       _fileUnfiled = FileUnfiledItems(
         lists: lists,
         layouts: layouts,
         memory: memory,
         catalogue: catalogue,
       ),
       _pickUp = PickUpItem(lists: lists),
       _correct = CorrectItem(
         lists: lists,
         layouts: layouts,
         ids: ids,
         memory: memory,
         catalogue: catalogue,
       ),
       _rename = RenameList(lists: lists, layouts: layouts),
       _moveToShop = MoveItemToShop(
         lists: lists,
         layouts: layouts,
         memory: memory,
         catalogue: catalogue,
         clock: clock,
         ids: ids,
       ),
       _remove = RemoveItem(lists: lists),
       _note = NoteItem(lists: lists),
       _putBack = PutItemBack(lists: lists),
       _reopen = ReopenTrip(lists: lists),
       _suggest = SuggestItems(lists: lists),
       _takeBackShare = TakeBackShare(lists: lists),
       _past = PastLists(lists: lists),
       _shopAgain = ShopAgain(
         lists: lists,
         layouts: layouts,
         memory: memory,
         catalogue: catalogue,
         clock: clock,
         ids: ids,
       ),
       _reconsider = ReconsiderItem(lists: lists),
       _markNotStocked = MarkItemNotStocked(lists: lists),
       _walk = WalkTheList(lists: lists, layouts: layouts),
       _openList = OpenList(
         lists: lists,
         layouts: layouts,
         clock: clock,
         ids: ids,
       ),
       _add = AddSpokenItems(
         lists: lists,
         layouts: layouts,
         memory: memory,
         clock: clock,
         ids: ids,
         catalogue: catalogue,
       ),
       super(const TripState.loading()) {
    _addSharedText = AddSharedText(lists: lists, layouts: layouts, add: _add);
    _obey = ObeySpokenCommand(
      lists: lists,
      layouts: layouts,
      catalogue: catalogue,
      add: _add,
    );
  }

  final SerialQueue _serial = SerialQueue();
  final ShoppingListRepository _lists;
  final StoreLayoutRepository _layouts;
  final SpeechRecognizer _speech;
  final LauncherShortcuts _shortcuts;
  final TextSharing _sharing;
  final HomeScreenWidget _homeScreen;
  final SharedTexts _shares;
  final ScreenWake _screen;
  final Speaker _speaker;

  /// Whether the screen is kept on: while shopping, from the first item in
  /// the basket until nothing is left to find.
  var _awake = false;

  @override
  void onChange(Change<TripState> change) {
    super.onChange(change);
    final items = change.nextState.items;
    final shopping =
        items.any((item) => item.status == ItemStatus.inBasket) &&
        items.any((item) => item.status == ItemStatus.pending);
    if (shopping == _awake) return;
    _awake = shopping;
    unawaited(_screen.keepAwake(awake: shopping));
  }

  final WalkTheList _walk;
  final OpenList _openList;
  final AddSpokenItems _add;
  late final ObeySpokenCommand _obey;
  late final AddSharedText _addSharedText;
  final PickUpItem _pickUp;
  final CorrectItem _correct;
  final RenameList _rename;
  final MoveItemToShop _moveToShop;
  final CloseTrip _closeTrip;
  final FileItemUnderSection _fileUnder;
  final FileUnfiledItems _fileUnfiled;
  final RemoveItem _remove;
  final NoteItem _note;
  final PutItemBack _putBack;
  final ReopenTrip _reopen;
  final SuggestItems _suggest;
  final TakeBackShare _takeBackShare;
  final PastLists _past;
  final ShopAgain _shopAgain;
  final ReconsiderItem _reconsider;
  final MarkItemNotStocked _markNotStocked;

  /// Whether the microphone is on, whatever else is shown meanwhile.
  bool _microphoneOn = false;

  /// Reads the list being shopped.
  Future<void> load() => _load();

  Future<void> _load({
    bool heardNothing = false,
    MicrophoneTrouble? microphoneTrouble,
  }) async {
    final shop = await _layouts.findActive();
    final list = await _lists.openFor(shop?.id);
    emit(
      TripState(
        list: list,
        items: await _walk(),
        suggestions: await _suggest(list),
        // A change made while the shopper talks leaves the microphone on.
        isListening: _microphoneOn,
        heardNothing: heardNothing,
        microphoneTrouble: microphoneTrouble,
      ),
    );
  }

  /// Opens the list of the shop being walked, empty for now, so the shop
  /// picked for a new list is kept until something is said.
  Future<void> open() => _serial.run(() async {
    await _openList();
    await load();
  });

  /// Listens to the shopper in [locale] and puts what they said on the
  /// list, opening one when none is being shopped.
  Future<void> listen(SpokenLocale locale) async {
    _microphoneOn = true;
    emit(state.listening());
    String? heard;
    MicrophoneTrouble? trouble;
    try {
      heard = await _speech.listen(locale);
    } on MicrophoneUnavailable catch (unavailable) {
      trouble = unavailable.trouble;
    } on Exception {
      // A failure must not leave the button stuck listening.
      trouble = MicrophoneTrouble.failed;
    } finally {
      _microphoneOn = false;
    }
    try {
      // A recogniser may write down silence as blanks: nothing was heard.
      await (trouble != null
          ? _load(microphoneTrouble: trouble)
          : heard == null || heard.trim().isEmpty
          ? _load(heardNothing: true)
          : _answerOrType(heard, locale));
    } finally {
      // Whatever went wrong listing it, the microphone is no longer on.
      if (state.isListening) {
        emit(state.notListening());
      }
    }
  }

  /// Files what waited for its aisle, the shop map having changed, and
  /// re-walks the list.
  Future<void> fileUnfiled(SpokenLocale locale) => _serial.run(() async {
    await _fileUnfiled(locale.language);
    await load();
  });

  /// Does what the shopper typed in [locale]: puts it on the list, opening
  /// one when none is being shopped, or removes or ticks off what they name
  /// after "remove" or "got". Typing, the shopper separates the things they
  /// list themselves, so "rice cakes" stays one item.
  Future<void> type(String text, SpokenLocale locale) =>
      _do(Utterance(text: text, language: locale.language, typed: true));

  /// Does what the shopper typed or said.
  Future<void> _do(Utterance utterance) => _serial.run(() async {
    await _obey(utterance);
    await load();
  });

  /// Answers aloud what the shopper [heard] asks, "What's left?", so they
  /// can keep their eyes on the shelves; anything else is done as said.
  /// Only a spoken question is answered: typed, it is listed as written.
  Future<void> _answerOrType(String heard, SpokenLocale locale) {
    final said = Utterance(text: heard, language: locale.language);
    if (SpokenCommand.of(said).intent != SpokenIntent.readOut) {
      return _do(said);
    }
    return _serial.run(() async {
      final answer = whatIsLeft;
      if (answer == null) return;
      await _speaker.speak(
        answer([
          for (final item in state.items)
            if (item.status == ItemStatus.pending) item,
        ]),
        locale,
      );
    });
  }

  /// How to say what is left to find when the shopper asks, in the app's
  /// language, which the app knows and this does not; until told, nothing
  /// is said.
  String Function(List<ShoppingItem> left)? whatIsLeft;

  /// Offers the launcher a shortcut, and the home screen widget a
  /// microphone, titled [title], that start listening in [locale], so a
  /// thought can be listed without opening the app first.
  ///
  /// Listening waits for [ready], which settles first what it needs, such as
  /// the shop a new list is for, and listens only if it says so.
  Future<void> offerDictation(
    String title,
    SpokenLocale locale, {
    required Future<bool> Function() ready,
  }) async {
    Future<void> dictate() async {
      if (await ready()) await listen(locale);
    }

    await _shortcuts.offerDictation(title, dictate);
    await _homeScreen.offerDictation(title, dictate);
  }

  /// Puts on the list, in [locale], what other apps share as text, one
  /// thing per line, once [ready] settled what it needs, such as the shop a
  /// new list is for, and hands what changed to [onAdded], for
  /// [takeBackShare] to undo it.
  void acceptShares(
    SpokenLocale locale, {
    required Future<bool> Function() ready,
    void Function(SharedAddition addition)? onAdded,
  }) => _shares.listen((text) async {
    if (!await ready()) return;
    final addition = await _addShared(text, locale);
    if (addition != null) onAdded?.call(addition);
  });

  /// Puts on the list what [text] names, read in [locale].
  Future<SharedAddition?> _addShared(String text, SpokenLocale locale) =>
      _serial.run(() async {
        final addition = await _addSharedText(text, locale.language);
        await load();
        return addition;
      });

  /// Undoes [addition]: the list is as it was before the share.
  Future<void> takeBackShare(SharedAddition addition) => _serial.run(() async {
    await _takeBackShare(addition);
    await load();
  });

  /// Shows [list], what is left to find, on the home screen widget.
  Future<void> showOnHomeScreen(HomeScreenList list) => _homeScreen.show(list);

  /// Offers [text], the list as the shopper reads it, to another app.
  Future<void> share(String text) => _sharing.share(text);

  /// Stops the microphone: what was heard so far is listed.
  Future<void> stopListening() => _speech.stop();

  /// Corrects [itemId] to what the shopper typed in [locale].
  Future<void> correct(
    Id<ShoppingItem> itemId,
    String text,
    SpokenLocale locale,
  ) => _serial.run(() async {
    await _correct(
      itemId,
      Utterance(text: text, language: locale.language, typed: true),
    );
    await load();
  });

  /// Calls the open list [name] from now on.
  Future<void> rename(CustomListName name) => _serial.run(() async {
    await _rename(name);
    await load();
  });

  /// Moves [itemId] to the list of the shop [shopId].
  Future<void> moveTo(
    Id<ShoppingItem> itemId,
    Id<StoreLayout> shopId,
    SpokenLocale locale,
  ) => _serial.run(() async {
    await _moveToShop(itemId, shopId, locale.language);
    await load();
  });

  /// Ticks [itemId] off: it is in the basket.
  Future<void> pickUp(Id<ShoppingItem> itemId) => _act(_pickUp, itemId);

  /// Hands each item whose menu the shopper taps on the home screen widget
  /// to [open].
  void openFromHomeScreen(void Function(Id<ShoppingItem> itemId) open) =>
      _homeScreen.onItemOpened((id) => open(Id<ShoppingItem>(id)));

  /// Ticks off what the shopper ticked on the home screen widget while the
  /// app was away.
  Future<void> tickWhatWasTickedOnHomeScreen() async {
    final ticked = await _homeScreen.tickedIds();
    for (final id in ticked) {
      try {
        await pickUp(Id<ShoppingItem>(id));
      } on NoListBeingShopped {
        // Removed or finished since: nothing left to tick off.
      }
    }
    // Only once ticked off here: a failure leaves them for the next time.
    if (ticked.isNotEmpty) await _homeScreen.forgetTicked(ticked);
  }

  /// Flags [itemId] as missing from the shop, to carry it to the next list.
  Future<void> markNotStocked(Id<ShoppingItem> itemId) =>
      _act(_markNotStocked, itemId);

  /// Puts [itemId] back among the things still to find.
  Future<void> reconsider(Id<ShoppingItem> itemId) => _act(_reconsider, itemId);

  /// Takes [itemId] off the list: it was a mistake. Returns what was taken
  /// off, for [putBack] to undo it.
  Future<Removal> remove(Id<ShoppingItem> itemId) => _serial.run(() async {
    final removal = await _remove(itemId);
    await load();
    return removal;
  });

  /// Undoes [removal]: the item goes back where it was.
  Future<void> putBack(Removal removal) => _serial.run(() async {
    await _putBack(removal);
    await load();
  });

  /// Files [itemId] under the aisle [sectionId] of the shop being walked.
  Future<void> fileUnder(Id<ShoppingItem> itemId, Id<StoreSection> sectionId) =>
      _serial.run(() async {
        await _fileUnder(itemId, sectionId);
        await load();
      });

  /// Keeps [note] on [itemId], such as a brand or a size; a blank one
  /// clears it.
  Future<void> note(Id<ShoppingItem> itemId, String note) =>
      _serial.run(() async {
        await _note(itemId, note);
        await load();
      });

  /// Ends the trip: the list is closed and whatever the shop lacked is
  /// carried to a new one. Returns what was done, for [reopen] to undo it.
  ///
  /// Asked again before it is done, as by a second tap, it is not done
  /// twice: that would finish the list the leftovers were just carried to.
  Future<FinishedTrip> finish() => _finishing ??= _serial
      .run(() async {
        final trip = await _closeTrip();
        await load();
        return trip;
      })
      .whenComplete(() => _finishing = null);

  /// The trip being finished, while it is.
  Future<FinishedTrip>? _finishing;

  /// Undoes finishing [trip]: its list is open again, as it was.
  Future<void> reopen(FinishedTrip trip) => _serial.run(() async {
    await _reopen(trip);
    await load();
  });

  /// Puts the suggested [label] on the list, read in [locale], unless it is
  /// no longer suggested: tapped twice, it is put on once.
  Future<void> addSuggestion(ItemLabel label, SpokenLocale locale) =>
      _serial.run(() async {
        if (!state.suggestions.contains(label)) return;
        await _add(Utterance(text: label.value, language: locale.language));
        await load();
      });

  /// The trips already finished, newest first.
  Future<List<ShoppingList>> pastLists() => _past();

  /// Puts what the finished trip [past] held back on the list being shopped,
  /// filed where the shop keeps it, reading names in [locale].
  ///
  /// Asked again before it is done, as by a second tap, it is not done
  /// twice: every quantity would be doubled.
  Future<void> shopAgain(ShoppingList past, SpokenLocale locale) =>
      _shoppingAgain ??= _serial
          .run(() async {
            await _shopAgain(past, locale.language);
            await load();
          })
          .whenComplete(() => _shoppingAgain = null);

  /// A past list being put back on the list, while it is.
  Future<void>? _shoppingAgain;

  Future<void> _act(ItemAction action, Id<ShoppingItem> itemId) =>
      _serial.run(() async {
        await action(itemId);
        await load();
      });
}
