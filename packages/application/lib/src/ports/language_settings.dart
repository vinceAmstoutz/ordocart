import 'package:domain/domain.dart';

/// Keeps the language the shopper chose for the app.
abstract interface class LanguageSettings {
  /// The language chosen, or null when the shopper never chose one.
  Future<SpokenLocale?> chosen();

  /// Records [locale] as the shopper's choice.
  Future<void> choose(SpokenLocale locale);

  /// Forgets the shopper's choice, so the device language applies again.
  Future<void> forgetChoice();
}
