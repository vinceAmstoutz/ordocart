import 'package:application/src/ports/language_settings.dart';

/// Lets the app speak the device language again, whatever was picked before.
class FollowDeviceLanguage {
  /// Creates the use case.
  const new({required this._settings});

  final LanguageSettings _settings;

  /// Drops the shopper's pick so the device language applies.
  Future<void> call() => _settings.forgetChoice();
}
