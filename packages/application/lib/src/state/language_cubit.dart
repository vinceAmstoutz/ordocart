import 'package:application/src/ports/language_settings.dart';
import 'package:application/src/usecases/resolve_language.dart';
import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

/// The language the app speaks; null until it has been worked out.
final class LanguageCubit extends Cubit<SpokenLanguage?> {
  /// Creates the cubit over the stored choice.
  new({required LanguageSettings settings})
    : _resolve = ResolveLanguage(settings: settings),
      super(null);

  final ResolveLanguage _resolve;

  /// Works out the language on a device set to [deviceLanguageCode].
  Future<void> start({required String deviceLanguageCode}) async {
    emit(await _resolve(deviceLanguageCode: deviceLanguageCode));
  }
}
