part of 'download_page.dart';

extension _DownloadExecution on _DownloadPageState {
  Future<void> _downloadChapter() async {
    final chapter = _selectedChapter;
    if (chapter == null) {
      _update(() => _message = '当前目录没有可下载的章节');
      return;
    }
    if (chapter.generatedContent != null) {
      await _downloadGeneratedChapter(chapter, openScript: true);
      return;
    }
    final task = await _taskFor(
      url: chapter.url,
      fileName: chapter.fileName,
      title: chapter.title,
    );
    if (!mounted) return;
    final origin = _catalog?.source;
    final story = _selectedCollection;
    await _runTask(
      task,
      openScript: true,
      successMessage: '已下载并打开：${chapter.title}',
      alternatives: origin == null || story == null
          ? null
          : () => _alternateChapters(origin, story, chapter),
    );
  }

  Stream<StoryChapter> _alternateChapters(
    StoryDataSource origin,
    StoryCollection story,
    StoryChapter chapter,
  ) async* {
    for (final source in await DownloadSourceService.ordered()) {
      if (source.cacheKey == origin.cacheKey) continue;
      try {
        final catalog = await CatalogService.load(source: source);
        final sameStory = catalog
            .forCategory(story.category)
            .where((item) => item.id == story.id)
            .firstOrNull;
        final matches = sameStory?.chapters.where(
          (item) =>
              item.scenarioId == chapter.scenarioId && item.url.isNotEmpty,
        );
        if (matches != null && matches.length == 1) yield matches.single;
      } catch (_) {
        // An unavailable mirror must not prevent trying the next one.
      }
    }
  }

  Future<void> _downloadGeneratedChapter(
    StoryChapter chapter, {
    required bool openScript,
  }) async {
    final content = chapter.generatedContent;
    if (content == null) return;
    if (!mounted || _downloading) return;
    _update(() {
      _downloading = true;
      _downloadProgress = null;
      _message = '正在生成：${chapter.title}';
    });
    try {
      final downloaded = await FileService.saveGeneratedJson(
        fileName: chapter.fileName,
        content: content,
      );
      await _refreshFiles();
      if (openScript && mounted) {
        await widget.onScriptDownloaded(
          ScriptDocument.fromJsonText(downloaded.name, content),
        );
      }
      if (mounted) _update(() => _message = '已生成并打开：${chapter.title}');
    } catch (error) {
      if (mounted) _update(() => _message = '生成失败：$error');
    } finally {
      if (mounted) {
        _update(() {
          _downloading = false;
          _downloadProgress = null;
        });
      }
    }
  }

  Future<void> _downloadAllChapters() async {
    final collection = _selectedCollection;
    if (collection == null || collection.chapters.isEmpty) {
      _update(() => _message = '当前故事没有可下载章节');
      return;
    }
    if (_chaptersFor(collection)
        .every((chapter) => chapter.generatedContent != null)) {
      var generated = 0;
      for (final chapter in _chaptersFor(collection)) {
        final content = chapter.generatedContent;
        if (content == null) continue;
        try {
          await FileService.saveGeneratedJson(
            fileName: chapter.fileName,
            content: content,
          );
          generated++;
        } catch (_) {
          // The final status message reports the successfully generated files.
        }
      }
      await _refreshFiles();
      if (mounted) _update(() => _message = '已生成 $generated 个主界面语音剧本');
      return;
    }
    final existing = await DownloadTaskService.list();
    var added = 0;
    var skipped = 0;
    for (final chapter in _chaptersFor(collection)) {
      final previous = existing.where(
        (task) => task.url == chapter.url && task.fileName == chapter.fileName,
      );
      final task = previous.isEmpty
          ? await DownloadTaskService.enqueue(
              url: chapter.url,
              fileName: chapter.fileName,
              title: chapter.title,
            )
          : previous.first;
      if (task.status == DownloadTaskStatus.completed) {
        skipped++;
        continue;
      }
      if (await DownloadTaskService.enqueueInBackground(task)) {
        added++;
      }
    }
    await _refreshTasks();
    if (mounted) {
      _update(() {
        _panel = _DownloadPanel.tasks;
        _message = '已加入 $added 个后台下载任务，跳过 $skipped 个已完成章节';
      });
    }
  }

  void _cancelDownload() {
    _downloadToken?.cancel();
    final task = _activeTask;
    if (task != null) unawaited(BackgroundDownloadService.pauseTask(task.id));
    if (mounted) _update(() => _message = '正在取消下载…');
  }

  Future<DownloadTaskRecord> _taskFor({
    required String url,
    required String fileName,
    required String title,
  }) async {
    final existing = (await DownloadTaskService.list()).where(
      (task) =>
          task.url == url.trim() &&
          task.fileName == fileName &&
          task.status != DownloadTaskStatus.completed,
    );
    return existing.isEmpty
        ? DownloadTaskService.enqueue(
            url: url,
            fileName: fileName,
            title: title,
          )
        : existing.first;
  }

  Future<void> _runTask(
    DownloadTaskRecord task, {
    bool openScript = false,
    required String successMessage,
    Stream<StoryChapter> Function()? alternatives,
  }) async {
    if (!mounted || _downloading) return;
    final token = DownloadCancellationToken();
    _downloadToken = token;
    _activeTask = task;
    _update(() {
      _downloading = true;
      _downloadProgress = 0;
      _message = '正在下载：${task.title}';
    });
    Future<ScriptDocument?> download(DownloadTaskRecord attempt) async {
      ScriptDocument? result;
      await DownloadTaskService.run(
        attempt,
        cancellationToken: token,
        onProgress: (progress) {
          if (mounted) _update(() => _downloadProgress = progress);
        },
        validate: openScript
            ? (downloaded) async {
                final content = await File(downloaded.path).readAsString();
                final script = ScriptDocument.fromJsonText(
                  downloaded.name,
                  content,
                );
                if (script.lines.isEmpty) {
                  throw const FormatException('剧本没有可编辑事件');
                }
                result = script;
              }
            : null,
      );
      return result;
    }

    try {
      ScriptDocument? script;
      try {
        script = await download(task);
      } catch (error) {
        if (alternatives == null || token.isCancelled) rethrow;
        Object lastError = error;
        var succeeded = false;
        await for (final alternative in alternatives()) {
          if (!mounted || token.isCancelled) {
            throw const DownloadCancelledException();
          }
          final attempt = await _taskFor(
            url: alternative.url,
            fileName: alternative.fileName,
            title: alternative.title,
          );
          if (!mounted || token.isCancelled) {
            throw const DownloadCancelledException();
          }
          _update(() {
            _activeTask = attempt;
            _downloadProgress = 0;
            _message = '正在从备用源下载：${attempt.title}';
          });
          try {
            script = await download(attempt);
            succeeded = true;
            break;
          } catch (failure) {
            if (token.isCancelled) rethrow;
            lastError = failure;
          }
        }
        if (token.isCancelled) throw const DownloadCancelledException();
        if (!succeeded) throw lastError;
      }
      if (!mounted) return;
      await _refreshFiles();
      if (script != null && mounted && !token.isCancelled) {
        await widget.onScriptDownloaded(script);
      }
      if (mounted) _update(() => _message = successMessage);
    } catch (error) {
      if (mounted) {
        _update(
          () => _message = error is DownloadCancelledException
              ? '已暂停下载，可在任务列表中继续'
              : '下载失败：$error',
        );
      }
    } finally {
      await _refreshTasks();
      if (mounted) {
        _update(() {
          _downloading = false;
          _downloadToken = null;
          _activeTask = null;
          _downloadProgress = null;
        });
      }
    }
  }
}
