import 'package:application/src/ports/language_settings.dart';
import 'package:domain/domain.dart';

/// The language the app speaks, and whether it is the device's own.
typedef AppLanguage = ({SpokenLocale locale, bool followsDevice});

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
  Future<AppLanguage> call({
    required String deviceLanguageCode,
    required String deviceCountryCode,
  }) async {
    final chosen = await _settings.chosen();
    return chosen == null
        ? (
            locale:
                SpokenLocale.matching(deviceLanguageCode, deviceCountryCode) ??
                SpokenLocale.englishUs,
            followsDevice: true,
          )
        : (locale: chosen, followsDevice: false);
  }
}
