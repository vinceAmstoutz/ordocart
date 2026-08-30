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

  /// How far into the walk [sectionId] falls, or null when this layout has no
  /// such section.
  int? positionOf(Id<StoreSection> sectionId) {
    final int index = sections.indexWhere(
      (StoreSection section) => section.id == sectionId,
    );
    return index == -1 ? null : index;
  }

  /// Returns this layout with [sectionId] moved to position [to].
  ///
  /// A layout is rearranged by dragging one section at a time, so this takes a
  /// single move rather than a whole new ordering: an accidental omission from
  /// a wholesale reorder would silently drop a section.
  StoreLayout moveSection(Id<StoreSection> sectionId, {required int to}) {
    final int? from = positionOf(sectionId);
    if (from == null) {
      throw SectionNotInLayout(id, sectionId);
    }

    final List<StoreSection> rearranged = List<StoreSection>.of(sections);
    final StoreSection moved = rearranged.removeAt(from);
    rearranged.insert(to.clamp(0, rearranged.length), moved);

    return StoreLayout(id: id, name: name, sections: rearranged);
  }
}

/// Raised when a layout is asked about a section it does not contain.
class SectionNotInLayout implements Exception {
  /// Creates the failure.
  const SectionNotInLayout(this.layoutId, this.sectionId);

  /// The layout asked.
  final Id<StoreLayout> layoutId;

  /// The section it does not have.
  final Id<StoreSection> sectionId;
}
