import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';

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

class DownloadedFile {
  const DownloadedFile({required this.name, required this.path});

  final String name;
  final String path;
}

class DownloadCancellationToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}

class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => '下载已取消';
}

class FileService {
  static String sanitizeFileName(String value) => _safeFileName(value);

  static Uri validateUrl(String value) {
    final uri = Uri.parse(value.trim());
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw const FormatException('只支持 HTTP/HTTPS 下载地址');
    }
    if (Platform.isIOS && uri.scheme != 'https') {
      throw const FormatException('iOS 仅支持 HTTPS 下载地址');
    }
    return uri;
  }

  static Future<PickedTextFile?> pickTextFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'asset', 'txt'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.single;
    final bytes =
        file.bytes ??
        (file.path == null ? null : await File(file.path!).readAsBytes());
    if (bytes == null) return null;
    return _decodePickedFile(file.name, bytes);
  }

  static Future<PickedTextFile?> readTextFilePath(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    final segments = path.split(RegExp(r'[\\/]'));
    final name = segments.lastWhere(
      (segment) => segment.trim().isNotEmpty,
      orElse: () => 'incoming.txt',
    );
    try {
      return _decodePickedFile(name, bytes);
    } on FormatException {
      return null;
    }
  }

  static PickedTextFile _decodePickedFile(String name, List<int> bytes) {
    return PickedTextFile(
      name: name,
      content: utf8.decode(bytes).replaceFirst('\uFEFF', ''),
    );
  }

  static Future<String?> saveTextFile({
    required String fileName,
    required String content,
    String dialogTitle = '导出翻译文件',
  }) async {
    return FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['txt'],
      bytes: Uint8List.fromList(utf8.encode(content)),
    );
  }

  static Future<String?> saveJsonFile({
    required String fileName,
    required String content,
    String dialogTitle = '导出项目快照',
  }) async {
    return FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: Uint8List.fromList(utf8.encode(content)),
    );
  }

  static Future<void> shareTextFile({
    required String fileName,
    required String content,
  }) async {
    await Share.shareXFiles(
      [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(content)),
          name: fileName,
          mimeType: 'text/plain',
        ),
      ],
      subject: fileName,
      text: 'Sekai Text 翻译文件：$fileName',
    );
  }

  static Future<void> shareJsonFile({
    required String fileName,
    required String content,
  }) async {
    await Share.shareXFiles(
      [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(content)),
          name: fileName,
          mimeType: 'application/json',
        ),
      ],
      subject: fileName,
      text: 'Sekai Text 项目快照：$fileName',
    );
  }

  static Future<DownloadedFile> downloadText({
    required String url,
    String? fileName,
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final uri = validateUrl(url);
    final directory = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    await downloadDirectory.create(recursive: true);
    final safeName = _safeFileName(
      fileName ??
          (uri.pathSegments.isEmpty ? 'script.json' : uri.pathSegments.last),
    );
    final path = '${downloadDirectory.path}/$safeName';
    final partPath = '$path.part';
    await _downloadToFile(
      url: url,
      partPath: partPath,
      finalPath: path,
      cancellationToken: cancellationToken,
      onProgress: onProgress,
    );
    return DownloadedFile(name: safeName, path: path);
  }

  static Future<DownloadedFile> downloadBinary({
    required String url,
    required String fileName,
    bool reuseExisting = false,
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    await downloadDirectory.create(recursive: true);
    final safeName = _safeFileName(fileName);
    final path = '${downloadDirectory.path}/$safeName';
    if (reuseExisting && await File(path).exists()) {
      return DownloadedFile(name: safeName, path: path);
    }
    await _downloadToFile(
      url: url,
      partPath: '$path.part',
      finalPath: path,
      cancellationToken: cancellationToken,
      onProgress: onProgress,
    );
    return DownloadedFile(name: safeName, path: path);
  }

  static Future<DownloadedFile> saveGeneratedJson({
    required String fileName,
    required String content,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    await downloadDirectory.create(recursive: true);
    final safeName = _safeFileName(fileName);
    final file = File('${downloadDirectory.path}/$safeName');
    await file.writeAsString(content, encoding: utf8, flush: true);
    return DownloadedFile(name: safeName, path: file.path);
  }

  static Future<void> _downloadToFile({
    required String url,
    required String partPath,
    required String finalPath,
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final uri = validateUrl(url);
    if (cancellationToken?.isCancelled ?? false) {
      throw const DownloadCancelledException();
    }

    final partFile = File(partPath);
    var existingLength = await partFile.exists() ? await partFile.length() : 0;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    IOSink? sink;
    try {
      Future<HttpClientResponse> requestFile({required bool resume}) async {
        final request = await client.getUrl(uri);
        request.headers.set(
          HttpHeaders.userAgentHeader,
          'SekaiTextFlutter/1.0',
        );
        if (resume) {
          request.headers.set(
            HttpHeaders.rangeHeader,
            'bytes=$existingLength-',
          );
        }
        return request.close().timeout(const Duration(seconds: 30));
      }

      var response = await requestFile(resume: existingLength > 0);
      if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
          existingLength > 0) {
        await response.drain<void>();
        existingLength = 0;
        response = await requestFile(resume: false);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('服务器返回 HTTP ${response.statusCode}');
      }

      final resumed = existingLength > 0 && response.statusCode == 206;
      if (!resumed) {
        existingLength = 0;
        await partFile.writeAsBytes(const [], flush: true);
      }
      final total = response.contentLength > 0
          ? response.contentLength + existingLength
          : -1;
      sink = partFile.openWrite(
        mode: resumed ? FileMode.append : FileMode.write,
      );
      onProgress?.call(total > 0 ? existingLength / total : null);
      var received = existingLength;
      await for (final chunk in response) {
        if (cancellationToken?.isCancelled ?? false) {
          throw const DownloadCancelledException();
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(
          total > 0 ? (received / total).clamp(0, 1).toDouble() : null,
        );
      }
      await sink.flush();
      await sink.close();
      sink = null;
      if (cancellationToken?.isCancelled ?? false) {
        throw const DownloadCancelledException();
      }
      final finalFile = File(finalPath);
      if (await finalFile.exists()) await finalFile.delete();
      await partFile.rename(finalPath);
    } finally {
      await sink?.close();
      client.close(force: true);
    }
  }

  static Future<String> fetchText(
    String url, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final bytes = await _fetchBytes(
      url,
      cancellationToken: cancellationToken,
      onProgress: onProgress,
    );
    return utf8.decode(bytes);
  }

  static Future<List<int>> _fetchBytes(
    String url, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final uri = validateUrl(url);

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, 'SekaiTextFlutter/1.0');
      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('服务器返回 HTTP ${response.statusCode}');
      }
      final bytes = <int>[];
      final total = response.contentLength;
      onProgress?.call(total > 0 ? 0 : null);
      await for (final chunk in response) {
        if (cancellationToken?.isCancelled ?? false) {
          throw const DownloadCancelledException();
        }
        bytes.addAll(chunk);
        onProgress?.call(
          total > 0 ? (bytes.length / total).clamp(0, 1).toDouble() : null,
        );
      }
      if (cancellationToken?.isCancelled ?? false) {
        throw const DownloadCancelledException();
      }
      return bytes;
    } finally {
      client.close(force: true);
    }
  }

  static Future<List<DownloadedFile>> listDownloads() async {
    final directory = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    if (!await downloadDirectory.exists()) return const [];
    final files = <DownloadedFile>[];
    await for (final entity in downloadDirectory.list()) {
      if (entity is File &&
          !entity.path.endsWith('.part') &&
          !entity.path.endsWith('tasks.json')) {
        files.add(
          DownloadedFile(name: entity.uri.pathSegments.last, path: entity.path),
        );
      }
    }
    files.sort((a, b) => a.name.compareTo(b.name));
    return files;
  }

  static bool isSafeDownloadPath({
    required String downloadsPath,
    required String filePath,
  }) {
    final root = _normalizePath(downloadsPath);
    final candidate = _normalizePath(filePath);
    final prefix = root.endsWith('/') ? root : '$root/';
    if (!candidate.startsWith(prefix)) return false;
    final relative = candidate.substring(prefix.length);
    return relative.isNotEmpty && !relative.contains('/');
  }

  static Future<void> deleteDownload(DownloadedFile downloaded) async {
    final directory = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    if (!isSafeDownloadPath(
      downloadsPath: downloadDirectory.path,
      filePath: downloaded.path,
    )) {
      throw const FileSystemException('下载文件路径不在应用下载目录内');
    }
    final file = File(downloaded.path);
    if (await file.exists()) await file.delete();
  }

  static Future<void> clearCaches() async {
    final directory = await getApplicationDocumentsDirectory();
    for (final name in ['downloads', 'catalog']) {
      final cache = Directory('${directory.path}/$name');
      if (await cache.exists()) await cache.delete(recursive: true);
    }
  }

  static String _safeFileName(String value) {
    var name = value.trim().isEmpty ? 'script.json' : value.trim();
    name = name.replaceAll(RegExp(r'[\x00-\x1F<>:"/\\|?*]'), '_');
    name = name.replaceFirst(RegExp(r'[. ]+$'), '');
    if (name.isEmpty || name == '.' || name == '..') return 'script.json';
    if (RegExp(
      r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$',
      caseSensitive: false,
    ).hasMatch(name)) {
      name = '_$name';
    }
    return name;
  }

  static String _normalizePath(String value) {
    final normalized = value.replaceAll('\\', '/');
    final withoutTrailingSlash = normalized.replaceFirst(RegExp(r'/+$'), '');
    return Platform.isWindows
        ? withoutTrailingSlash.toLowerCase()
        : withoutTrailingSlash;
  }
}

