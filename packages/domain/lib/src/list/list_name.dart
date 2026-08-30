import 'package:meta/meta.dart';

import '../shared/normalised_text.dart';

/// Raised when a month falls outside the calendar.
class MonthOutOfRange implements Exception {
  /// Creates the failure for [month].
  const MonthOutOfRange(this.month);

  /// The rejected month.
  final int month;
}

/// Raised when a chosen list name carries no readable text.
class BlankListName implements Exception {
  /// Creates the failure.
  const BlankListName();
}

/// What a shopping list is called.
///
/// A generated name is kept as the period it stands for rather than as
/// rendered text. The month has a different name in each of the four supported
/// languages, and a list created in French should not stay French after the
/// user switches the app to German — so the rendering belongs to the layer
/// that knows about translations, and the domain keeps the facts.
@immutable
sealed class ListName {
  const ListName();
}

/// A name generated from the month and year the list was opened.
@immutable
final class PeriodListName extends ListName {
  /// Creates a name standing for [month] of [year].
  factory PeriodListName({required int month, required int year}) {
    if (month < 1 || month > 12) {
      throw MonthOutOfRange(month);
    }
    return PeriodListName._(month: month, year: year);
  }

  const PeriodListName._({required this.month, required this.year});

  /// The month, 1 through 12.
  final int month;

  /// The year.
  final int year;

  @override
  bool operator ==(Object other) =>
      other is PeriodListName && other.month == month && other.year == year;

  @override
  int get hashCode => Object.hash(month, year);
}

/// A name the shopper typed.
@immutable
final class CustomListName extends ListName {
  /// Creates a name from [raw], normalising its whitespace.
  factory CustomListName(String raw) {
    final String? normalised = normaliseText(raw);
    if (normalised == null) {
      throw const BlankListName();
    }
    return CustomListName._(normalised);
  }

  const CustomListName._(this.value);

  /// The normalised name.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is CustomListName && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
