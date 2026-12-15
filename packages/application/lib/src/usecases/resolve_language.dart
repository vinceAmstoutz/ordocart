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

  /// The locale to use on a device set to [deviceLanguageCode] in
  /// [deviceCountryCode].
  Future<SpokenLocale> call({
    required String deviceLanguageCode,
    required String deviceCountryCode,
  }) async =>
      await _settings.chosen() ??
      SpokenLocale.matching(deviceLanguageCode, deviceCountryCode) ??
      SpokenLocale.englishUs;
}
