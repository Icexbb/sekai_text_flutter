import 'dart:async';

import 'package:flutter/material.dart';

import '../services.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'workbench_theme.dart';

class SekaiTextApp extends StatefulWidget {
  const SekaiTextApp({super.key});

  @override
  State<SekaiTextApp> createState() => _SekaiTextAppState();
}

class _SekaiTextAppState extends State<SekaiTextApp> {
  ThemeMode _themeMode = ThemeMode.system;
  double _textScale = 1.0;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreThemeMode());
    unawaited(_restoreTextScale());
  }

  Future<void> _restoreThemeMode() async {
    final saved = await SettingsService.loadThemeMode();
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (mounted && mode != _themeMode) setState(() => _themeMode = mode);
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    unawaited(SettingsService.saveThemeMode(mode.name));
  }

  Future<void> _restoreTextScale() async {
    final saved = await SettingsService.loadTextScale();
    if (mounted && saved != null && saved != _textScale) {
      setState(() => _textScale = saved);
    }
  }

  void _setTextScale(double scale) {
    setState(() => _textScale = scale);
    unawaited(SettingsService.saveTextScale(scale));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      title: 'Sekai Text',
      debugShowCheckedModeBanner: false,
      theme: workbenchTheme(Brightness.light),
      darkTheme: workbenchTheme(Brightness.dark),
      themeMode: _themeMode,
      builder: (context, child) {
        final media = MediaQuery.maybeOf(context);
        if (media == null) return child ?? const SizedBox.shrink();
        final systemScale = media.textScaler.scale(1.0);
        final effectiveScale = (systemScale * _textScale)
            .clamp(0.8, 3.0)
            .toDouble();
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(effectiveScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AppShell(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
        textScale: _textScale,
        onTextScaleChanged: _setTextScale,
      ),
    );
  }
}
