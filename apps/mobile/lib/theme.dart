import 'package:material_ui/material_ui.dart';

/// The leaf green of the OrdoCart look.
const Color brandLeaf = Color(0xFF2F7D4F);

/// The typeface OrdoCart writes in, bundled with the app.
const String _typeface = 'PlusJakartaSans';

/// The fresh green the voice button shines in, on light and dark phones.
const Color _sprout = Color(0xFF7EDC9A);

/// The look of OrdoCart for a light or dark phone: a fresh market, with
/// soft green ground, white cards and leaf green accents.
ThemeData brandTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: brandLeaf,
        brightness: brightness,
      ).copyWith(
        primary: dark ? _sprout : brandLeaf,
        onPrimary: dark ? const Color(0xFF10301C) : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF1F3A29)
            : const Color(0xFFD3E2D0),
        secondaryContainer: _sprout,
        onSecondaryContainer: const Color(0xFF10301C),
        surface: dark ? const Color(0xFF0F1A13) : const Color(0xFFEEF4EC),
        onSurface: dark ? const Color(0xFFE6EFE7) : const Color(0xFF17251C),
        surfaceContainerLowest: dark ? const Color(0xFF17251C) : Colors.white,
        inverseSurface: dark
            ? const Color(0xFFE6EFE7)
            : const Color(0xFF17251C),
        onInverseSurface: dark ? const Color(0xFF17251C) : Colors.white,
      );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(22),
  );
  return ThemeData(
    colorScheme: colors,
    fontFamily: _typeface,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: _typeface,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: colors.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLowest,
      elevation: 0,
      shape: rounded,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
    ),
    dialogTheme: DialogThemeData(
      shape: rounded,
      titleTextStyle: TextStyle(
        fontFamily: _typeface,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
