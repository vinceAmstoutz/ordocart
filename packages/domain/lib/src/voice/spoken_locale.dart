import 'package:domain/src/voice/spoken_language.dart';

/// A language as spoken in one region: what the microphone listens for and
/// what the screens are written in.
enum SpokenLocale {
  /// French, as spoken in France.
  frenchFrance(SpokenLanguage.french, 'FR'),

  /// English, as spoken in the United States.
  englishUs(SpokenLanguage.english, 'US'),

  /// English, as spoken in the United Kingdom.
  englishUk(SpokenLanguage.english, 'GB'),

  /// Spanish, as spoken in Spain.
  spanishSpain(SpokenLanguage.spanish, 'ES'),

  /// German, as spoken in Germany.
  germanGermany(SpokenLanguage.german, 'DE');

  new(this.language, this.countryCode);

  /// The language spoken, whatever the region.
  final SpokenLanguage language;

  /// The ISO 3166-1 code of the region.
  final String countryCode;

  /// The language and region, as in `en_GB`.
  String get tag => '${language.code}_$countryCode';

  /// The locale of a device set to [languageCode] in [countryCode]: the
  /// same region when listed, otherwise the first listed for the language,
  /// or null when the app does not speak the language at all.
  static SpokenLocale? matching(String languageCode, String countryCode) {
    final sameLanguage = values.where(
      (locale) => locale.language.code == languageCode,
    );
    return sameLanguage
            .where((locale) => locale.countryCode == countryCode)
            .firstOrNull ??
        sameLanguage.firstOrNull;
  }
}
