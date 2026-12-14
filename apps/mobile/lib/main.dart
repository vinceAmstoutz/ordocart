/// Application entry point.
library;

import 'package:flutter/widgets.dart';
import 'package:mobile/app.dart';
import 'package:mobile/bootstrap/composition_root.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ShoppingApp(
      root: CompositionRoot.onDevice(),
      deviceLanguageCode:
          WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    ),
  );
}