enum DownloadTaskStatus {
  queued,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

class DownloadTaskRecord {
  DownloadTaskRecord({
    required this.id,
    required this.url,
    required this.fileName,
    required this.title,
    required this.status,
    required this.updatedAt,
    this.error,
    this.progress,
  });

  final String id;
  final String url;
  final String fileName;
  final String title;
  DownloadTaskStatus status;
  DateTime updatedAt;
  String? error;
  double? progress;

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'fileName': fileName,
    'title': title,
    'status': status.name,
    'updatedAt': updatedAt.toIso8601String(),
    'error': error,
    'progress': progress,
  };

  factory DownloadTaskRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus = '${json['status'] ?? DownloadTaskStatus.queued.name}';
    final status = DownloadTaskStatus.values.firstWhere(
      (value) => value.name == rawStatus,
      orElse: () => DownloadTaskStatus.queued,
    );
    return DownloadTaskRecord(
      id: '${json['id'] ?? DateTime.now().microsecondsSinceEpoch}',
      url: '${json['url'] ?? ''}',
      fileName: '${json['fileName'] ?? 'script.json'}',
      title: '${json['title'] ?? ''}',
      status: status,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? DateTime.now(),
      error: json['error'] == null ? null : '${json['error']}',
      progress: _progressValue(json['progress']),
    );
  }

  static double? _progressValue(dynamic value) {
    if (value is! num) return null;
    return value.clamp(0, 1).toDouble();
  }
}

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

