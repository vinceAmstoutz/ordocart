import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/layout.dart';
import 'package:ordocart/settings/settings_page.dart';
import 'package:ordocart/shop/shop_page.dart';
import 'package:ordocart/text_prompt.dart';
import 'package:ordocart/trip/item_tile.dart';
import 'package:ordocart/trip/list_title.dart';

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
          builder: (context, list) => Text(
            list == null ? strings.appTitle : strings.listTitle(list.name),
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
        child: BlocBuilder<ShoppingTripCubit, TripState>(
          builder: (context, trip) => trip.items.isEmpty
              ? Center(child: Text(strings.emptyTrip))
              : ListView(
                  padding: clearOfFloatingButton,
                  children: [for (final item in trip.items) ItemTile(item)],
                ),
        ),
      ),
      floatingActionButton: BlocSelector<ShoppingTripCubit, TripState, bool>(
        selector: (trip) => trip.isListening,
        builder: (context, isListening) => FloatingActionButton.extended(
          onPressed: isListening ? null : () => _listen(context),
          icon: const Icon(Icons.mic),
          label: Text(isListening ? strings.listening : strings.speak),
        ),
      ),
    );
  }

  Future<void> _listen(BuildContext context) =>
      context.read<ShoppingTripCubit>().listen(_language(context));

  Future<void> _type(BuildContext context) async {
    final trip = context.read<ShoppingTripCubit>();
    final language = _language(context);
    final strings = AppLocalizations.of(context);
    final typed = await TextPrompt.ask(
      context,
      title: strings.typeItems,
      fieldLabel: strings.items,
      confirmLabel: strings.add,
      read: (text) => text.trim().isEmpty ? null : text,
    );
    if (typed != null) await trip.type(typed, language);
  }

  SpokenLocale _language(BuildContext context) =>
      context.read<LanguageCubit>().state ?? SpokenLocale.englishUs;
}
