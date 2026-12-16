import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the shopper pick one of [shops].
class ShopPicker extends StatelessWidget {
  /// Offers [shops] under [title].
  const new({required this.title, required this.shops, super.key});

  /// What the shop is picked for.
  final String title;

  /// The shops offered.
  final List<StoreLayout> shops;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: Text(title),
    children: [
      for (final shop in shops)
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(shop),
          child: Text(shop.name.value),
        ),
    ],
  );
}
