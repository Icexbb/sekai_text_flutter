part of 'download_page.dart';

extension _DownloadExecution on _DownloadPageState {
  Future<void> _stageAreaResults(List<StoryChapter> chapters) async {
    if (_batchSubmitting || _downloading || chapters.isEmpty) return;
    _update(() => _batchSubmitting = true);
    try {
      final count = await DownloadTaskService.stageChapters(
        chapters,
        conflictPolicy: _conflictPolicy,
      );
      await _refreshTasks();
      if (mounted) {
        _update(() {
          _panel = _DownloadPanel.tasks;
          _message = count == 0
              ? UiText.downloadExecution1
              : uiMessages.downloadExecution2('$count');
        });
      }
    } catch (error) {
      if (mounted) {
        _update(() => _message = uiMessages.downloadExecution3('$error'));
      }
    } finally {
      if (mounted) _update(() => _batchSubmitting = false);
    }
  }

  Future<void> _startPendingTasks() async {
    if (_batchSubmitting || _downloading) return;
    final pending = _tasks
        .where((task) => task.status == DownloadTaskStatus.pending)
        .toList();
    _update(() => _batchSubmitting = true);
    try {
      var submitted = 0;
      for (final task in pending) {
        if (await DownloadTaskService.enqueueInBackground(task)) submitted++;
      }
      await _refreshTasks();
      await _refreshFiles();
      if (mounted) {
        _update(
          () => _message = uiMessages.downloadExecution4(
            '$submitted',
            '${pending.length - submitted}',
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        _update(() => _message = uiMessages.downloadExecution5('$error'));
      }
    } finally {
      if (mounted) _update(() => _batchSubmitting = false);
    }
  }

  Future<void> _downloadSelectedChapters() async {
    if (_downloading || _batchSubmitting) return;
    final chapters = _selectedChapters;
    if (chapters.isEmpty) return;
    _update(() => _batchSubmitting = true);
    try {
      if (chapters.length == 1) {
        await _downloadChapter(chapters.single);
      } else {
        await _downloadChapterBatch(chapters);
      }
    } catch (error) {
      if (mounted) {
        _update(() => _message = uiMessages.downloadExecution5('$error'));
      }
    } finally {
      if (mounted) _update(() => _batchSubmitting = false);
    }
  }

  Future<void> _downloadChapter(StoryChapter chapter) async {
    final origin = _catalog?.source;
    final story = _selectedCollection;
    if (chapter.generatedContent != null) {
      await _downloadGeneratedChapter(chapter, openScript: true);
      return;
    }
    final task = await _taskFor(
      url: chapter.url,
      fileName: chapter.fileName,
      storyLabel: chapter.storyLabel,
      title: chapter.title,
    );
    if (!mounted) return;
    await _runTask(
      task,
      openScript: true,
      successMessage: uiMessages.downloadExecution6(chapter.title),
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
        final storyId = story.category == StoryCategory.area
            ? 'area:${chapter.areaId}'
            : story.id;
        final sameStory = catalog
            .forCategory(story.category)
            .where((item) => item.id == storyId)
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
      _message = uiMessages.downloadExecution7(chapter.title);
    });
    try {
      final downloaded = await FileService.saveGeneratedJson(
        fileName: chapter.fileName,
        storyLabel: chapter.storyLabel,
        content: content,
        conflictPolicy: _conflictPolicy,
      );
      await _refreshFiles();
      if (openScript && mounted) {
        await widget.onScriptDownloaded(
          ScriptDocument.fromJsonText(
            chapter.fileName,
            await File(downloaded.path).readAsString(),
            origin: StoryOrigin.resolve(
              chapter.fileName,
              label: chapter.storyLabel,
            ),
          ),
        );
      }
      if (mounted) {
        _update(() => _message = uiMessages.downloadExecution8(chapter.title));
      }
    } on ProjectSwitchBlocked {
      if (mounted) _update(() => _message = UiText.downloadExecution9);
    } catch (error) {
      if (mounted) {
        _update(() => _message = uiMessages.downloadExecution10('$error'));
      }
    } finally {
      if (mounted) {
        _update(() {
          _downloading = false;
          _downloadProgress = null;
        });
      }
    }
  }

  Future<void> _downloadChapterBatch(List<StoryChapter> chapters) async {
    final existing = await DownloadTaskService.list();
    var submitted = 0;
    var generated = 0;
    var skipped = 0;
    var failed = 0;
    final names = <String>{};
    for (final chapter in chapters) {
      try {
        if (!names.add(chapter.displayName)) {
          skipped++;
          continue;
        }
        final content = chapter.generatedContent;
        if (content != null) {
          await FileService.saveGeneratedJson(
            fileName: chapter.fileName,
            storyLabel: chapter.storyLabel,
            content: content,
            conflictPolicy: _conflictPolicy,
          );
          generated++;
          continue;
        }
        final previous = existing
            .where(
              (task) =>
                  task.url == chapter.url &&
                  task.fileName == chapter.fileName &&
                  task.storyLabel == chapter.storyLabel,
            )
            .firstOrNull;
        if (previous?.status == DownloadTaskStatus.downloading ||
            (previous?.status == DownloadTaskStatus.completed &&
                _conflictPolicy == DownloadConflictPolicy.skip &&
                await FileService.existingDownload(
                      chapter.fileName,
                      storyLabel: chapter.storyLabel,
                    ) !=
                    null)) {
          skipped++;
          continue;
        }
        final task =
            (previous != null &&
                    previous.status != DownloadTaskStatus.completed &&
                    previous.conflictPolicy == _conflictPolicy
                ? previous
                : null) ??
            await DownloadTaskService.enqueue(
              url: chapter.url,
              fileName: chapter.fileName,
              storyLabel: chapter.storyLabel,
              title: chapter.title,
              conflictPolicy: _conflictPolicy,
            );
        if (await DownloadTaskService.enqueueInBackground(task)) {
          submitted++;
        } else {
          failed++;
        }
      } catch (_) {
        failed++;
      }
    }
    await _refreshTasks();
    await _refreshFiles();
    if (!mounted) return;
    final summary = [
      if (submitted > 0)
        BackgroundDownloadService.supportsNative
            ? uiMessages.downloadExecution11('$submitted')
            : uiMessages.downloadExecution12('$submitted'),
      if (generated > 0) uiMessages.downloadExecution13('$generated'),
      if (skipped > 0) uiMessages.downloadExecution14('$skipped'),
      if (failed > 0) uiMessages.downloadExecution15('$failed'),
    ].join('，');
    _update(() {
      _panel = submitted == 0 && generated > 0
          ? _DownloadPanel.files
          : _DownloadPanel.tasks;
      _message = summary;
    });
  }

  void _cancelDownload() {
    _downloadToken?.cancel();
    final task = _activeTask;
    if (task != null) unawaited(BackgroundDownloadService.pauseTask(task.id));
    if (mounted) _update(() => _message = UiText.downloadExecution16);
  }

  Future<DownloadTaskRecord> _taskFor({
    required String url,
    required String fileName,
    required String storyLabel,
    required String title,
    DownloadConflictPolicy? conflictPolicy,
  }) async {
    final policy = conflictPolicy ?? _conflictPolicy;
    final existing = (await DownloadTaskService.list()).where(
      (task) =>
          task.url == url.trim() &&
          task.fileName == fileName &&
          task.storyLabel == storyLabel &&
          task.conflictPolicy == policy &&
          task.status != DownloadTaskStatus.completed,
    );
    return existing.isEmpty
        ? DownloadTaskService.enqueue(
            url: url,
            fileName: fileName,
            storyLabel: storyLabel,
            title: title,
            conflictPolicy: policy,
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
      _message = uiMessages.downloadExecution17(task.title);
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
                  attempt.fileName,
                  content,
                  origin: StoryOrigin.resolve(
                    attempt.fileName,
                    label: attempt.storyLabel,
                    eventTitle: _eventTitles[attempt.displayName],
                  ),
                );
                if (script.lines.isEmpty) {
                  throw const FormatException(UiText.downloadExecution18);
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
            storyLabel: alternative.storyLabel,
            title: alternative.title,
            conflictPolicy: task.conflictPolicy,
          );
          if (!mounted || token.isCancelled) {
            throw const DownloadCancelledException();
          }
          _update(() {
            _activeTask = attempt;
            _downloadProgress = 0;
            _message = uiMessages.downloadExecution19(attempt.title);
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
    } on ProjectSwitchBlocked {
      if (mounted) _update(() => _message = UiText.downloadExecution20);
    } catch (error) {
      if (mounted) {
        _update(
          () => _message = error is DownloadCancelledException
              ? UiText.downloadExecution21
              : uiMessages.downloadExecution5('$error'),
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
