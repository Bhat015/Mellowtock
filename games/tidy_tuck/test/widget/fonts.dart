import 'package:flutter/services.dart';

/// Loads the real game fonts so widget tests lay text out as players see it.
Future<void> loadAppFonts() async {
  for (final (family, file) in [('Fredoka', 'assets/fonts/Fredoka.ttf'), ('DMSans', 'assets/fonts/DMSans.ttf')]) {
    final loader = FontLoader(family)..addFont(rootBundle.load(file));
    await loader.load();
  }
}
