import '../../l10n/ui_text.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services.dart';
import '../../shared/widgets/cached_artwork.dart';
import '../../shared/widgets/workspace_sheet.dart';
import 'widgets/activity_picker_row.dart';
import 'widgets/card_artwork_preview.dart';
import 'widgets/download_header_title.dart';
import 'widgets/catalog_tabs.dart';
import 'widgets/area_dialogue_filters.dart';
import 'widgets/chapter_checklist.dart';
import '../../shared/widgets/story_file_title.dart';
import 'widgets/character_story_filters.dart';
import 'widgets/character_story_picker_row.dart';
import 'widgets/special_story_picker_row.dart';
import 'widgets/story_card_title.dart';

part 'catalog_filters.dart';
part 'catalog_previews.dart';
part 'catalog_selection.dart';
part 'catalog_view.dart';
part 'download_execution.dart';
part 'download_file_actions.dart';
part 'download_lists.dart';
part 'download_refresh.dart';

enum _DownloadPanel {
  catalog(SourceText.downloadPage1, SourceText.downloadPage2),
  tasks(SourceText.downloadPage3, SourceText.downloadLists3),
  files(SourceText.downloadPage4, SourceText.downloadPage5);

  const _DownloadPanel(this._label, this._description);
  final String _label;
  String get label => localizeLabel(_label);
  final String _description;
  String get description => localizeLabel(_description);
}

class DownloadPage extends StatefulWidget {
  const DownloadPage({
    required this.onScriptDownloaded,
    required this.onDownloadedTranslation,
    this.keyboardOpen = false,
    this.active = true,
    super.key,
  });

