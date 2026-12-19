import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/shop_picker.dart';

/// Whether new items know their list: with several shops and no list yet,
/// the shopper first says which shop the new list is for.
Future<bool> shopChosenFor(BuildContext context) async {
  final shops = context.read<ShopCubit>();
  final trip = context.read<ShoppingTripCubit>();
  if (trip.state.list != null || shops.state.shops.length < 2) {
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
  // The list is opened now, so the answer holds even if nothing is said.
  await trip.open();
  return true;
}
