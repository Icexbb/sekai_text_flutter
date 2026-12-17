part of 'download_page.dart';

extension _DownloadFileActions on _DownloadPageState {
  Future<void> _resumeTask(DownloadTaskRecord task) async {
    if (_batchSubmitting) return;
    await _runTask(
      task,
      successMessage: uiMessages.downloadFileActions1(task.displayName),
    );
  }

  Future<void> _removeTask(DownloadTaskRecord task) async {
    if (_activeTask?.id == task.id) {
      if (mounted) _update(() => _message = UiText.downloadFileActions2);
      return;
    }
    final active =
        task.status == DownloadTaskStatus.queued ||
        task.status == DownloadTaskStatus.downloading ||
        task.status == DownloadTaskStatus.paused;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          active ? UiText.downloadFileActions3 : UiText.downloadFileActions4,
        ),
        content: Text(
          active
              ? uiMessages.downloadFileActions5(
                  task.title.isEmpty ? task.displayName : task.title,
                )
              : UiText.downloadFileActions6,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              active
                  ? UiText.downloadFileActions7
                  : UiText.downloadFileActions8,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DownloadTaskService.remove(task);
    await _refreshTasks();
    if (mounted) _update(() => _message = UiText.downloadFileActions9);
  }

  Future<void> _clearCompletedTasks() async {
    final count = await DownloadTaskService.removeCompleted();
    await _refreshTasks();
    if (mounted) {
      _update(
        () => _message = count == 0
            ? UiText.downloadFileActions10
            : uiMessages.downloadFileActions11('$count'),
      );
    }
  }

  String _taskStatusLabel(DownloadTaskStatus status) => switch (status) {
    DownloadTaskStatus.pending => UiText.downloadFileActions12,
    DownloadTaskStatus.queued => UiText.downloadFileActions13,
    DownloadTaskStatus.downloading => UiText.downloadFileActions14,
    DownloadTaskStatus.paused => UiText.downloadFileActions15,
    DownloadTaskStatus.completed => UiText.downloadFileActions16,
    DownloadTaskStatus.failed => UiText.downloadFileActions17,
    DownloadTaskStatus.cancelled => UiText.downloadFileActions18,
  };

  Future<void> _openDownloaded(DownloadedFile downloaded) async {
    try {
      final content = await File(downloaded.path).readAsString();
      if (!mounted) return;
      final origin = _origin(downloaded);
      final script = ScriptDocument.fromJsonText(
        origin.fileName,
        content,
        origin: origin,
      );
      await widget.onScriptDownloaded(script);
      if (mounted) {
        _update(
          () => _message = uiMessages.downloadFileActions19(origin.fileName),
        );
      }
    } on ProjectSwitchBlocked {
      // The current project's recovery dialog already handled the failure.
    } catch (error) {
      if (mounted) {
        _update(() => _message = uiMessages.downloadFileActions20('$error'));
      }
    }
  }

  Future<void> _deleteDownloaded(DownloadedFile downloaded) async {
    final name = _origin(downloaded).fileName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(UiText.downloadFileActions21),
        content: Text(uiMessages.downloadFileActions22(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(UiText.downloadFileActions23),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await FileService.deleteDownload(downloaded);
      await _refreshFiles();
      if (mounted) {
        _update(() => _message = uiMessages.downloadFileActions24(name));
      }
    } catch (error) {
      if (mounted) {
        _update(() => _message = uiMessages.downloadFileActions25('$error'));
      }
    }
  }

  Future<void> _fileAction(DownloadedFile file, {required bool share}) async {
    try {
      if (share) {
        final box = context.findRenderObject() as RenderBox;
        await FileService.shareDownload(
          file,
          _origin(file).fileName,
          box.localToGlobal(Offset.zero) & box.size,
        );
      } else {
        await FileService.openDownloadFolder(file);
      }
    } catch (error) {
      if (mounted) {
        _update(
          () => _message = uiMessages.downloadFileActions26(
            share ? UiText.downloadFileActions27 : UiText.downloadFileActions28,
            '$error',
          ),
        );
      }
    }
  }

  Future<void> _showDownloadedFileActions(DownloadedFile file) {
    final name = file.name.toLowerCase();
    return showWorkspaceActions(
      context,
      title: _origin(file).fileName,
      actions: [
        if (Platform.isWindows || Platform.isMacOS || Platform.isLinux)
          (
            Icons.folder_open,
            UiText.downloadFileActions28,
            () => _fileAction(file, share: false),
          ),
        if (Platform.isAndroid || Platform.isIOS)
          (
            Icons.share_outlined,
            UiText.downloadFileActions27,
            () => _fileAction(file, share: true),
          ),
        if (!name.endsWith('.txt'))
          (
            Icons.menu_book_outlined,
            UiText.downloadFileActions29,
            () => _openDownloaded(file),
          ),
        if (!name.endsWith('.json')) ...[
          (
            Icons.translate,
            UiText.appShell15,
            () => widget.onDownloadedTranslation(file, false),
          ),
          (
            Icons.compare_arrows,
            UiText.appShell16,
            () => widget.onDownloadedTranslation(file, true),
          ),
        ],
        (
          Icons.delete_outline,
          UiText.downloadFileActions30,
          () => _deleteDownloaded(file),
        ),
      ],
    );
  }
}
