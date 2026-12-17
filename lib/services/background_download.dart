part of '../services.dart';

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
    refreshNotificationLanguage();
    await _downloader.start(
      markDownloadedComplete: true,
      doRescheduleKilledTasks: true,
    );
  }

  static void refreshNotificationLanguage() {
    if (!supportsNative) return;
    _downloader.configureNotification(
      running: bd.TaskNotification(
        'Sekai Text',
        uiMessages.backgroundDownload1('{displayName}', '{progress}'),
      ),
      complete: bd.TaskNotification(
        'Sekai Text',
        uiMessages.backgroundDownload2('{displayName}'),
      ),
      error: bd.TaskNotification(
        'Sekai Text',
        uiMessages.backgroundDownload3('{displayName}'),
      ),
      paused: bd.TaskNotification(
        'Sekai Text',
        uiMessages.backgroundDownload4('{displayName}'),
      ),
      canceled: bd.TaskNotification(
        'Sekai Text',
        uiMessages.backgroundDownload5('{displayName}'),
      ),
      progressBar: true,
    );
  }

  static Future<void> _requestIosNotificationPermission() async {
    if (!Platform.isIOS) return;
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

  static Future<bd.DownloadTask> _taskFor(DownloadTaskRecord task) async {
    final root = await StorageRoot.directory();
    final folder = FileService.downloadFolder(task.storyLabel);
    final (base, directory, filename) = await bd.Task.split(
      filePath:
          '${root.path}/$folder/${FileService.sanitizeFileName(task.fileName)}',
    );
    return bd.DownloadTask(
      taskId: task.id,
      url: task.url,
      filename: filename,
      directory: directory,
      baseDirectory: base,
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
      await _requestIosNotificationPermission();
    }
    final nativeTask = await _taskFor(task);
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
        uiMessages.backgroundDownload6(
          update.exception == null ? '' : '：${update.exception}',
        ),
      );
    } finally {
      cancellationTimer?.cancel();
    }
  }

  static Future<bool> enqueue(DownloadTaskRecord task) async {
    if (!supportsNative) return false;
    await initialize();
    await _requestIosNotificationPermission();
    final existing = await _downloader.database.recordForId(task.id);
    if (existing != null && existing.status.isNotFinalState) return true;
    if (existing != null) {
      await _downloader.database.deleteRecordWithId(task.id);
    }
    return _downloader.enqueue(await _taskFor(task));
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
        throw HttpException(UiText.backgroundDownload7);
      }
      onProgress?.call(record.progress >= 0 ? record.progress : null);
      switch (record.status) {
        case bd.TaskStatus.complete:
          return _downloadedFile(task);
        case bd.TaskStatus.failed:
        case bd.TaskStatus.notFound:
          throw HttpException(
            uiMessages.backgroundDownload6(
              record.exception == null ? '' : '：${record.exception}',
            ),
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
