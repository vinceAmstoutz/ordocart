import 'package:meta/meta.dart';

import '../shared/id.dart';
import 'section_name.dart';
import 'store_section.dart';

/// The order a shopper walks the sections of one shop.
@immutable
class StoreLayout {
  /// Creates a layout walking [sections] in the order given.
  StoreLayout({
    required this.id,
    required this.name,
    required List<StoreSection> sections,
  }) : sections = List<StoreSection>.unmodifiable(sections);

  /// Identity.
  final Id<StoreLayout> id;

  /// What this shop is called.
  final SectionName name;

  /// The sections, in walking order.
  final List<StoreSection> sections;
}
