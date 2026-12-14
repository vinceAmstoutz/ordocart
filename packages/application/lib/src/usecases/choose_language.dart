import 'package:application/src/ports/language_settings.dart';
import 'package:domain/domain.dart';

/// Records the language the shopper picked in the settings.
class ChooseLanguage {
  /// Creates the use case.
  const new({required this._settings});

  final LanguageSettings _settings;

  /// Makes [language] the app's language from now on.
  Future<void> call(SpokenLanguage language) => _settings.choose(language);
}
