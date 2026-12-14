import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/generated/app_localizations.dart';
import 'package:mobile/shop/new_shop_dialog.dart';
import 'package:mobile/shop/section_title.dart';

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
          null => Center(child: Text(strings.noShop)),
          final StoreLayout active => ListView(
            children: [
              for (final section in active.sections)
                ListTile(title: Text(strings.sectionTitle(section))),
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
    final name = await showDialog<SectionName>(
      context: context,
      builder: (_) => const NewShopDialog(),
    );
    if (name != null) await shop.create(name);
  }
}
