part of 'download_page.dart';

extension _DownloadFileActions on _DownloadPageState {
  Future<void> _resumeTask(DownloadTaskRecord task) async {
    if (_batchSubmitting) return;
    await _runTask(task, successMessage: '已完成下载：${task.displayName}');
  }

  Future<void> _removeTask(DownloadTaskRecord task) async {
    if (_activeTask?.id == task.id) {
      if (mounted) _update(() => _message = '当前下载请先暂停，再移除任务');
      return;
    }
    final active =
        task.status == DownloadTaskStatus.queued ||
        task.status == DownloadTaskStatus.downloading ||
        task.status == DownloadTaskStatus.paused;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(active ? '取消下载任务？' : '移除下载记录？'),
        content: Text(
          active
              ? '将取消“${task.title.isEmpty ? task.displayName : task.title}”的后台任务，并移除任务记录。'
              : '只移除任务记录，不删除已下载文件。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(active ? '取消并移除' : '移除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DownloadTaskService.remove(task);
    await _refreshTasks();
    if (mounted) _update(() => _message = '已移除下载任务记录');
  }

  Future<void> _clearCompletedTasks() async {
    final count = await DownloadTaskService.removeCompleted();
    await _refreshTasks();
    if (mounted) {
      _update(
        () => _message = count == 0 ? '没有已完成的任务记录' : '已清理 $count 条已完成任务记录',
      );
    }
  }

  String _taskStatusLabel(DownloadTaskStatus status) => switch (status) {
    DownloadTaskStatus.pending => '待下载',
    DownloadTaskStatus.queued => '等待中',
    DownloadTaskStatus.downloading => '上次运行中断',
    DownloadTaskStatus.paused => '已暂停',
    DownloadTaskStatus.completed => '已完成',
    DownloadTaskStatus.failed => '失败',
    DownloadTaskStatus.cancelled => '已取消',
  };

  Future<void> _openDownloaded(DownloadedFile downloaded) async {
    try {
      final content = await File(downloaded.path).readAsString();
      if (!mounted) return;
      final script = ScriptDocument.fromJsonText(
        _displayName(downloaded),
        content,
      );
      await widget.onScriptDownloaded(script);
      if (mounted) _update(() => _message = '已打开 ${_displayName(downloaded)}');
    } on ProjectSwitchBlocked {
      // The current project's recovery dialog already handled the failure.
    } catch (error) {
      if (mounted) _update(() => _message = '该文件不是可识别的剧本 JSON：$error');
    }
  }

  Future<void> _deleteDownloaded(DownloadedFile downloaded) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除下载文件？'),
        content: Text('将从应用下载目录删除“${_displayName(downloaded)}”，不会影响本地翻译项目。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await FileService.deleteDownload(downloaded);
      await _refreshFiles();
      if (mounted) _update(() => _message = '已删除 ${_displayName(downloaded)}');
    } catch (error) {
      if (mounted) _update(() => _message = '删除文件失败：$error');
    }
  }

  Future<void> _showDownloadedFileActions(DownloadedFile file) {
    final name = file.name.toLowerCase();
    return showWorkspaceActions(
      context,
      title: _displayName(file),
      actions: [
        if (!name.endsWith('.txt'))
          (Icons.menu_book_outlined, '作为剧本打开', () => _openDownloaded(file)),
        if (!name.endsWith('.json')) ...[
          (
            Icons.translate,
            '加载为译文',
            () => widget.onDownloadedTranslation(file, false),
          ),
          (
            Icons.compare_arrows,
            '加载为校对文件',
            () => widget.onDownloadedTranslation(file, true),
          ),
        ],
        (Icons.delete_outline, '删除下载文件', () => _deleteDownloaded(file)),
      ],
    );
  }
}
