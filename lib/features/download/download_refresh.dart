part of 'download_page.dart';

extension _DownloadRefresh on _DownloadPageState {
  Future<void> _refreshFiles() async {
    final files = await FileService.listDownloads();
    if (!mounted) return;
    _update(() {
      _files = files;
      _refreshLegacyLabels();
    });
  }

  void _refreshLegacyLabels() {
    _legacyLabels =
        _catalog?.legacyDownloadLabels(_files.map((file) => file.name)) ??
        const {};
  }

  Future<void> _refreshTasks() async {
    final tasks = await DownloadTaskService.list();
    if (mounted) {
      _update(() => _tasks = tasks);
      _syncTaskPolling(tasks);
    }
  }

  void _syncTaskPolling(List<DownloadTaskRecord> tasks) {
    final hasActiveTask = tasks.any(
      (task) =>
          task.status == DownloadTaskStatus.queued ||
          task.status == DownloadTaskStatus.downloading,
    );
    if (hasActiveTask && _taskPollTimer == null) {
      _taskPollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        unawaited(_refreshTasks());
        unawaited(_refreshFiles());
      });
    } else if (!hasActiveTask) {
      _taskPollTimer?.cancel();
      _taskPollTimer = null;
    }
  }
}
