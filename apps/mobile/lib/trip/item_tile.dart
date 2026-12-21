import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/aisle_picker.dart';
import 'package:ordocart/shop/shop_picker.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/text_prompt.dart';
import 'package:ordocart/trip/carried_item.dart';
import 'package:ordocart/trip/item_menu.dart';
import 'package:ordocart/trip/item_title.dart';

/// One thing to buy, with what the shopper can do about it.
class ItemTile extends StatelessWidget {
  /// Shows [item].
  const new(this.item, {super.key});

  /// The thing to buy.
  final ShoppingItem item;

  @override
  Widget build(BuildContext context) => LongPressDraggable<ShoppingItem>(
    // Held down, the item can be carried onto the card of another aisle.
    data: item,
    onDragStarted: () => CarriedItem.of(context).value = item,
    onDragEnd: (_) => CarriedItem.of(context).value = null,
    feedback: _Carried(item),
    childWhenDragging: Opacity(opacity: .4, child: _tile(context)),
    child: _tile(context),
  );

  Widget _tile(BuildContext context) {
    final trip = context.read<ShoppingTripCubit>();
    final deletes = context.watch<GestureCubit>().state == SwipeSide.left
        ? DismissDirection.endToStart
        : DismissDirection.startToEnd;
    final strings = AppLocalizations.of(context);
    final shops = context.watch<ShopCubit>().state;
    final shop = shops.active;
    final otherShops = [
      for (final candidate in shops.shops)
        if (candidate.id != shop?.id) candidate,
    ];
    final colors = Theme.of(context).colorScheme;
    // What a swipe in [direction] does, shown from the edge it uncovers.
    Widget swipeShown(DismissDirection direction) {
      final alignment = direction == DismissDirection.startToEnd
          ? Alignment.centerLeft
          : Alignment.centerRight;
      return direction == deletes
          ? _SwipeAction(
              icon: Icons.delete_outline,
              label: strings.remove,
              alignment: alignment,
              color: colors.errorContainer,
            )
          : _SwipeAction(
              icon: Icons.redo,
              label: strings.nextList,
              alignment: alignment,
              color: colors.tertiaryContainer,
            );
    }

    return Dismissible(
      key: ValueKey(item.id),
      // Carried over, the item stays on this list until the trip ends, so
      // it springs back; deleted, it goes.
      confirmDismiss: (direction) async {
        if (direction == deletes) return true;
        await trip.markNotStocked(item.id);
        return false;
      },
      onDismissed: (_) => _remove(context),
      background: swipeShown(DismissDirection.startToEnd),
      secondaryBackground: swipeShown(DismissDirection.endToStart),
      // What a swipe does, offered to a screen reader, which cannot swipe.
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: strings.remove): () => _remove(context),
          CustomSemanticsAction(label: strings.nextList): () =>
              trip.markNotStocked(item.id),
        },
        child: ListTile(
          // A notch denser than the default, so more of the list fits on the
          // screen while each line stays a full tap target.
          visualDensity: const VisualDensity(vertical: -2),
          leading: Checkbox(
            value: item.status == ItemStatus.inBasket,
            // A screen reader names the item, not just a bare tick box.
            semanticLabel: strings.itemTitle(item),
            onChanged: (ticked) =>
                ticked! ? trip.pickUp(item.id) : trip.reconsider(item.id),
          ),
          title: Text(strings.itemTitle(item)),
          subtitle: switch ([
            if (item.status == ItemStatus.unavailable) strings.notStocked,
            ?item.note,
          ]) {
            [] => null,
            final lines => Text(lines.join(' · ')),
          },
          trailing: ItemMenu(
            itemId: item.id,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: () => _correct(context),
                child: Text(strings.edit),
              ),
              PopupMenuItem(
                value: () => _note(context),
                child: Text(strings.addNote),
              ),
              PopupMenuItem(
                enabled: shop != null,
                value: () => _fileUnderAisle(context, shop!),
                child: Text(strings.fileUnder),
              ),
              PopupMenuItem(
                enabled: otherShops.isNotEmpty,
                value: () => _moveToShop(context, otherShops),
                child: Text(strings.moveToShop),
              ),
              // Flagged, it can be taken back: the shop had it after all.
              if (item.status == ItemStatus.unavailable)
                PopupMenuItem(
                  value: () => trip.reconsider(item.id),
                  child: Text(strings.inShopAfterAll),
                )
              else
                PopupMenuItem(
                  value: () => trip.markNotStocked(item.id),
                  child: Text(strings.notStocked),
                ),
              PopupMenuItem(
                value: () => _remove(context),
                child: Text(strings.remove),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Deletes the item, offering to put it back: a swipe is easy to make by
  /// mistake in a crowded aisle.
  Future<void> _remove(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final removal = await trip.remove(item.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.removedItem(strings.itemTitle(item))),
          // An offer to undo goes away on its own, as Android's do, rather
          // than covering the list until it is dismissed.
          persist: false,
          action: SnackBarAction(
            label: strings.undo,
            onPressed: () => trip.putBack(removal),
          ),
        ),
      );
  }

  Future<void> _correct(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = context.spokenLocale;
    final strings = AppLocalizations.of(context);
    final typed = await TextPrompt.ask(
      context,
      title: strings.edit,
      fieldLabel: strings.items,
      confirmLabel: strings.save,
      read: typedText,
      initialText: strings.itemText(item),
    );
    if (typed != null) await trip.correct(item.id, typed, language);
  }

  Future<void> _note(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final strings = AppLocalizations.of(context);
    final typed = await TextPrompt.ask(
      context,
      title: strings.addNote,
      fieldLabel: strings.note,
      confirmLabel: strings.save,
      // A blank note clears the one there was.
      read: (text) => text,
      initialText: item.note ?? '',
    );
    if (typed != null) await trip.note(item.id, typed);
  }

  Future<void> _moveToShop(
    BuildContext context,
    List<StoreLayout> otherShops,
  ) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = context.spokenLocale;
    final strings = AppLocalizations.of(context);
    final shop = await showDialog<StoreLayout>(
      context: context,
      builder: (_) => ShopPicker(title: strings.moveToShop, shops: otherShops),
    );
    if (shop != null) await trip.moveTo(item.id, shop.id, language);
  }

  Future<void> _fileUnderAisle(BuildContext context, StoreLayout shop) async {
    final trip = context.read<ShoppingTripCubit>();
    final aisle = await showDialog<StoreSection>(
      context: context,
      builder: (context) => AislePicker(shop),
    );
    if (aisle != null) await trip.fileUnder(item.id, aisle.id);
  }
}

/// What a swipe does, shown under the item as it slides away.
class _SwipeAction extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.alignment,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Alignment alignment;
  final Color color;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icon), const SizedBox(width: 8), Text(label)],
        ),
      ),
    ),
  );
}

/// The item as it is carried under the finger: lifted off the cards, and
/// on a dark phone, where a shadow does not show, drawn light to stand out.
class _Carried extends StatelessWidget {
  const new(this.item);

  final ShoppingItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Material(
      elevation: 6,
      color: dark ? theme.colorScheme.inverseSurface : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          AppLocalizations.of(context).itemTitle(item),
          style: dark
              ? TextStyle(color: theme.colorScheme.onInverseSurface)
              : null,
        ),
      ),
    );
  }
}
