import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/aisle_list.dart';
import 'package:ordocart/shop/name_prompt.dart';

/// The map of the shop being walked: its aisles in walking order.
class ShopPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.shops)),
      body: BlocBuilder<ShopCubit, ShopState>(
        builder: (context, shop) => switch (shop.active) {
          null => Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text(strings.noShop, textAlign: TextAlign.center),
            ),
          ),
          final StoreLayout active => Column(
            children: [
              ListTile(
                title: Text(strings.activeShop),
                trailing: DropdownButton<Id<StoreLayout>>(
                  value: active.id,
                  onChanged: (chosen) =>
                      context.read<ShopCubit>().choose(chosen!),
                  items: [
                    for (final layout in shop.shops)
                      DropdownMenuItem(
                        value: layout.id,
                        child: Text(layout.name.value),
                      ),
                  ],
                ),
              ),
              Expanded(child: AisleList(active)),
            ],
          ),
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add_business),
        label: Text(strings.newShop),
      ),
    );
  }

  Future<void> _create(BuildContext context) async {
    final shop = context.read<ShopCubit>();
    final strings = AppLocalizations.of(context);
    final name = await NamePrompt.ask(
      context,
      title: strings.newShop,
      fieldLabel: strings.shopName,
      confirmLabel: strings.create,
    );
    if (name != null) await shop.create(name);
  }
}
