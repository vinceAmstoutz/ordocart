/// The languages the app understands when spoken to.
enum SpokenLanguage {
  /// English.
  english('en'),

  /// French.
  french('fr'),

  /// Spanish.
  spanish('es'),

  /// German.
  german('de');

  new(this.code);

  /// The ISO 639-1 code of the language.
  final String code;

  /// The language whose ISO 639-1 code is [code].
  static SpokenLanguage? byCode(String code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}
