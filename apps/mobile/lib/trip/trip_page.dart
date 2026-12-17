import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/layout.dart';
import 'package:ordocart/settings/settings_page.dart';
import 'package:ordocart/shop/shop_page.dart';
import 'package:ordocart/shop/shop_picker.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/text_prompt.dart';
import 'package:ordocart/trip/item_tile.dart';
import 'package:ordocart/trip/list_title.dart';
import 'package:ordocart/trip/shop_switcher.dart';

/// The list being shopped, in the order the shop is walked.
class TripPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: BlocSelector<ShoppingTripCubit, TripState, ShoppingList?>(
          selector: (trip) => trip.list,
          builder: (context, list) => list == null
              ? Text(strings.appTitle)
              : InkWell(
                  onTap: () => _rename(context, list),
                  child: Text(strings.listTitle(list.name)),
                ),
        ),
        actions: [
          IconButton(
            tooltip: strings.typeItems,
            icon: const Icon(Icons.keyboard),
            onPressed: () => _type(context),
          ),
          IconButton(
            tooltip: strings.shops,
            icon: const Icon(Icons.storefront),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const ShopPage())),
          ),
          IconButton(
            tooltip: strings.settings,
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
          IconButton(
            tooltip: strings.finishTrip,
            icon: const Icon(Icons.done_all),
            onPressed: () => context.read<ShoppingTripCubit>().finish(),
          ),
        ],
      ),
      body: BlocListener<ShopCubit, ShopState>(
        // The walking order follows the shop map, so re-walk the list
        // whenever the map changes.
        listener: (context, _) => context.read<ShoppingTripCubit>().load(),
        child: Column(
          children: [
            const ShopSwitcher(),
            Expanded(
              child: BlocBuilder<ShoppingTripCubit, TripState>(
                builder: (context, trip) => trip.items.isEmpty
                    ? Center(child: Text(strings.emptyTrip))
                    : ListView(
                        padding: clearOfFloatingButton,
                        children: [
                          for (final item in trip.items) ItemTile(item),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: BlocSelector<ShoppingTripCubit, TripState, bool>(
        selector: (trip) => trip.isListening,
        builder: (context, isListening) => FloatingActionButton.extended(
          onPressed: isListening
              ? context.read<ShoppingTripCubit>().stopListening
              : () => _listen(context),
          icon: Icon(isListening ? Icons.stop : Icons.mic),
          label: Text(isListening ? strings.listening : strings.speak),
        ),
      ),
    );
  }

  Future<void> _listen(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = context.spokenLocale;
    if (await _shopChosenFor(context)) await trip.listen(language);
  }

  /// Whether new items know their list: with several shops and no list yet,
  /// the shopper first says which shop the new list is for.
  Future<bool> _shopChosenFor(BuildContext context) async {
    final shops = context.read<ShopCubit>();
    if (context.read<ShoppingTripCubit>().state.list != null ||
        shops.state.shops.length < 2) {
      return true;
    }
    final strings = AppLocalizations.of(context);
    final chosen = await showDialog<StoreLayout>(
      context: context,
      builder: (_) =>
          ShopPicker(title: strings.whichShop, shops: shops.state.shops),
    );
    if (chosen == null) return false;
    await shops.choose(chosen.id);
    return true;
  }

  Future<void> _rename(BuildContext context, ShoppingList list) async {
    final trip = context.read<ShoppingTripCubit>();
    final strings = AppLocalizations.of(context);
    final name = await TextPrompt.ask(
      context,
      title: strings.renameList,
      fieldLabel: strings.listName,
      confirmLabel: strings.save,
      read: _listName,
      initialText: strings.listTitle(list.name),
    );
    if (name != null) await trip.rename(name);
  }

  static CustomListName? _listName(String text) {
    try {
      return CustomListName(text);
    } on BlankListName {
      return null;
    }
  }

  Future<void> _type(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = context.spokenLocale;
    final strings = AppLocalizations.of(context);
    if (!await _shopChosenFor(context)) return;
    if (!context.mounted) return;
    final typed = await TextPrompt.ask(
      context,
      title: strings.typeItems,
      fieldLabel: strings.items,
      confirmLabel: strings.add,
      read: typedText,
    );
    if (typed != null) await trip.type(typed, language);
  }
}
