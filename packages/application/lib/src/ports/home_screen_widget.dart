import 'package:application/src/ports/launcher_shortcuts.dart';
import 'package:meta/meta.dart';

/// A widget on the device's home screen showing what is left to find, with a
/// microphone that starts dictating as the launcher shortcut does.
abstract interface class HomeScreenWidget implements LauncherShortcuts {
  /// Shows [list], what is left to find.
  Future<void> show(HomeScreenList list);

  /// Hands the id of each item whose menu the shopper taps on the widget to
  /// [opened]; a later call replaces it.
  void onItemOpened(void Function(String id) opened);

  /// The ids of what the shopper ticked on the widget since last asked,
  /// oldest first, each handed over once.
  Future<List<String>> takeTicked();

  /// Forgets that [ids] were ticked on the widget, keeping any box ticked
  /// since.
  Future<void> forgetTicked(List<String> ids);
}

/// What the home screen widget shows, worded in the app's language.
@immutable
final class HomeScreenList {
  /// Shows [title] above [items], or [empty] and [emptyHint] without any.
  const new({
    required this.title,
    required this.items,
    required this.empty,
    required this.emptyHint,
  });

  /// The list's name.
  final String title;

  /// What is left to find, in the list's order.
  final List<HomeScreenItem> items;

  /// What the widget says once nothing is left to find.
  final String empty;

  /// What it suggests doing then.
  final String emptyHint;
}

/// One thing left to find on the home screen widget.
@immutable
final class HomeScreenItem {
  /// Shows [text] for the item [id], its box and menu called [tick] and
  /// [menu] by a screen reader.
  const new({
    required this.id,
    required this.text,
    required this.tick,
    required this.menu,
  });

  /// The item's id, handed back when it is ticked or opened.
  final String id;

  /// The item as the shopper reads it: "2 Bread".
  final String text;

  /// What a screen reader calls its box.
  final String tick;

  /// What a screen reader calls its menu.
  final String menu;
}
