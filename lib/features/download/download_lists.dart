part of 'download_page.dart';

extension _DownloadLists on _DownloadPageState {
  List<Widget> _buildDownloadTasks() => [
    if (_tasks.isEmpty)
      ListTile(
        leading: Icon(Icons.downloading_outlined),
        title: Text(UiText.downloadLists1),
        subtitle: Text(UiText.downloadLists2),
      )
    else ...[
      Row(
        children: [
          Expanded(
            child: Text(
              UiText.downloadLists3,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_tasks.any((task) => task.status == DownloadTaskStatus.completed))
            TextButton(
              onPressed: _clearCompletedTasks,
              child: Text(UiText.downloadLists4),
            ),
        ],
      ),
      if (_tasks.any((task) => task.status == DownloadTaskStatus.pending))
        FilledButton.icon(
          onPressed: _batchSubmitting || _downloading
              ? null
              : _startPendingTasks,
          icon: const Icon(Icons.download_outlined),
          label: Text(UiText.downloadLists5),
        ),
      const SizedBox(height: 8),
      ..._tasks.map(
        (task) => Card(
          child: ListTile(
            leading: task.storyLabel.isNotEmpty
                ? null
                : Icon(
                    task.status == DownloadTaskStatus.completed
                        ? Icons.check_circle_outline
                        : Icons.downloading_outlined,
                  ),
            title: task.storyLabel.isEmpty
                ? Text(task.title.isEmpty ? task.fileName : task.title)
                : StoryFileTitle(
                    StoryOrigin.resolve(
                      task.fileName,
                      label: task.storyLabel,
                      eventTitle: _eventTitles[task.displayName],
                    ),
                  ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_taskStatusLabel(task.status)}${task.error == null ? '' : '：${task.error}'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task.progress != null &&
                    task.status != DownloadTaskStatus.completed) ...[
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: task.progress),
                  const SizedBox(height: 2),
                  Text('${(task.progress! * 100).round()}%'),
                ],
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (task.status != DownloadTaskStatus.completed &&
                    _activeTask?.id != task.id)
                  IconButton(
                    tooltip: UiText.downloadLists6,
                    onPressed: _downloading || _batchSubmitting
                        ? null
                        : () => _resumeTask(task),
                    icon: const Icon(Icons.play_arrow_outlined),
                  ),
                if (_activeTask?.id != task.id)
                  IconButton(
                    tooltip: UiText.downloadLists7,
                    onPressed: _downloading || _batchSubmitting
                        ? null
                        : () => _removeTask(task),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  ];

  StoryOrigin _origin(DownloadedFile file) {
    final name = _legacyLabels[file.name] ?? file.name;
    return StoryOrigin.resolve(
      name,
      label: file.storyLabel,
      eventTitle: _eventTitles[_legacyLabels[file.name] ?? file.displayName],
    );
  }

  List<Widget> _buildDownloadedFiles() {
    final entries = {for (final file in _files) file: _origin(file)};
    final categories = entries.values.map((e) => e.category).toSet();
    final selected = categories.contains(_fileCategory) ? _fileCategory : '';
    final visible = entries.entries.where(
      (e) => selected.isEmpty || e.value.category == selected,
    );
    return [
      if (_files.isEmpty)
        ListTile(
          leading: Icon(Icons.folder_open),
          title: Text(UiText.downloadLists8),
        )
      else
        Row(
          children: [
            PopupMenuButton<String>(
              tooltip: UiText.downloadLists9,
              initialValue: selected,
              onSelected: (value) => _update(() => _fileCategory = value),
              itemBuilder: (_) => [
                for (final category in ['', ...categories])
                  CheckedPopupMenuItem(
                    value: category,
                    checked: selected == category,
                    child: Text(
                      category.isEmpty
                          ? UiText.downloadLists10
                          : localizeLabel(category),
                    ),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.filter_list, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      selected.isEmpty
                          ? UiText.downloadLists10
                          : localizeLabel(selected),
                    ),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Text(uiMessages.downloadLists11('${visible.length}')),
          ],
        ),
      for (final MapEntry(key: file, value: origin) in visible)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            minVerticalPadding: 12,
            horizontalTitleGap: 4,
            contentPadding: const EdgeInsetsDirectional.only(start: 14, end: 4),
            title: StoryFileTitle(origin),
            trailing: IconButton(
              tooltip: UiText.downloadLists12,
              icon: const Icon(Icons.more_horiz),
              onPressed: () => _showDownloadedFileActions(file),
            ),
            onTap: file.name.toLowerCase().endsWith('.json')
                ? () => _openDownloaded(file)
                : () => _showDownloadedFileActions(file),
          ),
        ),
    ];
  }
}
