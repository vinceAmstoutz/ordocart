import 'package:application/application.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The language the shopper speaks and types in.
extension SpokenLocaleOf on BuildContext {
  /// The app's language, or US English until it has been worked out.
  SpokenLocale get spokenLocale =>
      read<LanguageCubit>().state?.locale ?? SpokenLocale.englishUs;
}
