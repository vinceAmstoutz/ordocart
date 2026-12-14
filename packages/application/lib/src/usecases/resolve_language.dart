import 'package:application/src/ports/language_settings.dart';
import 'package:domain/domain.dart';

/// Decides which language the app speaks.
///
/// At first launch the device language is preselected; once the shopper picks
/// one in the settings, that choice wins.
class ResolveLanguage {
  /// Creates the use case.
  const new({required this._settings});

  final LanguageSettings _settings;

  static const Map<String, SpokenLanguage> _byCode = <String, SpokenLanguage>{
    'en': SpokenLanguage.english,
    'fr': SpokenLanguage.french,
    'es': SpokenLanguage.spanish,
    'de': SpokenLanguage.german,
  };

  /// The language to use on a device set to [deviceLanguageCode].
  Future<SpokenLanguage> call({required String deviceLanguageCode}) async =>
      await _settings.chosen() ??
      _byCode[deviceLanguageCode] ??
      SpokenLanguage.english;
}
