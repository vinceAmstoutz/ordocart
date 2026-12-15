import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/aisle_picker.dart';
import 'package:ordocart/shop/section_title.dart';
import 'package:ordocart/trip/item_title.dart';

/// One thing to buy, with what the shopper can do about it.
class ItemTile extends StatelessWidget {
  /// Shows [item].
  const new(this.item, {super.key});

  /// The thing to buy.
  final ShoppingItem item;

  @override
  Widget build(BuildContext context) {
    final trip = context.read<ShoppingTripCubit>();
    final strings = AppLocalizations.of(context);
    final shop = context.watch<ShopCubit>().state.active;
    return ListTile(
      leading: Checkbox(
        value: item.status == ItemStatus.inBasket,
        onChanged: (ticked) =>
            ticked! ? trip.pickUp(item.id) : trip.reconsider(item.id),
      ),
      title: Text(strings.itemTitle(item)),
      subtitle: switch (_note(strings, shop)) {
        final String note => Text(note),
        null => null,
      },
      trailing: PopupMenuButton<VoidCallback>(
        onSelected: (action) => action(),
        itemBuilder: (context) => [
          PopupMenuItem(
            enabled: shop != null,
            value: () => _fileUnderAisle(context, shop!),
            child: Text(strings.fileUnder),
          ),
          PopupMenuItem(
            value: () => trip.markNotStocked(item.id),
            child: Text(strings.notStocked),
          ),
          PopupMenuItem(
            value: () => trip.remove(item.id),
            child: Text(strings.remove),
          ),
        ],
      ),
    );
  }

  /// What the shopper should know about the item besides its name.
  String? _note(AppLocalizations strings, StoreLayout? shop) {
    if (item.status == ItemStatus.unavailable) return strings.notStocked;
    final aisle = shop?.sections
        .where((section) => section.id == item.sectionId)
        .firstOrNull;
    return aisle == null ? null : strings.sectionTitle(aisle);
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