class BackgroundDownloadService {
  static Future<void>? _startFuture;
  static StreamSubscription<bd.TaskUpdate>? _updatesSubscription;

  static bd.FileDownloader get _downloader => bd.FileDownloader();

  static bool get supportsNative => Platform.isAndroid || Platform.isIOS;

  static Future<void> initialize() {
    return _startFuture ??= _initialize();
  }

  static Future<void> _initialize() async {
    _updatesSubscription ??= _downloader.updates.listen(_handleUpdate);
    _downloader.configureNotification(
      running: const bd.TaskNotification(
        'Sekai Text',
        '正在下载：{displayName} · {progress}',
      ),
      complete: const bd.TaskNotification('Sekai Text', '已完成：{displayName}'),
      error: const bd.TaskNotification('Sekai Text', '下载失败：{displayName}'),
      paused: const bd.TaskNotification('Sekai Text', '已暂停：{displayName}'),
      canceled: const bd.TaskNotification('Sekai Text', '已取消：{displayName}'),
      progressBar: true,
    );
    await _downloader.start(
      markDownloadedComplete: true,
      doRescheduleKilledTasks: true,
    );
  }

  static Future<void> requestNotificationPermission() async {
    if (!supportsNative) return;
    await initialize();
    try {
      final permissions = _downloader.permissions;
      final status = await permissions.status(bd.PermissionType.notifications);
      if (status != bd.PermissionStatus.granted) {
        await permissions.request(bd.PermissionType.notifications);
      }
    } catch (_) {
      // A notification permission failure must not prevent downloading.
    }
  }

  static void _handleUpdate(bd.TaskUpdate update) {
    switch (update) {
      case bd.TaskStatusUpdate():
        unawaited(
          DownloadTaskService.applyNativeStatus(
            update.task.taskId,
            update.status,
            update.exception?.toString(),
          ),
        );
      case bd.TaskProgressUpdate():
        unawaited(
          DownloadTaskService.applyNativeProgress(
            update.task.taskId,
            update.progress,
          ),
        );
    }
  }

  static bd.DownloadTask _taskFor(DownloadTaskRecord task) {
    return bd.DownloadTask(
      taskId: task.id,
      url: task.url,
      filename: FileService.sanitizeFileName(task.fileName),
      directory: 'downloads',
      baseDirectory: bd.BaseDirectory.applicationDocuments,
      updates: bd.Updates.statusAndProgress,
      retries: 3,
      allowPause: true,
      displayName: task.title,
      metaData: task.id,
    );
  }

