part of '../services.dart';

class ErrorLogService {
  static Future<void> record(Object error, StackTrace stackTrace) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/errors.log');
      final entry = StringBuffer()
        ..writeln('--- ${DateTime.now().toIso8601String()} ---')
        ..writeln(error)
        ..writeln(stackTrace)
        ..writeln();
      await file.writeAsString(
        entry.toString(),
        mode: FileMode.append,
        flush: true,
      );
      if (await file.length() > 1024 * 1024) {
        final content = await file.readAsString();
        await file.writeAsString(
          content.substring(content.length ~/ 2),
          flush: true,
        );
      }
    } catch (_) {
      // Error handling must never crash the application again.
    }
  }
}
