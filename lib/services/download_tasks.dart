part of '../services.dart';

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
    String storyLabel = '',
    required String title,
    DownloadConflictPolicy conflictPolicy = DownloadConflictPolicy.skip,
  }) => _withWriteLock(() async {
    FileService.validateUrl(url);
    final task = DownloadTaskRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      url: url.trim(),
      fileName: fileName,
      storyLabel: storyLabel,
      title: title,
      status: DownloadTaskStatus.queued,
      conflictPolicy: conflictPolicy,
      updatedAt: DateTime.now(),
    );
    final tasks = await list();
    tasks.insert(0, task);
    await _save(tasks);
    return task;
  });

  static Future<int> stageChapters(
    List<StoryChapter> chapters, {
    DownloadConflictPolicy conflictPolicy = DownloadConflictPolicy.skip,
  }) => _withWriteLock(() async {
    final tasks = await list();
    final existing = {
      for (final task in tasks)
        if (task.status != DownloadTaskStatus.completed ||
            conflictPolicy == DownloadConflictPolicy.skip)
          (task.url, task.fileName, task.storyLabel),
    };
    final created = <DownloadTaskRecord>[];
    final now = DateTime.now();
    for (final chapter in chapters) {
      final url = chapter.url.trim();
      if (url.isEmpty ||
          !existing.add((url, chapter.fileName, chapter.storyLabel))) {
        continue;
      }
      FileService.validateUrl(url);
      created.add(
        DownloadTaskRecord(
          id: '${now.microsecondsSinceEpoch}-${created.length}',
          url: url,
          fileName: chapter.fileName,
          storyLabel: chapter.storyLabel,
          title: chapter.title,
          status: DownloadTaskStatus.pending,
          conflictPolicy: conflictPolicy,
          updatedAt: now,
        ),
      );
    }
    if (created.isNotEmpty) await _save([...created, ...tasks]);
    return created.length;
  });

  static Future<DownloadedFile> run(
    DownloadTaskRecord task, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
    Future<void> Function(DownloadedFile)? validate,
    bool requestNotifications = true,
  }) async {
    task.status = DownloadTaskStatus.downloading;
    task.error = null;
    task.updatedAt = DateTime.now();
    await _update(task);
    try {
      final replace = task.conflictPolicy == DownloadConflictPolicy.replace;
      final existing = await FileService.existingDownload(
        task.fileName,
        storyLabel: task.storyLabel,
      );
      final reuse = existing != null && !replace;
      var downloaded = reuse
          ? existing
          : BackgroundDownloadService.supportsNative && !replace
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
              storyLabel: task.storyLabel,
              stagingId: replace ? task.id : null,
              cancellationToken: cancellationToken,
              onProgress: (progress) {
                if (progress != null) task.progress = progress;
                onProgress?.call(progress);
              },
            );
      try {
        if (validate != null) await validate(downloaded);
        if (replace) {
          if (cancellationToken?.isCancelled ?? false) {
            throw const DownloadCancelledException();
          }
          downloaded = await FileService._publishDownload(downloaded);
        }
      } catch (_) {
        if (!reuse) {
          if (replace) {
            final staged = File(downloaded.path);
            if (await staged.exists()) await staged.delete();
          } else {
            await FileService.deleteDownload(downloaded);
          }
        }
        rethrow;
      }
      task.status = DownloadTaskStatus.completed;
      task.progress = 1;
      task.updatedAt = DateTime.now();
      await _update(task);
      return downloaded;
    } catch (error, stackTrace) {
      if (error is! DownloadCancelledException) {
        unawaited(
          ErrorLogService.record(error, stackTrace, operation: 'download.run'),
        );
      }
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
    final alreadyExists =
        await FileService.existingDownload(
          task.fileName,
          storyLabel: task.storyLabel,
        ) !=
        null;
    if (!BackgroundDownloadService.supportsNative ||
        task.conflictPolicy == DownloadConflictPolicy.replace ||
        alreadyExists) {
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
        unawaited(ErrorLogService.event('download.backgroundRejected'));
        task.status = DownloadTaskStatus.failed;
        task.error = UiText.downloadTasks1;
        task.updatedAt = DateTime.now();
        await _update(task);
      }
      return accepted;
    } catch (error, stackTrace) {
      unawaited(
        ErrorLogService.record(
          error,
          stackTrace,
          operation: 'download.backgroundEnqueue',
        ),
      );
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
    if (task.status != DownloadTaskStatus.failed &&
        (status == bd.TaskStatus.failed || status == bd.TaskStatus.notFound)) {
      unawaited(ErrorLogService.event('download.native.${status.name}'));
    }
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
    final directory = await StorageRoot.directory();
    return File('${directory.path}/downloads/tasks.json');
  }

  static Future<void> _save(List<DownloadTaskRecord> tasks) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
      flush: true,
    );
  }
}