  static Future<DownloadedFile> download(
    DownloadTaskRecord task, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
    bool requestNotifications = true,
  }) async {
    await initialize();
    if (requestNotifications) {
      await requestNotificationPermission();
    }
    final nativeTask = _taskFor(task);
    final existing = await _downloader.database.recordForId(task.id);
    if (existing != null) {
      if (existing.status == bd.TaskStatus.complete) {
        return _downloadedFile(nativeTask);
      }
      if (existing.status == bd.TaskStatus.paused) {
        if (await _resumeExisting(nativeTask)) {
          return _waitForExisting(
            nativeTask,
            cancellationToken: cancellationToken,
            onProgress: onProgress,
          );
        }
      }
      if (existing.status.isNotFinalState &&
          existing.status != bd.TaskStatus.paused) {
        return _waitForExisting(
          nativeTask,
          cancellationToken: cancellationToken,
          onProgress: onProgress,
        );
      }
      await _downloader.database.deleteRecordWithId(task.id);
    }

    Timer? cancellationTimer;
    var pauseRequested = false;
    if (cancellationToken != null) {
      cancellationTimer = Timer.periodic(const Duration(milliseconds: 250), (
        timer,
      ) {
        if (!cancellationToken.isCancelled || pauseRequested) return;
        pauseRequested = true;
        unawaited(_downloader.pause(nativeTask));
      });
    }
    try {
      final update = await _downloader.download(
        nativeTask,
        onProgress: onProgress,
      );
      if (update.status == bd.TaskStatus.complete) {
        return await _downloadedFile(nativeTask);
      }
      if (update.status == bd.TaskStatus.paused ||
          update.status == bd.TaskStatus.canceled ||
          cancellationToken?.isCancelled == true) {
        throw const DownloadCancelledException();
      }
      throw HttpException(
        '后台下载失败${update.exception == null ? '' : '：${update.exception}'}',
      );
    } finally {
      cancellationTimer?.cancel();
    }
  }

  static Future<bool> enqueue(DownloadTaskRecord task) async {
    if (!supportsNative) return false;
    await initialize();
    await requestNotificationPermission();
    final existing = await _downloader.database.recordForId(task.id);
    if (existing != null && existing.status.isNotFinalState) return true;
    if (existing != null) {
      await _downloader.database.deleteRecordWithId(task.id);
    }
    return _downloader.enqueue(_taskFor(task));
  }

  static Future<DownloadedFile> _waitForExisting(
    bd.DownloadTask task, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    var pauseRequested = false;
    while (true) {
      if (cancellationToken?.isCancelled == true && !pauseRequested) {
        pauseRequested = true;
        await pauseTask(task.taskId);
      }
      final record = await _downloader.database.recordForId(task.taskId);
      if (record == null) {
        throw HttpException('后台下载任务不存在');
      }
      onProgress?.call(record.progress >= 0 ? record.progress : null);
      switch (record.status) {
        case bd.TaskStatus.complete:
          return _downloadedFile(task);
        case bd.TaskStatus.failed:
        case bd.TaskStatus.notFound:
          throw HttpException(
            '后台下载失败${record.exception == null ? '' : '：${record.exception}'}',
          );
        case bd.TaskStatus.paused:
        case bd.TaskStatus.canceled:
          throw const DownloadCancelledException();
        case bd.TaskStatus.enqueued:
        case bd.TaskStatus.running:
        case bd.TaskStatus.waitingToRetry:
          await Future<void>.delayed(const Duration(milliseconds: 400));
      }
    }
  }

  static Future<bool> _resumeExisting(bd.DownloadTask task) async {
    final resumed = await _downloader.resume(task);
    if (!resumed) {
      await _downloader.database.deleteRecordWithId(task.taskId);
    }
    return resumed;
  }

  static Future<void> pauseTask(String taskId) async {
    if (!supportsNative) return;
    await initialize();
    final task = await _downloader.taskForId(taskId);
    final candidate = task is bd.DownloadTask
        ? task
        : (await _downloader.database.recordForId(taskId))?.task;
    if (candidate is bd.DownloadTask) {
      await _downloader.pause(candidate);
    }
  }

  static Future<void> cancelTask(String taskId) async {
    if (!supportsNative) return;
    await initialize();
    final candidate = await _downloader.taskForId(taskId);
    if (candidate != null) {
      await _downloader.cancelTaskWithId(taskId);
    }
    await _downloader.database.deleteRecordWithId(taskId);
  }

  static Future<DownloadedFile> _downloadedFile(bd.DownloadTask task) async {
    return DownloadedFile(name: task.filename, path: await task.filePath());
  }
}

