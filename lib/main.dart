import 'dart:async';

import 'package:flutter/material.dart';

import 'app/sekai_text_app.dart';
import 'services.dart';

export 'app/app_shell.dart' show AppShell;
export 'app/sekai_text_app.dart' show SekaiTextApp;
export 'features/download/download_page.dart' show DownloadPage;
export 'features/editor/editor_page.dart' show EditorPage;
export 'features/projects/home_page.dart' show HomePage;
export 'features/settings/settings_page.dart' show SettingsPage;

void main() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(
      ErrorLogService.record(
        details.exception,
        details.stack ?? StackTrace.current,
      ),
    );
  };
  runZonedGuarded(
    () => runApp(const SekaiTextApp()),
    (error, stackTrace) => unawaited(ErrorLogService.record(error, stackTrace)),
  );
}
