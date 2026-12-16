import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/aisle_picker.dart';
import 'package:ordocart/shop/section_title.dart';
import 'package:ordocart/shop/shop_picker.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/text_prompt.dart';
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
    final shops = context.watch<ShopCubit>().state;
    final shop = shops.active;
    final otherShops = [
      for (final candidate in shops.shops)
        if (candidate.id != shop?.id) candidate,
    ];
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
            value: () => _correct(context),
            child: Text(strings.edit),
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

  Future<void> _correct(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = context.spokenLocale;
    final strings = AppLocalizations.of(context);
    final typed = await TextPrompt.ask(
      context,
      title: strings.edit,
      fieldLabel: strings.items,
      confirmLabel: strings.save,
      read: (text) => _namesOneProduct(text, language) ? text : null,
      initialText: strings.itemTitle(item),
    );
    if (typed != null) await trip.correct(item.id, typed, language);
  }

  /// An edit changes one item, so it must not name several products.
  static bool _namesOneProduct(String text, SpokenLocale locale) =>
      const UtteranceParser()
          .parse(Utterance(text: text, language: locale.language))
          .length ==
      1;

  Future<void> _moveToShop(
    BuildContext context,
    List<StoreLayout> otherShops,
  ) async {
    final trip = context.read<ShoppingTripCubit>();
    final strings = AppLocalizations.of(context);
    final shop = await showDialog<StoreLayout>(
      context: context,
      builder: (_) => ShopPicker(title: strings.moveToShop, shops: otherShops),
    );
    if (shop != null) await trip.moveTo(item.id, shop.id);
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
