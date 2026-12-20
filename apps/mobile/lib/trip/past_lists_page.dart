import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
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

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.pastLists)),
      body: FutureBuilder<List<ShoppingList>>(
        future: _past,
        builder: (context, past) => ListView(
          children: [
            for (final list in past.data ?? const <ShoppingList>[])
              ListTile(
                title: Text(strings.listTitle(list.name)),
                subtitle: Text(list.items.map(strings.itemTitle).join(', ')),
              ),
          ],
        ),
      ),
    );
  }
}
