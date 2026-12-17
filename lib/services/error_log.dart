part of '../services.dart';

class ErrorLogService {
  static const _maxBytes = 1024 * 1024;
  static final _appFrame = RegExp(
    r'package:sekai_text_flutter/[a-zA-Z0-9_/.-]+\.dart:\d+(?::\d+)?',
  );
  static Future<void> _queue = Future.value();

  static Future<void> record(
    Object error,
    StackTrace stackTrace, {
    String operation = 'app.unhandled',
  }) => _append({
    'level': 'error',
    'operation': operation,
    'errorType': error.runtimeType.toString(),
    if (error case FileSystemException(osError: OSError(:final errorCode)))
      'osErrorCode': errorCode,
    if (error case SocketException(osError: OSError(:final errorCode)))
      'osErrorCode': errorCode,
    'frames': _appFrame
        .allMatches(stackTrace.toString())
        .take(16)
        .map((match) => match[0]!)
        .toList(),
  });

  static Future<void> event(String operation) =>
      _append({'level': 'info', 'operation': operation});

  static Future<void> _append(Map<String, Object> fields) {
    final line = jsonEncode({
      'time': DateTime.now().toUtc().toIso8601String(),
      ...fields,
    });
    return _queue = _queue.then((_) => _write(line));
  }

  static Future<void> _write(String line) async {
    try {
      final directory = await StorageRoot.directory();
      final file = File('${directory.path}/errors.log');
      if (await file.exists() &&
          await file.length() + utf8.encode(line).length + 1 > _maxBytes) {
        await file.rename('${file.path}.1');
      }
      await file.writeAsString('$line\n', mode: FileMode.append);
    } catch (_) {
      // If storage is unavailable, logging must not interrupt the operation.
    }
  }
}
