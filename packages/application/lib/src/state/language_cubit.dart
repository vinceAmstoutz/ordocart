import 'package:application/src/ports/language_settings.dart';
import 'package:application/src/usecases/choose_language.dart';
import 'package:application/src/usecases/resolve_language.dart';
import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

/// The language the app speaks; null until it has been worked out.
final class LanguageCubit extends Cubit<SpokenLocale?> {
  /// Creates the cubit over the stored choice.
  new({required LanguageSettings settings})
    : _resolve = ResolveLanguage(settings: settings),
      _choose = ChooseLanguage(settings: settings),
      super(null);

  final ResolveLanguage _resolve;
  final ChooseLanguage _choose;

  /// Works out the locale on a device set to [deviceLanguageCode] in
  /// [deviceCountryCode].
  Future<void> start({
    required String deviceLanguageCode,
    required String deviceCountryCode,
  }) async {
    emit(
      await _resolve(
        deviceLanguageCode: deviceLanguageCode,
        deviceCountryCode: deviceCountryCode,
      ),
    );
  }

  /// Speaks [locale] from now on, and remembers the choice.
  Future<void> choose(SpokenLocale locale) async {
    await _choose(locale);
    emit(locale);
  }
}
