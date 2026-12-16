import 'package:application/src/ports/language_settings.dart';
import 'package:application/src/usecases/choose_language.dart';
import 'package:application/src/usecases/follow_device_language.dart';
import 'package:application/src/usecases/resolve_language.dart';
import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

/// The language the app speaks, and whether it is the device's own.
typedef AppLanguage = ({SpokenLocale locale, bool followsDevice});

/// The language the app speaks; null until it has been worked out.
final class LanguageCubit extends Cubit<AppLanguage?> {
  /// Creates the cubit over the stored choice.
  new({required LanguageSettings settings})
    : _resolve = ResolveLanguage(settings: settings),
      _choose = ChooseLanguage(settings: settings),
      _followDevice = FollowDeviceLanguage(settings: settings),
      super(null);

  final ResolveLanguage _resolve;
  final ChooseLanguage _choose;
  final FollowDeviceLanguage _followDevice;
  String _deviceLanguageCode = '';
  String _deviceCountryCode = '';

  /// Works out the locale on a device set to [deviceLanguageCode] in
  /// [deviceCountryCode].
  Future<void> start({
    required String deviceLanguageCode,
    required String deviceCountryCode,
  }) async {
    _deviceLanguageCode = deviceLanguageCode;
    _deviceCountryCode = deviceCountryCode;
    emit((
      locale: await _resolve(
        deviceLanguageCode: deviceLanguageCode,
        deviceCountryCode: deviceCountryCode,
      ),
      followsDevice: true,
    ));
  }

  /// Speaks [locale] from now on, and remembers the choice.
  Future<void> choose(SpokenLocale locale) async {
    await _choose(locale);
    emit((locale: locale, followsDevice: false));
  }

  /// Speaks the device language again, and forgets the shopper's pick.
  Future<void> followDevice() async {
    await _followDevice();
    emit((
      locale: await _resolve(
        deviceLanguageCode: _deviceLanguageCode,
        deviceCountryCode: _deviceCountryCode,
      ),
      followsDevice: true,
    ));
  }
}
