import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// The device's own text-to-speech voice, through the flutter_tts plugin.
class DeviceSpeaker implements Speaker {
  // Made on first use: the plugin listens to the platform as soon as it
  // is made, which is too early before the app has started.
  late final FlutterTts _tts = FlutterTts();

  @override
  Future<void> speak(String text, SpokenLocale locale) async {
    // The engine reads language tags with a hyphen, as in fr-FR.
    await _tts.setLanguage('${locale.language.code}-${locale.countryCode}');
    await _tts.speak(text);
  }
}
