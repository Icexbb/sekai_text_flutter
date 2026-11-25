import 'package:flutter/material.dart';

ThemeData workbenchTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff087f83),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xff74e2d3) : const Color(0xff006762),
        onPrimary: dark ? const Color(0xff082e2f) : Colors.white,
        primaryContainer: dark
            ? const Color(0xff183f44)
            : const Color(0xffc8eee8),
        onPrimaryContainer: dark
            ? const Color(0xffc8eee8)
            : const Color(0xff103b3b),
        surface: dark ? const Color(0xff101c2a) : const Color(0xfff1f5fa),
        onSurface: dark ? const Color(0xffecf3ff) : const Color(0xff162337),
        surfaceContainerLow: dark ? const Color(0xff152333) : Colors.white,
        surfaceContainer: dark
            ? const Color(0xff1b2c3e)
            : const Color(0xffe4edf5),
        surfaceContainerHighest: dark
            ? const Color(0xff26394c)
            : const Color(0xffd8e5f0),
        onSurfaceVariant: dark
            ? const Color(0xffb9c9db)
            : const Color(0xff415871),
        outlineVariant: dark
            ? const Color(0xff355067)
            : const Color(0xffc6d6e4),
      );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: scheme.outlineVariant),
  );
  final button = RoundedRectangleBorder(borderRadius: BorderRadius.circular(9));
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    dividerColor: scheme.outlineVariant,
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w800,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.44),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      enabledBorder: border,
      border: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: button,
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      modalBackgroundColor: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
  );
}
