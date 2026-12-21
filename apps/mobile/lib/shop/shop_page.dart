import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/attempt.dart';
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
      appBar: AppBar(
        title: Text(strings.shops),
        actions: [
          BlocBuilder<ShopCubit, ShopState>(
            builder: (context, shop) => switch (shop.active) {
              null => const SizedBox.shrink(),
              final StoreLayout active => PopupMenuButton<_ShopAction>(
                tooltip: strings.shopOptions,
                onSelected: (action) => switch (action) {
                  _ShopAction.rename => _rename(context, active),
                  _ShopAction.duplicate => _duplicate(context, active),
                  _ShopAction.delete => _delete(context, active),
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _ShopAction.rename,
                    child: Text(strings.renameShop),
                  ),
                  PopupMenuItem(
                    value: _ShopAction.duplicate,
                    child: Text(strings.duplicateShop),
                  ),
                  PopupMenuItem(
                    value: _ShopAction.delete,
                    child: Text(strings.remove),
                  ),
                ],
              ),
            },
          ),
        ],
      ),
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
              // Under its title, across the width: a long shop name does not
              // squeeze it, and one longer still ends in an ellipsis.
              ListTile(
                title: Text(strings.activeShop),
                subtitle: DropdownButton<Id<StoreLayout>>(
                  isExpanded: true,
                  value: active.id,
                  onChanged: (chosen) => attempt(
                    context,
                    () => context.read<ShopCubit>().choose(chosen!),
                  ),
                  items: [
                    for (final layout in shop.shops)
                      DropdownMenuItem(
                        value: layout.id,
                        child: Text(
                          layout.name.value,
                          overflow: TextOverflow.ellipsis,
                        ),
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

  Future<void> _create(BuildContext context) => attempt(context, () async {
    final shop = context.read<ShopCubit>();
    final strings = AppLocalizations.of(context);
    final name = await NamePrompt.ask(
      context,
      title: strings.newShop,
      fieldLabel: strings.shopName,
      confirmLabel: strings.create,
    );
    if (name != null) await shop.create(name);
  });

  Future<void> _rename(BuildContext context, StoreLayout active) =>
      attempt(context, () async {
        final shop = context.read<ShopCubit>();
        final strings = AppLocalizations.of(context);
        final name = await NamePrompt.ask(
          context,
          title: strings.renameShop,
          fieldLabel: strings.shopName,
          confirmLabel: strings.save,
          initial: active.name,
        );
        if (name != null) await shop.rename(name);
      });

  Future<void> _duplicate(BuildContext context, StoreLayout active) =>
      attempt(context, () async {
        final shop = context.read<ShopCubit>();
        final strings = AppLocalizations.of(context);
        final name = await NamePrompt.ask(
          context,
          title: strings.duplicateShop,
          fieldLabel: strings.shopName,
          confirmLabel: strings.duplicateShop,
          initial: active.name,
        );
        if (name != null) await shop.duplicate(name);
      });

  Future<void> _delete(BuildContext context, StoreLayout active) =>
      attempt(context, () async {
        final shop = context.read<ShopCubit>();
        final strings = AppLocalizations.of(context);
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text(strings.deleteShopQuestion(active.name.value)),
            content: Text(strings.deleteShopKeepsLists),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialog).pop(false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialog).pop(true),
                child: Text(strings.remove),
              ),
            ],
          ),
        );
        if (confirmed ?? false) await shop.delete();
      });
}

enum _ShopAction { rename, duplicate, delete }
