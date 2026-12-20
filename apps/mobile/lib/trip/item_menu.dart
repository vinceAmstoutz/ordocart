import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

/// The item whose menu the shopper tapped on the home screen widget, until
/// that item's menu has opened in the app.
class OpenedItem extends InheritedWidget {
  /// Carries [opened] down to the items in [child].
  const new({required this.opened, required super.child, super.key});

  /// The item to open the menu of, or null.
  final ValueNotifier<Id<ShoppingItem>?> opened;

  /// The item to open the menu of, above [context], if any is carried.
  static ValueNotifier<Id<ShoppingItem>?>? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<OpenedItem>()?.opened;

  @override
  bool updateShouldNotify(OpenedItem oldWidget) => false;
}

/// The menu of what the shopper can do with [itemId], which opens by itself
/// when the item is opened from the home screen widget.
class ItemMenu extends StatefulWidget {
  /// Offers what [itemBuilder] builds for [itemId].
  const new({required this.itemId, required this.itemBuilder, super.key});

  /// The item it is the menu of.
  final Id<ShoppingItem> itemId;

  /// What it offers, each entry's value done once picked.
  final PopupMenuItemBuilder<VoidCallback> itemBuilder;

  @override
  State<ItemMenu> createState() => _ItemMenuState();
}

class _ItemMenuState extends State<ItemMenu> {
  final _button = GlobalKey<PopupMenuButtonState<VoidCallback>>();
  ValueNotifier<Id<ShoppingItem>?>? _opened;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _opened?.removeListener(_open);
    _opened = OpenedItem.of(context)?..addListener(_open);
    // Opened before this item was shown, as when the tap started the app.
    _open();
  }

  @override
  void dispose() {
    _opened?.removeListener(_open);
    super.dispose();
  }

  void _open() {
    if (_opened?.value != widget.itemId) return;
    _opened!.value = null;
    // Shown once laid out, scrolled into view first; the frame is asked
    // for, as nothing else may have changed on screen.
    WidgetsBinding.instance
      ..addPostFrameCallback(
        (_) =>
            Scrollable.ensureVisible(context)
                .then((_) => _button.currentState?.showButtonMenu()),
      )
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    key: _button,
    onSelected: (action) => action(),
    itemBuilder: widget.itemBuilder,
  );
}
