import 'l10n/ui_text.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/sekai_text_app.dart';
import 'services.dart';

export 'app/app_shell.dart' show AppShell;
export 'app/sekai_text_app.dart' show SekaiTextApp;
export 'features/download/download_page.dart' show DownloadPage;
export 'features/editor/editor_page.dart' show EditorPage;
export 'features/projects/home_page.dart' show HomePage;
export 'features/settings/settings_page.dart' show SettingsPage;

void main() {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(
      'assets/fonts/OFL-NotoSansCJK.txt',
    );
    yield LicenseEntryWithLineBreaks(const ['Noto Sans CJK'], license);
  });
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(
      ErrorLogService.record(
        details.exception,
        details.stack ?? StackTrace.current,
        operation: 'app.flutterError',
      ),
    );
  };
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      try {
        await StorageRoot.initialize();
      } catch (error, stackTrace) {
        unawaited(
          ErrorLogService.record(
            error,
            stackTrace,
            operation: 'storage.initialize',
          ),
        );
        runApp(
          MaterialApp(
            home: Scaffold(
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SelectableText(uiMessages.main1('$error')),
                ),
              ),
            ),
          ),
        );
        return;
      }
      unawaited(ErrorLogService.event('app.started'));
      if (StorageRoot.current?.warning != null) {
        unawaited(ErrorLogService.event('storage.startupWarning'));
      }
      runApp(const SekaiTextApp());
    },
    (error, stackTrace) => unawaited(ErrorLogService.record(error, stackTrace)),
  );
}
