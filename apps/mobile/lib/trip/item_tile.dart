import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/generated/app_localizations.dart';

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
    return ListTile(
      leading: Checkbox(
        value: item.status == ItemStatus.inBasket,
        onChanged: (ticked) =>
            ticked! ? trip.pickUp(item.id) : trip.reconsider(item.id),
      ),
      title: Text(item.label.value),
      subtitle: item.status == ItemStatus.unavailable
          ? Text(strings.notStocked)
          : null,
      trailing: PopupMenuButton<VoidCallback>(
        onSelected: (action) => action(),
        itemBuilder: (context) => [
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
}
