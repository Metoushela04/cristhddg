import 'package:flutter/material.dart';

ThemeData themeChistiant(Brightness b) {
  final clair = b == Brightness.light;
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF174A3E), brightness: b).copyWith(
    primary: clair ? const Color(0xFF174A3E) : const Color(0xFF9DD3C1),
    tertiary: clair ? const Color(0xFFA85A1F) : const Color(0xFFF0B27A),
    surface: clair ? const Color(0xFFF7F4EC) : const Color(0xFF111512),
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Poppins');
  TextStyle? serif(TextStyle? s) => s?.copyWith(fontFamily: 'Lora');
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: base.textTheme.copyWith(
      displaySmall: serif(base.textTheme.displaySmall),
      headlineSmall: serif(base.textTheme.headlineSmall),
      titleLarge: serif(base.textTheme.titleLarge),
    ),
    appBarTheme: AppBarTheme(backgroundColor: scheme.surface, scrolledUnderElevation: 0),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}