  final Future<void> Function(ScriptDocument) onScriptDownloaded;
  final Future<void> Function(DownloadedFile file, bool reference)
  onDownloadedTranslation;
  final bool keyboardOpen;
  final bool active;

  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  _DownloadPanel _panel = _DownloadPanel.catalog;
  bool _filtersExpanded = false;
  DownloadConflictPolicy _conflictPolicy = DownloadConflictPolicy.skip;
  var _conflictPolicyChanged = false;
  final _catalogSearchController = TextEditingController();
  List<DownloadedFile> _files = const [];
  String _fileCategory = '';
  Map<String, String> _legacyLabels = const {};
  Map<String, String> _eventTitles = const {};
  List<DownloadTaskRecord> _tasks = const [];
  String? _message;
  Locale? _messageLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.maybeLocaleOf(context);
    if (_messageLocale != null && _messageLocale != locale) _message = null;
    _messageLocale = locale;
  }

  bool _downloading = false;
  bool _batchSubmitting = false;
  bool _catalogLoading = false;
  Object? _catalogError;
  StoryCatalog? _catalog;
  StoryCategory _category = StoryCategory.main;
  int _catalogCharacterFilter = 0;
  String _catalogEventTypeFilter = '';
  int _catalogAreaFilter = 0;
  String _catalogRarityFilter = '';
  bool _areaDescending = false;
  AreaDialogueFilter _catalogActionMode = AreaDialogueFilter.type;
  String _catalogActionFilter = '';
  AreaDialogueRange _areaRange = const AreaDialogueRange();
  bool _catalogGreetByTime = false;
  String _catalogSearch = '';
  String? _collectionId;
  final _checkedChapterIds = <String>{};
  DownloadCancellationToken? _downloadToken;
  DownloadTaskRecord? _activeTask;
  double? _downloadProgress;
  Timer? _taskPollTimer;
  int _catalogRevision = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadConflictPolicy());
    _refreshFiles();
    _refreshTasks();
    DownloadSourceService.setting.addListener(_sourceChanged);
    unawaited(_loadCatalog());
  }

  Future<void> _loadConflictPolicy() async {
    final policy = await SettingsService.loadDownloadConflictPolicy();
    if (mounted && !_conflictPolicyChanged) {
      setState(() => _conflictPolicy = policy);
    }
  }

  Future<void> _setConflictPolicy(DownloadConflictPolicy policy) async {
    setState(() {
      _conflictPolicyChanged = true;
      _conflictPolicy = policy;
    });
    try {
      await SettingsService.saveDownloadConflictPolicy(policy);
    } catch (_) {
      if (mounted) setState(() => _message = UiText.downloadPage6);
    }
  }

  @override
  void didUpdateWidget(covariant DownloadPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      unawaited(_refreshFiles());
      unawaited(_refreshTasks());
    }
  }

  @override
  void dispose() {
    DownloadSourceService.setting.removeListener(_sourceChanged);
    _catalogSearchController.dispose();
    _taskPollTimer?.cancel();
    super.dispose();
  }

  void _update(VoidCallback change) => setState(change);

  Widget _buildDownloadHeader(BuildContext context, int activeCount) {
    final theme = Theme.of(context);
    const header = Color(0xff25213b);
    const headerText = Color(0xfff9f5ff);
    const secondaryText = Color(0xffd1c9e6);
    const indicator = Color(0xffd9c2ff);
    return Material(
      color: header,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: DownloadHeaderTitle(
                    source: _panel == _DownloadPanel.catalog
                        ? _catalog?.source.name
                        : null,
                    titleColor: headerText,
                    sourceColor: secondaryText,
                  ),
                ),
                PopupMenuButton<DownloadConflictPolicy>(
                  tooltip: uiMessages.downloadPage7(
                    _conflictPolicy == DownloadConflictPolicy.skip
                        ? UiText.downloadPage8
                        : UiText.downloadPage9,
                  ),
                  iconColor: headerText,
                  icon: const Icon(Icons.more_vert),
                  initialValue: _conflictPolicy,
                  enabled: !_downloading && !_batchSubmitting,
                  onSelected: _setConflictPolicy,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: DownloadConflictPolicy.skip,
                      child: Text(UiText.downloadPage10),
                    ),
                    PopupMenuItem(
                      value: DownloadConflictPolicy.replace,
                      child: Text(UiText.downloadPage11),
                    ),
                  ],
                ),
                if (_panel == _DownloadPanel.catalog)
                  IconButton(
                    tooltip: UiText.downloadPage12,
                    onPressed: _catalogLoading
                        ? null
                        : () => _loadCatalog(refresh: true),
                    color: headerText,
                    disabledColor: secondaryText,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              for (final panel in _DownloadPanel.values)
                Expanded(
                  child: Semantics(
                    selected: _panel == panel,
                    child: InkWell(
                      onTap: () => setState(() => _panel = panel),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: _panel == panel
                                  ? indicator
                                  : Colors.transparent,
                              width: _panel == panel ? 2 : 1,
                            ),
                          ),
                        ),
                        child: Tooltip(
                          message: panel.description,
                          child: Text(
                            panel == _DownloadPanel.tasks && activeCount > 0
                                ? '${panel.label} ($activeCount)'
                                : panel.label,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: _panel == panel
                                  ? headerText
                                  : secondaryText,
                              fontWeight: _panel == panel
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final keyboardOpen = widget.keyboardOpen;
    final chapterCount = _panel == _DownloadPanel.catalog
        ? _selectedChapters.length
        : 0;
    final activeCount = _tasks
        .where(
          (task) =>
              task.status == DownloadTaskStatus.pending ||
              task.status == DownloadTaskStatus.queued ||
              task.status == DownloadTaskStatus.downloading,
        )
        .length;
    return Column(
      children: [
        if (!keyboardOpen) _buildDownloadHeader(context, activeCount),
        if (_downloading ||
            (_panel == _DownloadPanel.catalog && _catalogLoading))
          LinearProgressIndicator(
            value: _downloading ? _downloadProgress : null,
          ),
        if (_message != null && !keyboardOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _message!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final expandedEventFilters =
                  _category == StoryCategory.event && _filtersExpanded;
              if (_panel == _DownloadPanel.catalog &&
                  (_category == StoryCategory.area ||
                      _category == StoryCategory.main ||
                      _category == StoryCategory.event) &&
                  _catalog != null &&
                  _catalogError == null &&
                  constraints.maxHeight >=
                      (_category == StoryCategory.area
                          ? 540
                          : expandedEventFilters
                          ? 440
                          : 300)) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: _buildCatalogCard(context, fillChecklist: true),
                );
              }
              return ListView(
                key: PageStorageKey(_panel),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                children: switch (_panel) {
                  _DownloadPanel.catalog => [_buildCatalogCard(context)],
                  _DownloadPanel.tasks => _buildDownloadTasks(),
                  _DownloadPanel.files => _buildDownloadedFiles(),
                },
              );
            },
          ),
        ),
        if (!keyboardOpen &&
            (_downloading ||
                (_panel == _DownloadPanel.catalog &&
                    _selectedCollection != null)))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _downloading
                    ? (_downloadToken == null ? null : _cancelDownload)
                    : _batchSubmitting || chapterCount == 0
                    ? null
                    : _downloadSelectedChapters,
                icon: Icon(
                  _downloading ? Icons.pause : Icons.download_outlined,
                ),
                label: Text(
                  _downloading
                      ? UiText.downloadPage13
                      : _batchSubmitting
                      ? UiText.downloadPage14
                      : switch (chapterCount) {
                          0 => UiText.downloadPage15,
                          1 => UiText.downloadPage16,
                          _ => uiMessages.downloadPage17('$chapterCount'),
                        },
                ),
              ),
            ),
          ),
      ],
    );
  }
}
