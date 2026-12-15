import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/shop/name_prompt.dart';
import 'package:ordocart/shop/section_title.dart';

/// The aisles of [shop] in walking order, dragged into place by the shopper.
class AisleList extends StatelessWidget {
  /// Lists the aisles of [shop].
  const new(this.shop, {super.key});

  /// The shop being mapped.
  final StoreLayout shop;

  static const double _clearanceForFloatingButton = 96;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ReorderableListView(
      buildDefaultDragHandles: false,
      // Room to scroll the last aisle clear of the floating button.
      padding: const EdgeInsets.only(bottom: _clearanceForFloatingButton),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(strings.addAisle),
            onTap: () => _addAisle(context),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final seed in _missingUsualAisles())
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: Text(strings.seededTitle(seed)),
                  onPressed: () => context.read<ShopCubit>().restoreAisle(seed),
                ),
            ],
          ),
        ],
      ),
      onReorderItem: (from, to) =>
          context.read<ShopCubit>().move(shop.sections[from].id, to: to),
      children: [
        for (final (index, section) in shop.sections.indexed)
          ListTile(
            key: ValueKey(section.id),
            title: Text(strings.sectionTitle(section)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: strings.removeAisle,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      context.read<ShopCubit>().removeAisle(section.id),
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: const Icon(Icons.drag_handle),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// The usual aisles the shopper took out of this shop.
  Iterable<SeededSection> _missingUsualAisles() {
    final present = {for (final section in shop.sections) section.seededFrom};
    return SeededSection.values.where((seed) => !present.contains(seed));
  }

  Future<void> _addAisle(BuildContext context) async {
    final shop = context.read<ShopCubit>();
    final strings = AppLocalizations.of(context);
    final name = await NamePrompt.ask(
      context,
      title: strings.addAisle,
      fieldLabel: strings.aisleName,
      confirmLabel: strings.add,
    );
    if (name != null) await shop.addAisle(name);
  }
}
