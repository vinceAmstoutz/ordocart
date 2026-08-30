/// Application entry point.
///
/// Intentionally bare. The composition root, routing, localisation and the
/// first screen arrive with the features that need them — see
/// docs/adr/0006-quality-gates.md for why the harness lands first.
library;

import 'package:flutter/material.dart';

void main() {
  runApp(const VoiceShoppingListApp());
}

/// The application shell.
class VoiceShoppingListApp extends StatelessWidget {
  /// Creates the application shell.
  const VoiceShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Shopping List',
      theme: ThemeData(useMaterial3: true),
      home: const Scaffold(
        body: Center(child: Text('Scaffolding')),
      ),
    );
  }
}
