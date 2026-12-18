import 'dart:io';

void main() {
  final checks = <String, List<String>>{
    'android/app/src/main/AndroidManifest.xml': [
      'android.permission.INTERNET',
      'android.permission.POST_NOTIFICATIONS',
      'android.intent.action.VIEW',
      'android.intent.action.SEND',
      'android.intent.action.SEND_MULTIPLE',
      'application/json',
      'text/plain',
      'application/octet-stream',
    ],
    'android/app/src/main/kotlin/com/icexbb/sekaitext/MainActivity.kt': [
      'sekai_text/file_intents',
      'Intent.ACTION_VIEW',
      'Intent.ACTION_SEND',
      'Intent.ACTION_SEND_MULTIPLE',
      'Intent.EXTRA_STREAM',
      'Intent.EXTRA_TEXT',
      'copyIncomingFile',
      'incomingUris',
      'deliverIncomingFile',
    ],
    'ios/Runner/Info.plist': [
      'CFBundleDocumentTypes',
      '<string>json</string>',
      '<string>txt</string>',
      '<string>asset</string>',
      '<string>public.json</string>',
      '<string>public.plain-text</string>',
      'LSSupportsOpeningDocumentsInPlace',
      'UIFileSharingEnabled',
      'UIApplicationSceneManifest',
    ],
    'ios/Runner/AppDelegate.swift': [
      'sekai_text/file_intents',
      'didInitializeImplicitFlutterEngine',
      'getPendingFiles',
      'enqueueIncomingFile',
      'application(',
      'startAccessingSecurityScopedResource',
    ],
    'ios/Runner/SceneDelegate.swift': [
      'willConnectTo',
      'openURLContexts',
      'enqueueIncomingFile',
    ],
    'ios/Podfile': ["platform :ios, '15.0'", 'flutter_install_all_ios_pods'],
    '.github/workflows/android-release.yml': [
      'flutter build apk --release --no-pub',
      'build/app/outputs/flutter-apk/app-release.apk',
    ],
  };

  final missing = <String>[];
  for (final entry in checks.entries) {
    final file = File(entry.key);
    if (!file.existsSync()) {
      missing.add('${entry.key}（文件不存在）');
      continue;
    }
    final content = file.readAsStringSync();
    for (final expected in entry.value) {
      if (!content.contains(expected)) {
        missing.add('${entry.key}：缺少 `$expected`');
      }
    }
  }

  if (missing.isNotEmpty) {
    stderr.writeln('平台契约检查失败：');
    for (final item in missing) {
      stderr.writeln('- $item');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln('平台契约检查通过：Android/iOS 文件入口、原生通道和 Android APK 工作流均存在。');
}
