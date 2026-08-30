import 'package:domain/domain.dart';

import '../ports/store_layout_repository.dart';

/// Chooses which shop is being walked.
class ChooseShop {
  /// Creates the use case.
  const ChooseShop({required StoreLayoutRepository layouts})
      : _layouts = layouts;

  final StoreLayoutRepository _layouts;

  /// Makes [layoutId] the shop being walked.
  Future<void> call(Id<StoreLayout> layoutId) => _layouts.activate(layoutId);
}
