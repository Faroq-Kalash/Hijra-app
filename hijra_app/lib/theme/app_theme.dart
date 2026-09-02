import 'package:flutter/material.dart';

class AppTheme {
  static const _seed = Color.fromARGB(255, 225, 125, 4);
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);
  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      textTheme: brightness == Brightness.light
          ? ThemeData.light().textTheme.copyWith(
              titleLarge: const TextStyle(fontWeight: FontWeight.bold),
            )
          : ThemeData.dark().textTheme.copyWith(
              titleLarge: const TextStyle(fontWeight: FontWeight.bold),
            ),
    );
  }
}
