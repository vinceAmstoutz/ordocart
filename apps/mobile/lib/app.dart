import 'dart:async';

import 'package:application/application.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:ordocart/bootstrap/composition_root.dart';
import 'package:ordocart/device_locale_listener.dart';
import 'package:ordocart/l10n/generated/app_localizations.dart';
import 'package:ordocart/theme.dart';
import 'package:ordocart/trip/dictation_shortcut.dart';
import 'package:ordocart/trip/home_screen_sync.dart';
import 'package:ordocart/trip/shared_text.dart';
import 'package:ordocart/trip/trip_page.dart';
import 'package:ordocart/trip/what_is_left.dart';

/// The application: state machines provided above a localised material app.
class ShoppingApp extends StatelessWidget {
  /// Creates the app over [root], on a device set to [deviceLocale].
  const new({required this.root, required this.deviceLocale, super.key});

  /// Everything the app runs on.
  final CompositionRoot root;

  /// The device locale, preselected until the shopper picks another.
  final Locale deviceLocale;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => _started(
          root.language(),
          (language) => language.start(
            deviceLanguageCode: deviceLocale.languageCode,
            deviceCountryCode: deviceLocale.countryCode ?? '',
          ),
        ),
      ),
      BlocProvider(create: (_) => _started(root.trip(), (trip) => trip.load())),
      BlocProvider(create: (_) => _started(root.shop(), (shop) => shop.load())),
      BlocProvider(
        create: (_) => _started(root.gestures(), (gestures) => gestures.load()),
      ),
      BlocProvider(
        create: (_) => _started(root.swipeTour(), (tour) => tour.load()),
      ),
      BlocProvider(create: (_) => root.transfer()),
    ],
    child: DeviceLocaleListener(
      child: BlocBuilder<LanguageCubit, AppLanguage?>(
        builder: (context, language) => MaterialApp(
          locale: language == null
              ? null
              : Locale(
                  language.locale.language.code,
                  language.locale.countryCode,
                ),
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: brandTheme(Brightness.light),
          darkTheme: brandTheme(Brightness.dark),
          localizationsDelegates: const <LocalizationsDelegate<Object>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DictationShortcut(
            child: SharedText(
              child: WhatIsLeft(child: HomeScreenSync(child: TripPage())),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Hands [cubit] to the tree at once and lets [start] read its state in the
/// background: the first frame shows the loading state instead of waiting.
T _started<T>(T cubit, Future<void> Function(T cubit) start) {
  unawaited(start(cubit));
  return cubit;
}
