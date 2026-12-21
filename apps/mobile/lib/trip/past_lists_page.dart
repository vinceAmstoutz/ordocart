import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/spoken_locale_of.dart';
import 'package:ordocart/trip/item_title.dart';
import 'package:ordocart/trip/list_title.dart';

/// The trips already finished, newest first, to look back on.
class PastListsPage extends StatefulWidget {
  /// Creates the page.
  const new({super.key});

  @override
  State<PastListsPage> createState() => _PastListsPageState();
}

class _PastListsPageState extends State<PastListsPage> {
  // Read once: the past does not change while it is looked at.
  late final Future<List<ShoppingList>> _past = context
      .read<ShoppingTripCubit>()
      .pastLists();

  /// Whether a past list is being put back: one at a time, as the page
  /// closes once it is.
  var _shoppingAgain = false;

  /// Puts [past] back on the list, then shows that list.
  Future<void> _shopAgain(ShoppingList past) async {
    // A second tap can come before the buttons are redrawn disabled.
    if (_shoppingAgain) return;
    setState(() => _shoppingAgain = true);
    try {
      await context.read<ShoppingTripCubit>().shopAgain(
        past,
        context.spokenLocale,
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _shoppingAgain = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.pastLists)),
      body: FutureBuilder<List<ShoppingList>>(
        future: _past,
        builder: (context, past) => switch (past.data) {
          // Nothing to say while the past is still being read.
          null => const SizedBox.shrink(),
          [] => Center(child: Text(strings.noPastLists)),
          final lists => ListView(
            children: [
              for (final list in lists)
                ListTile(
                  title: Text(strings.listTitle(list.name)),
                  subtitle: Text(list.items.map(strings.itemTitle).join(', ')),
                  trailing: IconButton(
                    tooltip: strings.shopAgain,
                    icon: const Icon(Icons.add_shopping_cart),
                    onPressed: _shoppingAgain ? null : () => _shopAgain(list),
                  ),
                ),
            ],
          ),
        },
      ),
    );
  }
}
