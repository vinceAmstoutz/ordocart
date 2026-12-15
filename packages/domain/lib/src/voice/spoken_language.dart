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
}
