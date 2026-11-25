part of '../services.dart';

class PickedTextFile {
  const PickedTextFile({required this.name, required this.content});

  final String name;
  final String content;
}

class IncomingFileService {
  static const _channel = MethodChannel('sekai_text/file_intents');
  static var _initialized = false;

  static Future<void> initialize(
    FutureOr<void> Function(PickedTextFile file) onFile,
  ) async {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'fileOpened' || call.arguments is! String) {
        return null;
      }
      await _deliverPath(call.arguments as String, onFile);
      return null;
    });
    try {
      final paths =
          await _channel.invokeListMethod<String>('getPendingFiles') ??
          const <String>[];
      for (final path in paths) {
        await _deliverPath(path, onFile);
      }
    } on MissingPluginException {
      // Desktop and widget-test targets do not expose native file intents.
    } on PlatformException {
      // A malformed external intent must not prevent the editor from opening.
    }
  }

  static Future<void> _deliverPath(
    String path,
    FutureOr<void> Function(PickedTextFile file) onFile,
  ) async {
    try {
      final file = await FileService.readTextFilePath(path);
      if (file != null) await onFile(file);
    } finally {
      try {
        final file = File(path);
        await file.delete();
        final parent = file.parent;
        final incomingDirectory = parent.parent.path.replaceAll('\\', '/');
        if (incomingDirectory.endsWith('/incoming')) {
          await parent.delete(recursive: true);
        }
      } catch (_) {
        // The temporary incoming copy is best-effort cleanup.
      }
    }
  }
}
