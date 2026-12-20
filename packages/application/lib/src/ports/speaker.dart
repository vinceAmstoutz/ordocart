import 'package:domain/domain.dart';

/// The device's voice, for a shopper whose hands are full.
abstract interface class Speaker {
  /// Says [text] aloud in [locale].
  Future<void> speak(String text, SpokenLocale locale);
}
