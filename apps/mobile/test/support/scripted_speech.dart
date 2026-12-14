import 'package:application/application.dart';
import 'package:domain/domain.dart';

/// A microphone that hears whatever the test says it heard.
class ScriptedSpeech implements SpeechRecognizer {
  /// What the next [listen] hears.
  String? heard;

  @override
  Future<String?> listen(SpokenLanguage language) async => heard;

  @override
  Future<void> stop() async {}
}