class DownloadTaskService {
  static bool _resuming = false;
  static Future<void> _writeQueue = Future<void>.value();

  static Future<T> _withWriteLock<T>(Future<T> Function() action) {
    final previous = _writeQueue;
    final release = Completer<void>();
    _writeQueue = release.future;
    final operation = previous.then((_) => action());
    return operation.whenComplete(() {
      if (!release.isCompleted) release.complete();
    });
  }

  static Future<List<DownloadTaskRecord>> list() async {
    final file = await _file();
    if (!await file.exists()) return [];
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return [];
      final tasks = decoded
          .whereType<Map>()
          .map(
            (item) =>
                DownloadTaskRecord.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
      tasks.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return tasks;
    } catch (_) {
      return [];
    }
  }

  static Future<DownloadTaskRecord> enqueue({
    required String url,
    required String fileName,
    required String title,
  }) => _withWriteLock(() async {
    FileService.validateUrl(url);
    final task = DownloadTaskRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      url: url.trim(),
      fileName: fileName,
      title: title,
      status: DownloadTaskStatus.queued,
      updatedAt: DateTime.now(),
    );
    final tasks = await list();
    tasks.insert(0, task);
    await _save(tasks);
    return task;
  });

  static Future<DownloadedFile> run(
    DownloadTaskRecord task, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
    bool requestNotifications = true,
  }) async {
    task.status = DownloadTaskStatus.downloading;
    task.error = null;
    task.updatedAt = DateTime.now();
    await _update(task);
    try {
      final downloaded = BackgroundDownloadService.supportsNative
          ? await BackgroundDownloadService.download(
              task,
              cancellationToken: cancellationToken,
              onProgress: (progress) {
                if (progress != null) task.progress = progress;
                onProgress?.call(progress);
              },
              requestNotifications: requestNotifications,
            )
          : await FileService.downloadText(
              url: task.url,
              fileName: task.fileName,
              cancellationToken: cancellationToken,
              onProgress: (progress) {
                if (progress != null) task.progress = progress;
                onProgress?.call(progress);
              },
            );
      task.status = DownloadTaskStatus.completed;
      task.progress = 1;
      task.updatedAt = DateTime.now();
      await _update(task);
      return downloaded;
    } catch (error) {
      task.status = error is DownloadCancelledException
          ? DownloadTaskStatus.paused
          : DownloadTaskStatus.failed;
      task.error = '$error';
      task.updatedAt = DateTime.now();
      await _update(task);
      rethrow;
    }
  }

  static Future<bool> enqueueInBackground(DownloadTaskRecord task) async {
    if (!BackgroundDownloadService.supportsNative) {
      try {
        await run(task);
        return true;
      } catch (_) {
        return false;
      }
    }
    task.status = DownloadTaskStatus.queued;
    task.error = null;
    task.updatedAt = DateTime.now();
    await _update(task);
    try {
      final accepted = await BackgroundDownloadService.enqueue(task);
      if (!accepted) {
        task.status = DownloadTaskStatus.failed;
        task.error = '系统未接受后台下载任务';
        task.updatedAt = DateTime.now();
        await _update(task);
      }
      return accepted;
    } catch (error) {
      task.status = DownloadTaskStatus.failed;
      task.error = '$error';
      task.updatedAt = DateTime.now();
      await _update(task);
      return false;
    }
  }

  static Future<void> resumePending() async {
    if (_resuming) return;
    _resuming = true;
    try {
      if (BackgroundDownloadService.supportsNative) {
        await BackgroundDownloadService.initialize();
      }
      final tasks = await list();
      for (final task in tasks) {
        if (task.status != DownloadTaskStatus.queued &&
            task.status != DownloadTaskStatus.downloading) {
          continue;
        }
        if (BackgroundDownloadService.supportsNative) {
          final nativeRecord = await bd.FileDownloader().database.recordForId(
            task.id,
          );
          if (nativeRecord != null && nativeRecord.status.isNotFinalState) {
            continue;
          }
        }
        try {
          await run(task, requestNotifications: false);
        } catch (_) {
          // The task retains its failure state and can be retried from the UI.
        }
      }
    } finally {
      _resuming = false;
    }
  }

  static Future<int> removeCompleted() async {
    return _withWriteLock(() async {
      final tasks = await list();
      final completed = tasks
          .where((task) => task.status == DownloadTaskStatus.completed)
          .toList();
      if (completed.isEmpty) return 0;
      for (final task in completed) {
        if (BackgroundDownloadService.supportsNative) {
          await BackgroundDownloadService.cancelTask(task.id);
        }
      }
      await _save(
        tasks
            .where((task) => task.status != DownloadTaskStatus.completed)
            .toList(),
      );
      return completed.length;
    });
  }

  static Future<void> remove(DownloadTaskRecord task) async {
    if (BackgroundDownloadService.supportsNative) {
      await BackgroundDownloadService.cancelTask(task.id);
    }
    await _withWriteLock(() async {
      final tasks = await list();
      tasks.removeWhere((item) => item.id == task.id);
      await _save(tasks);
    });
  }

  static Future<void> cancelAllAndClear() async {
    await _withWriteLock(() async {
      final tasks = await list();
      if (BackgroundDownloadService.supportsNative) {
        for (final task in tasks) {
          await BackgroundDownloadService.cancelTask(task.id);
        }
      }
      await _save(const []);
    });
  }

  static Future<void> applyNativeStatus(
    String id,
    bd.TaskStatus status,
    String? error,
  ) => _withWriteLock(() async {
    final tasks = await list();
    final matching = tasks.where((item) => item.id == id);
    final task = matching.isEmpty ? null : matching.first;
    if (task == null) return;
    task.status = switch (status) {
      bd.TaskStatus.enqueued => DownloadTaskStatus.queued,
      bd.TaskStatus.running ||
      bd.TaskStatus.waitingToRetry => DownloadTaskStatus.downloading,
      bd.TaskStatus.complete => DownloadTaskStatus.completed,
      bd.TaskStatus.paused ||
      bd.TaskStatus.canceled => DownloadTaskStatus.paused,
      bd.TaskStatus.failed ||
      bd.TaskStatus.notFound => DownloadTaskStatus.failed,
    };
    if (status == bd.TaskStatus.complete) task.progress = 1;
    task.error = error;
    task.updatedAt = DateTime.now();
    await _save(tasks);
  });

  static final _progressUpdatedAt = <String, DateTime>{};

  static Future<void> applyNativeProgress(String id, double progress) {
    final now = DateTime.now();
    final previous = _progressUpdatedAt[id];
    if (progress < 1 &&
        previous != null &&
        now.difference(previous) < const Duration(milliseconds: 500)) {
      return Future<void>.value();
    }
    _progressUpdatedAt[id] = now;
    return _withWriteLock(() async {
      final tasks = await list();
      final matching = tasks.where((item) => item.id == id);
      if (matching.isEmpty) return;
      final task = matching.first;
      task.progress = progress.clamp(0, 1).toDouble();
      task.updatedAt = now;
      await _save(tasks);
    });
  }

  static Future<void> _update(DownloadTaskRecord task) =>
      _withWriteLock(() async {
        final tasks = await list();
        final index = tasks.indexWhere((item) => item.id == task.id);
        if (index >= 0) {
          tasks[index] = task;
        } else {
          tasks.insert(0, task);
        }
        await _save(tasks);
      });

  static Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    final taskDirectory = Directory('${directory.path}/downloads');
    await taskDirectory.create(recursive: true);
    return File('${taskDirectory.path}/tasks.json');
  }

  static Future<void> _save(List<DownloadTaskRecord> tasks) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
      flush: true,
    );
  }
}

