import 'package:application/src/ports/store_layout_repository.dart';
import 'package:domain/domain.dart';

/// Chooses which shop is being walked.
class ChooseShop {
  /// Creates the use case.
  const new({required this._layouts});

  final StoreLayoutRepository _layouts;

  /// Makes [layoutId] the shop being walked.
  Future<void> call(Id<StoreLayout> layoutId) => _layouts.activate(layoutId);
}
