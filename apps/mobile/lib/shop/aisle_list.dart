import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/attempt.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/layout.dart';
import 'package:ordocart/shop/name_prompt.dart';
import 'package:ordocart/shop/section_title.dart';

/// The aisles of [shop] in walking order, dragged into place by the shopper.
class AisleList extends StatelessWidget {
  /// Lists the aisles of [shop].
  const new(this.shop, {super.key});

  /// The shop being mapped.
  final StoreLayout shop;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final numberWidth = MediaQuery.textScalerOf(context).scale(20);
    return ReorderableListView(
      buildDefaultDragHandles: false,
      padding: clearOfFloatingButton,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(strings.addAisle),
            onTap: () => _addAisle(context),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final seed in _missingUsualAisles())
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.add),
                    label: Text(strings.seededTitle(seed)),
                    onPressed: () => attempt(
                      context,
                      () => context.read<ShopCubit>().restoreAisle(seed),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      onReorderItem: (from, to) => attempt(
        context,
        () => context.read<ShopCubit>().move(shop.sections[from].id, to: to),
      ),
      children: [
        for (final (index, section) in shop.sections.indexed)
          ReorderableDelayedDragStartListener(
            key: ValueKey(section.id),
            index: index,
            child: ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              leading: ReorderableDragStartListener(
                index: index,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    const Icon(Icons.drag_handle),
                    // Room for two digits at any font size, and more when
                    // needed rather than a number broken over two lines.
                    ConstrainedBox(
                      constraints: BoxConstraints(minWidth: numberWidth),
                      child: Text(
                        '${index + 1}',
                        textAlign: TextAlign.end,
                        softWrap: false,
                      ),
                    ),
                  ],
                ),
              ),
              title: Text(strings.sectionTitle(section)),
              trailing: IconButton(
                tooltip: strings.removeAisle,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _removeAisle(context, section),
              ),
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

  /// Takes [section] off the shop once the shopper confirms: what the shop
  /// remembers finding there goes with it.
  Future<void> _removeAisle(BuildContext context, StoreSection section) =>
      attempt(context, () async {
        final shop = context.read<ShopCubit>();
        final strings = AppLocalizations.of(context);
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text(
              strings.removeAisleQuestion(strings.sectionTitle(section)),
            ),
            content: Text(strings.removeAisleForgets),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialog).pop(false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialog).pop(true),
                child: Text(strings.removeAisle),
              ),
            ],
          ),
        );
        if (confirmed ?? false) await shop.removeAisle(section.id);
      });

  Future<void> _addAisle(BuildContext context) => attempt(context, () async {
    final shop = context.read<ShopCubit>();
    final strings = AppLocalizations.of(context);
    final name = await NamePrompt.ask(
      context,
      title: strings.addAisle,
      fieldLabel: strings.aisleName,
      confirmLabel: strings.add,
    );
    if (name == null) return;
    // Typed back, a usual aisle is that aisle again, so what waited for it is
    // filed there.
    final usual = _missingUsualAisles().where(
      (seed) =>
          strings.seededTitle(seed).toLowerCase() == name.value.toLowerCase(),
    );
    if (usual.firstOrNull case final SeededSection seed) {
      await shop.restoreAisle(seed);
    } else {
      await shop.addAisle(name);
    }
  });
}
