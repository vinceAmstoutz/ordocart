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
class ShoppingApp extends StatefulWidget {
  /// Creates the app over [root], on a device set to [deviceLocale].
  const new({required this.root, required this.deviceLocale, super.key});

  /// Everything the app runs on.
  final CompositionRoot root;

  /// The device locale, preselected until the shopper picks another.
  final Locale deviceLocale;

  @override
  State<ShoppingApp> createState() => _ShoppingAppState();
}

class _ShoppingAppState extends State<ShoppingApp> {
  late final LanguageCubit _language = widget.root.language();
  late final ShoppingTripCubit _trip = widget.root.trip();
  late final ShopCubit _shop = widget.root.shop();
  late final GestureCubit _gestures = widget.root.gestures();
  late final SwipeTourCubit _tour = widget.root.swipeTour();
  late final TransferCubit _transfer = widget.root.transfer();

  /// Everything stored read once: until then the app shows it is reading.
  late final Future<void> _started = Future.wait([
    _language.start(
      deviceLanguageCode: widget.deviceLocale.languageCode,
      deviceCountryCode: widget.deviceLocale.countryCode ?? '',
    ),
    _trip.load(),
    _shop.load(),
    _gestures.load(),
  ]);

  @override
  void dispose() {
    for (final cubit in <BlocBase<Object?>>[
      _language,
      _trip,
      _shop,
      _gestures,
      _tour,
      _transfer,
    ]) {
      unawaited(cubit.close());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _language),
      BlocProvider.value(value: _trip),
      BlocProvider.value(value: _shop),
      BlocProvider.value(value: _gestures),
      BlocProvider.value(value: _tour),
      BlocProvider.value(value: _transfer),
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
          home: FutureBuilder<void>(
            future: _started,
            builder: (context, started) => switch (started.connectionState) {
              ConnectionState.done when started.hasError => const _Unreadable(),
              ConnectionState.done => const _SwipeTourOffered(
                child: DictationShortcut(
                  child: SharedText(
                    child: WhatIsLeft(child: HomeScreenSync(child: TripPage())),
                  ),
                ),
              ),
              _ => const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            },
          ),
        ),
      ),
    ),
  );
}

/// Finds out whether the tour of the swipes is still to show once the trip
/// page is there to show it: the page offers it on a change of that answer.
class _SwipeTourOffered extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_SwipeTourOffered> createState() => _SwipeTourOfferedState();
}

class _SwipeTourOfferedState extends State<_SwipeTourOffered> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<SwipeTourCubit>().load());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shown instead of the lists when the store cannot be read, rather than an
/// empty list that would look as if everything were gone.
class _Unreadable extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              const Icon(Icons.error_outline, size: 48),
              Text(
                strings.storeUnreadable,
                style: TextTheme.of(context).titleLarge,
                textAlign: TextAlign.center,
              ),
              Text(strings.storeUnreadableHint, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