class VoiceAssetService {
  static const voiceBaseUrl =
      'https://storage.sekai.best/sekai-jp-assets/sound/scenario/voice';

  static String urlFor(String voiceId) {
    final clean = voiceId.trim();
    if (clean.isEmpty) throw const FormatException('语音 ID 为空');
    if (clean.startsWith('systemvoice:')) {
      final parts = clean.split(':');
      if (parts.length != 4 ||
          parts[1].isEmpty ||
          parts[2].isEmpty ||
          parts[3].isEmpty) {
        throw const FormatException('系统语音 ID 格式无效');
      }
      return StoryDataSource.fromName(
        parts[1] == StoryDataSource.harukiNeo.cacheKey
            ? StoryDataSource.harukiNeo.name
            : StoryDataSource.sekaiBest.name,
      ).systemVoiceUrl(parts[2], parts[3]);
    }
    final assetName = clean.endsWith('.mp3') ? clean : '$clean.mp3';
    return '$voiceBaseUrl/$assetName';
  }

  static Future<DownloadedFile> download(String voiceId) async {
    final safeId = voiceId.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
    return FileService.downloadBinary(
      url: urlFor(voiceId),
      fileName: 'voice_$safeId${safeId.endsWith('.mp3') ? '' : '.mp3'}',
      reuseExisting: true,
    );
  }
}

