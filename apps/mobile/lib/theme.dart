import 'package:material_ui/material_ui.dart';

/// The deep teal of the OrdoCart logo.
const Color brandTeal = Color(0xFF104858);

/// The look of OrdoCart for a light or dark phone, built from the logo.
ThemeData brandTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: brandTeal,
    brightness: brightness,
  ),
);
