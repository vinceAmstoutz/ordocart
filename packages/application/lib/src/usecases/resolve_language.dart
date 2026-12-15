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

  /// The language to use on a device set to [deviceLanguageCode].
  Future<SpokenLocale> call({required String deviceLanguageCode}) async =>
      await _settings.chosen() ??
      SpokenLocale.matching(deviceLanguageCode, '') ??
      SpokenLocale.englishUs;
}
