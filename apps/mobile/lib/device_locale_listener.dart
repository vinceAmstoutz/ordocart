import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the app when the device language changes, so it can follow it.
class DeviceLocaleListener extends StatefulWidget {
  /// Listens above [child].
  const new({required this.child, super.key});

  /// The part of the app that speaks the language.
  final Widget child;

  @override
  State<DeviceLocaleListener> createState() => _DeviceLocaleListenerState();
}

class _DeviceLocaleListenerState extends State<DeviceLocaleListener>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    unawaited(
      context.read<LanguageCubit>().start(
        deviceLanguageCode: device.languageCode,
        deviceCountryCode: device.countryCode ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
