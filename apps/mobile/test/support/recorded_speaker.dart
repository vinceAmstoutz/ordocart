import 'package:application/application.dart';
import 'package:domain/domain.dart';

/// A voice that keeps what it was asked to say instead of saying it.
class RecordedSpeaker implements Speaker {
  /// Everything said, in order, with the language it was said in.
  final List<(String, SpokenLocale)> said = <(String, SpokenLocale)>[];

  @override
  Future<void> speak(String text, SpokenLocale locale) async =>
      said.add((text, locale));
}
