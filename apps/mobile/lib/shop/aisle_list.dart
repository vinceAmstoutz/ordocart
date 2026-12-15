import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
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
    return ReorderableListView(
      buildDefaultDragHandles: false,
      onReorderItem: (from, to) =>
          context.read<ShopCubit>().move(shop.sections[from].id, to: to),
      children: [
        for (final (index, section) in shop.sections.indexed)
          ListTile(
            key: ValueKey(section.id),
            title: Text(strings.sectionTitle(section)),
            trailing: ReorderableDragStartListener(
              index: index,
              child: const Icon(Icons.drag_handle),
            ),
          ),
      ],
    );
  }
}