class VoicePlaybackService {
  static final AudioPlayer _player = AudioPlayer();
  static String? _currentVoiceId;

  static String? get currentVoiceId => _currentVoiceId;

  static Future<void> toggle(String voiceId) async {
    if (_currentVoiceId == voiceId && _player.playing) {
      await _player.pause();
      return;
    }
    final file = await VoiceAssetService.download(voiceId);
    await _player.setFilePath(file.path);
    _currentVoiceId = voiceId;
    await _player.play();
  }

  static Future<void> stop() async {
    await _player.stop();
    _currentVoiceId = null;
  }
}

class CatalogService {
  static const _sourceTypes = [
    'events',
    'eventStories',
    'worldBlooms',
    'unitStories',
    'specialStories',
    'cards',
    'cardEpisodes',
    'eventCards',
    'actionSets',
    'areas',
    'character2ds',
    'systemLive2ds',
  ];

  static Future<StoryCatalog> load({
    bool refresh = false,
    StoryDataSource? source,
  }) async {
    final selectedSource = source ?? await _configuredSource();
    final loaded = await Future.wait(
      _sourceTypes.map((type) async {
        final name = '$type.json';
        final text = await _loadSource(
          name: name,
          url: selectedSource.indexUrl(type),
          refresh: refresh,
          cacheKey: selectedSource.cacheKey,
        );
        return MapEntry(name, text);
      }),
    );
    final values = <String, List<dynamic>>{};
    for (final entry in loaded) {
      final decoded = jsonDecode(entry.value.replaceFirst('\uFEFF', ''));
      if (decoded is! List) {
        throw FormatException('${entry.key} 不是 JSON 数组');
      }
      values[entry.key] = decoded;
    }

    return StoryCatalog.fromJson(
      events: values['events.json'] ?? const [],
      eventStories: values['eventStories.json'] ?? const [],
      worldBlooms: values['worldBlooms.json'] ?? const [],
      unitStories: values['unitStories.json'] ?? const [],
      specialStories: values['specialStories.json'] ?? const [],
      cards: values['cards.json'] ?? const [],
      eventCards: values['eventCards.json'] ?? const [],
      actionSets: values['actionSets.json'] ?? const [],
      areas: values['areas.json'] ?? const [],
      character2ds: values['character2ds.json'] ?? const [],
      cardEpisodes: values['cardEpisodes.json'] ?? const [],
      systemLive2ds: values['systemLive2ds.json'] ?? const [],
      source: selectedSource,
    );
  }

  static Future<String> loadRaw({
    required String name,
    required String url,
    bool refresh = false,
    String? cacheKey,
  }) => _loadSource(name: name, url: url, refresh: refresh, cacheKey: cacheKey);

