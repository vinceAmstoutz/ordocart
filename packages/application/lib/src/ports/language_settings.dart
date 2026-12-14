import 'package:domain/domain.dart';

/// Keeps the language the shopper chose for the app.
abstract interface class LanguageSettings {
  /// The language chosen, or null when the shopper never chose one.
  Future<SpokenLanguage?> chosen();

  /// Records [language] as the shopper's choice.
  Future<void> choose(SpokenLanguage language);
}