  static bool isJsonDocument(String content) {
    try {
      jsonDecode(content.replaceFirst('\uFEFF', ''));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<String> _loadSource({
    required String name,
    required String url,
    required bool refresh,
    String? cacheKey,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final cacheDirectory = Directory('${directory.path}/catalog');
    await cacheDirectory.create(recursive: true);
    final prefix = cacheKey == null || cacheKey.isEmpty ? '' : '${cacheKey}_';
    final file = File('${cacheDirectory.path}/$prefix$name');

    if (!refresh) {
      final cached = await _readValidCache(file);
      if (cached != null) return cached;
    }

    try {
      final content = await FileService.fetchText(url);
      if (!isJsonDocument(content)) {
        throw const FormatException('服务器返回的目录不是有效 JSON');
      }
      await file.writeAsString(content, flush: true);
      return content;
    } catch (error) {
      final cached = await _readValidCache(file);
      if (cached != null) return cached;
      throw Exception('无法加载 $name：$error');
    }
  }

  static Future<String?> _readValidCache(File file) async {
    if (!await file.exists()) return null;
    try {
      final content = await file.readAsString();
      if (isJsonDocument(content)) return content;
    } catch (_) {
      // A damaged cache should be discarded and fetched again.
    }
    try {
      await file.delete();
    } catch (_) {
      // A read-only cache must not prevent a network refresh attempt.
    }
    return null;
  }

  static Future<StoryDataSource> _configuredSource() async {
    return StoryDataSource.fromName(await SettingsService.loadDataSourceName());
  }
}

class CharacterDirectoryService {
  static Future<CharacterDirectory> load({bool refresh = false}) async {
    final source = StoryDataSource.fromName(
      await SettingsService.loadDataSourceName(),
    );
    final gameCharacters = await CatalogService.loadRaw(
      name: 'gameCharacters.json',
      url: source.indexUrl('gameCharacters'),
      refresh: refresh,
      cacheKey: source.cacheKey,
    );
    final character2ds = await CatalogService.loadRaw(
      name: 'character2ds.json',
      url: source.indexUrl('character2ds'),
      refresh: refresh,
      cacheKey: source.cacheKey,
    );
    final gameDecoded = jsonDecode(gameCharacters);
    final character2dDecoded = jsonDecode(character2ds);
    if (gameDecoded is! List || character2dDecoded is! List) {
      throw const FormatException('角色目录不是 JSON 数组');
    }
    return CharacterDirectory.fromJson(
      gameCharacters: gameDecoded,
      character2ds: character2dDecoded,
    );
  }
}

class CharacterImageService {
  const CharacterImageService._();

  static const imageBaseUrl =
      'https://raw.githubusercontent.com/Sekai-World/sekai-viewer/dev/src/assets/chara_icons';

  static Uri? avatarUri(CharacterProfile profile) {
    if (profile.id < 1 || profile.id > 26) return null;
    return Uri.parse('$imageBaseUrl/chr_ts_${profile.id}.png');
  }
}

class ProjectService {
  static Future<bool> exists(ProjectSnapshot project) async {
    final directory = await _directory();
    return File('${directory.path}/${project.id}.sekai-project.json').exists();
  }

  static Future<List<ProjectSnapshot>> listProjects() async {
    final directory = await _directory();
    if (!await directory.exists()) return const [];
    final projects = <ProjectSnapshot>[];
    await for (final entity in directory.list()) {
      if (entity is! File || !entity.path.endsWith('.sekai-project.json')) {
        continue;
      }
      try {
        final decoded = jsonDecode(await entity.readAsString());
        if (decoded is Map) {
          projects.add(
            ProjectSnapshot.fromJson(Map<String, dynamic>.from(decoded)),
          );
        }
      } catch (_) {
        // A damaged project should not prevent other projects from opening.
      }
    }
    projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return projects;
  }

  static Future<void> save(ProjectSnapshot project) async {
    final directory = await _directory();
    await directory.create(recursive: true);
    final file = File('${directory.path}/${project.id}.sekai-project.json');
    await file.writeAsString(jsonEncode(project.toJson()), flush: true);
  }

  static Future<void> delete(ProjectSnapshot project) async {
    final directory = await _directory();
    final file = File('${directory.path}/${project.id}.sekai-project.json');
    if (await file.exists()) await file.delete();
  }

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    return Directory('${root.path}/projects');
  }
}

class ProjectSaveQueue {
  ProjectSaveQueue(this._save);

  final Future<void> Function(ProjectSnapshot project) _save;
  Future<void> _tail = Future<void>.value();

  Future<void> enqueue(ProjectSnapshot project) {
    final next = _tail.then((_) => _save(project));
    _tail = next.then<void>((_) {}, onError: (_, _) {});
    return next;
  }
}

class SettingsService {
  static Future<String?> loadDataSourceName() async {
    final settings = await _read();
    return settings['dataSource'] is String
        ? settings['dataSource'] as String
        : null;
  }

  static Future<void> saveDataSourceName(String name) async {
    final settings = await _read();
    settings['dataSource'] = name;
    await _write(settings);
  }

  static Future<String?> loadThemeMode() async {
    final settings = await _read();
    return settings['themeMode'] is String
        ? settings['themeMode'] as String
        : null;
  }

  static Future<void> saveThemeMode(String mode) async {
    final settings = await _read();
    settings['themeMode'] = mode;
    await _write(settings);
  }

  static Future<double?> loadTextScale() async {
    final settings = await _read();
    final value = settings['textScale'];
    if (value is! num) return null;
    final scale = value.toDouble();
    return scale >= 0.8 && scale <= 1.5 ? scale : null;
  }

  static Future<void> saveTextScale(double scale) async {
    final settings = await _read();
    settings['textScale'] = scale.clamp(0.8, 1.5).toDouble();
    await _write(settings);
  }

  static Future<Map<String, dynamic>> _read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return {};
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      // Invalid settings should fall back to defaults.
    }
    return {};
  }

  static Future<void> _write(Map<String, dynamic> settings) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(settings), flush: true);
  }

  static Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/settings.json');
  }
}
