import '../../l10n/ui_text.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../models.dart';
import '../../services.dart';
import '../../shared/widgets/workspace_sheet.dart';
import 'editor_history.dart';
import 'widgets/editor_line_card.dart';
import 'widgets/voice_preview.dart';

part 'editor_card_pager.dart';
part 'editor_card_progress.dart';
part 'editor_drop.dart';
part 'editor_files.dart';
part 'editor_navigation.dart';
part 'editor_review.dart';
part 'editor_rules.dart';
part 'editor_tools.dart';

enum _EditorMode {
  translate(SourceText.editorFiles19),
  proofread(SourceText.editorFiles20);

  const _EditorMode(this._label);

  final String _label;
  String get label => localizeLabel(_label);
}

enum ProjectSaveState {
  pending(SourceText.editorPage1),
  saved(SourceText.editorPage2),
  failed(SourceText.editorPage3);

  const ProjectSaveState(this._label);

  final String _label;
  String get label => localizeLabel(_label);
}

class EditorPage extends StatefulWidget {
  const EditorPage({
    required this.script,
    required this.onScriptChanged,
    this.onEdited,
    this.initialScrollOffset = 0,
    this.onScrollChanged,
    this.keyboardOpen = false,
    this.enableFileDrop = false,
    this.translationLoadRevision = 0,
    this.reviewJumpRevision = 0,
    this.translationSync = defaultTranslationSync,
    this.onTranslationSyncChanged,
    this.translationWorkspace,
    this.projectSaveState,
    this.onSaveProject,
    this.onTranslationWorkspaceChanged,
    super.key,
  });

  final ScriptDocument? script;
  final Future<void> Function(ScriptDocument) onScriptChanged;
  final ValueChanged<ScriptDocument>? onEdited;
  final double initialScrollOffset;
  final ValueChanged<double>? onScrollChanged;
  final bool keyboardOpen;
  final bool enableFileDrop;
  final int translationLoadRevision;
  final int reviewJumpRevision;
  final TranslationSyncOptions translationSync;
  final ValueChanged<TranslationSyncOptions>? onTranslationSyncChanged;
  final TranslationWorkspaceState? translationWorkspace;
  final ValueListenable<ProjectSaveState>? projectSaveState;
  final VoidCallback? onSaveProject;
  final ValueChanged<TranslationWorkspaceState>? onTranslationWorkspaceChanged;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _scrollController = ScrollController();
  _EditorMode _editorMode = _EditorMode.translate;
  String _search = '';
  bool _onlyDiff = false;
  bool _onlyProblems = false;
  bool _onlyUntranslated = false;
  bool _sceneOnly = false;
  bool _onlyFlashbacks = false;
  late TranslationSyncOptions _translationSync = widget.translationSync;
  TranslationExportFormat _exportFormat = TranslationExportFormat.v2;
  bool _showReference = true;
  bool _autoNormalize = true;
  TranslationRules _translationRules = const TranslationRules();
  double _editorTextScale = 1;
  EditorNewlineMarker _newlineMarker = EditorNewlineMarker.hidden;
  bool _highlightReference = true;
  bool _showLoadedTranslation = true;
  bool _highlightModified = true;
  final _loadedTranslation = <String, LoadedTranslation>{};
  String? _activeLineKey;
  FlashbackAnalysis? _flashbacks;
  DownloadCancellationToken? _flashbackLookup;
  Map<String, String> _flashbackLabels = const {};
  String? _speakerFilter;
  StoryLine? _editingLine;
  StoryLine? _navigationLine;
  bool _cardLayout = true;
  int _navigationRequest = 0;
  String? _message;
  Locale? _messageLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.maybeLocaleOf(context);
    if (_messageLocale != null && _messageLocale != locale) _message = null;
    _messageLocale = locale;
  }

  bool _busy = false;
  CharacterDirectory? _characterDirectory;
  final _history = EditorHistory();
  _EditorFileHover? _fileHover;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    _loadCharacterDirectory();
    _loadFlashbacks();
    _restoreTranslationWorkspace();
    if (widget.reviewJumpRevision > 0) {
      _scheduleReviewJump();
    } else {
      _scheduleScrollRestore();
    }
    if (widget.enableFileDrop) _setFileDropEnabled(true);
  }

  void _handleScroll() {
    if (_scrollController.hasClients) {
      widget.onScrollChanged?.call(_scrollController.offset);
    }
  }

  void _scheduleScrollRestore() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final target = widget.initialScrollOffset.clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      _scrollController.jumpTo(target);
      final line = _navigationLine;
      final script = widget.script;
      if (target == 0 && line != null && script != null) {
        unawaited(_revealLine(script, line));
      }
    });
  }

  Future<void> _loadCharacterDirectory() async {
    try {
      final directory = await CharacterDirectoryService.load();
      if (mounted) setState(() => _characterDirectory = directory);
    } catch (_) {
      // Character metadata is optional; the editor keeps its initials fallback.
    }
  }

  @override
  void didUpdateWidget(covariant EditorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final jumpToReview =
        oldWidget.reviewJumpRevision != widget.reviewJumpRevision;
    if (oldWidget.enableFileDrop != widget.enableFileDrop) {
      _fileHover = null;
      _setFileDropEnabled(widget.enableFileDrop);
    }
    if (oldWidget.script != widget.script) {
      unawaited(VoicePlaybackService.stop());
      _searchController.clear();
      _search = '';
      _onlyDiff = false;
      _onlyProblems = false;
      _onlyUntranslated = false;
      _sceneOnly = false;
      _onlyFlashbacks = false;
      _loadFlashbacks();
      _speakerFilter = null;
      _editorMode = _EditorMode.translate;
      _history.clear();
      _editingLine = null;
      _navigationLine = null;
      _translationSync = widget.translationSync;
      _navigationRequest++;
      _restoreTranslationWorkspace();
      _message = null;
      if (!jumpToReview) _scheduleScrollRestore();
    }
    if (jumpToReview) _scheduleReviewJump();
    if (oldWidget.translationLoadRevision != widget.translationLoadRevision) {
      _captureLoadedTranslation(imported: true);
      _saveTranslationWorkspace();
    }
  }

  String _loadedKey(StoryLine line) => line.editorWorkspaceKey;

  void _restoreTranslationWorkspace() {
    final workspace = widget.translationWorkspace;
    _activeLineKey = workspace?.lineKey;
    _cardLayout = workspace?.cardLayout ?? true;
    _exportFormat = workspace?.exportFormat ?? TranslationExportFormat.v2;
    _showReference = workspace?.showReference ?? true;
    _autoNormalize = workspace?.autoNormalize ?? true;
    _translationRules = workspace?.rules ?? const TranslationRules();
    _editorTextScale = workspace?.editorTextScale ?? 1;
    _newlineMarker = workspace?.newlineMarker ?? EditorNewlineMarker.hidden;
    _highlightReference = workspace?.highlightReference ?? true;
    _showLoadedTranslation = workspace?.showLoadedTranslation ?? true;
    _highlightModified = workspace?.highlightModified ?? true;
    _loadedTranslation.clear();
    if (workspace == null) {
      _captureLoadedTranslation();
    } else {
      _loadedTranslation.addAll(workspace.loaded);
    }
    final script = widget.script;
    final key = _activeLineKey;
    if (script == null || key == null) return;
    _navigationLine = script.lines
        .where((line) => _loadedKey(line) == key)
        .firstOrNull;
  }

  void _saveTranslationWorkspace() {
    widget.onTranslationWorkspaceChanged?.call(
      TranslationWorkspaceState(
        lineKey: _activeLineKey,
        cardLayout: _cardLayout,
        exportFormat: _exportFormat,
        showReference: _showReference,
        autoNormalize: _autoNormalize,
        rules: _translationRules,
        editorTextScale: _editorTextScale,
        newlineMarker: _newlineMarker,
        highlightReference: _highlightReference,
        showLoadedTranslation: _showLoadedTranslation,
        highlightModified: _highlightModified,
        loaded: _loadedTranslation,
      ),
    );
  }

  void _captureLoadedTranslation({bool imported = false}) {
    _loadedTranslation.clear();
    final script = widget.script;
    if (script == null) return;
    if (!imported &&
        !script.lines.any(
          (line) =>
              !line.isUntranslated ||
              line.speakerTranslation.isNotEmpty ||
              line.explicitEmptySpeaker,
        )) {
      return;
    }
    for (final line in script.lines) {
      _loadedTranslation[_loadedKey(line)] = (
        body: line.translation,
        speaker: line.speakerTranslation,
      );
    }
  }

  void _loadFlashbacks() {
    _flashbackLookup?.cancel();
    _flashbackLookup = null;
    final script = widget.script;
    _flashbackLabels = const {};
    _flashbacks = script == null ? null : FlashbackAnalysis(script.lines);
    if (script != null) {
      final analysis = _flashbacks!;
      final origins = {
        for (final line in script.lines) ...analysis.originsOf(line),
      };
      if (origins.any(
        (source) => FlashbackAnalysis.eventSource(source) != null,
      )) {
        final lookup = DownloadCancellationToken();
        _flashbackLookup = lookup;
        unawaited(_resolveFlashbackLabels(script, origins, lookup));
      }
    }
  }

  Future<void> _resolveFlashbackLabels(
    ScriptDocument script,
    Set<String> origins,
    DownloadCancellationToken lookup,
  ) async {
    try {
      final labels = await CatalogService.resolveFlashbackSources(
        origins,
        cancellationToken: lookup,
      );
      if (mounted &&
          !lookup.isCancelled &&
          identical(widget.script, script) &&
          labels.isNotEmpty) {
        setState(() => _flashbackLabels = labels);
      }
    } catch (_) {
      // The voice-source hint remains available offline.
    }
  }

  void _recordHistory() {
    _saveTranslationWorkspace();
    final script = widget.script;
    if (script != null) _history.capture(script);
  }

  void _undo() {
    final script = widget.script;
    final snapshot = script == null ? null : _history.undo(script);
    if (script == null || snapshot == null) return;
    script.restoreFrom(snapshot);
    widget.onEdited?.call(script);
    setState(() => _message = UiText.editorPage4);
  }

  void _redo() {
    final script = widget.script;
    final snapshot = script == null ? null : _history.redo(script);
    if (script == null || snapshot == null) return;
    script.restoreFrom(snapshot);
    widget.onEdited?.call(script);
    setState(() => _message = UiText.editorPage5);
  }

  @override
  void dispose() {
    _flashbackLookup?.cancel();
    if (widget.enableFileDrop) _setFileDropEnabled(false);
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) => setState(change);

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final editor = _buildEditor(context);
    final hover = _fileHover;
    if (defaultTargetPlatform != TargetPlatform.windows) return editor;
    return Stack(
      fit: StackFit.expand,
      children: [
        editor,
        if (hover != null)
          IgnorePointer(
            child: _EditorDropOverlay(
              hover: hover,
              blockedMessage: _dropBlockedMessage(hover.isScript),
            ),
          ),
      ],
    );
  }

  Widget _buildEditor(BuildContext context) {
    final script = widget.script;
    final visible = script == null
        ? const <StoryLine>[]
        : _visibleLines(script);
    final checks = [
      for (final line in script?.lines ?? const <StoryLine>[])
        validateLine(line, rules: _translationRules).isValid,
    ];
    final translatedCount =
        script?.lines.where((line) => !line.isUntranslated).length ?? 0;
    final issueCount =
        (script?.lines.indexed
                .where((entry) => !checks[entry.$1] || entry.$2.needsReview)
                .length ??
            0) +
        (script?.referenceExtras.length ?? 0) +
        (script?.translationExtras.length ?? 0);
    Widget buildLine(BuildContext context, int index, {bool preview = false}) {
      final line = visible[index];
      final loaded = _loadedTranslation[_loadedKey(line)];
      return EditorLineCard(
        showReference: _showReference,
        autoNormalize: _autoNormalize,
        rules: _translationRules,
        editorTextScale: _editorTextScale,
        newlineMarker: _newlineMarker,
        highlightReference: _highlightReference,
        showLoadedTranslation: _showLoadedTranslation,
        highlightModified: _highlightModified,
        loadedTranslation: loaded?.body,
        loadedSpeaker: loaded?.speaker,
        key: preview ? ObjectKey(line) : _EditorLineKey(line),
        highlighted: !_cardLayout && identical(_editingLine, line),
        fixedFrame: _cardLayout,
        line: line,
        flashbackOrigins: {
          for (final source in _flashbacks?.originsOf(line) ?? const <String>{})
            source:
                _flashbackLabels[source] ?? FlashbackAnalysis.describe(source),
        },
        character:
            _characterDirectory?.findBySpeaker(line.speaker) ??
            _characterDirectory?.findByCharacter2dId(line.character2dId),
        onFocusChanged: (focused) {
          if (!mounted || widget.script != script) return;
          if (focused) {
            setState(() => _editingLine = line);
            final key = _loadedKey(line);
            if (_activeLineKey != key) {
              _activeLineKey = key;
              _saveTranslationWorkspace();
            }
          } else if (identical(_editingLine, line)) {
            setState(() => _editingLine = null);
          }
        },
        onInsertLine: () => _insertLineAfter(line),
        onRemoveLine: () => _removeLine(line),
        onMergeLine: () => _mergeLine(line),
        onShowContext: () => _revealLine(script!, line, showContext: true),
        onMoveUp: () => _moveLine(line, -1),
        onMoveDown: () => _moveLine(line, 1),
        onPlayVoice: (id) => _playVoice(id, line.voiceVolume),
        scenarioId: script?.scenarioId ?? '',
        onEditStart: _recordHistory,
        onSpeakerChanged: (value) {
          final current = widget.script;
          if (current == null) return;
          if (!_translationSync.speakers || line.speaker.trim().isEmpty) {
            line.speakerTranslation = value.trim();
          } else {
            current.replaceSpeakerTranslations(line.speaker, value);
          }
          setState(() {});
          widget.onEdited?.call(current);
        },
        onChanged: () {
          final current = widget.script;
          if (current == null || !current.lines.contains(line)) return;
          if (_translationSync.scenes) current.syncSceneTranslation(line);
          setState(() {});
          widget.onEdited?.call(current);
        },
      );
    }

    if (script == null) {
      return Column(
        children: [
          ListTile(title: Text(UiText.editorPage6)),
          if (_message != null) ListTile(title: Text(_message!)),
          Expanded(
            child: _EmptyEditor(
              onOpen: _busy ? null : _pickScript,
              showDropHint: defaultTargetPlatform == TargetPlatform.windows,
            ),
          ),
        ],
      );
    }

    final keyboardOpen = widget.keyboardOpen;
    final cardIndex = _cardLayout
        ? visible.indexWhere((line) => _loadedKey(line) == _activeLineKey)
        : -1;
    final visibleSet = _cardLayout ? visible.toSet() : const <StoryLine>{};
    final saveState = widget.projectSaveState;
    final filterCount = [
      _onlyDiff,
      _onlyProblems,
      _onlyUntranslated,
      _sceneOnly,
      _onlyFlashbacks,
      _speakerFilter != null,
    ].where((enabled) => enabled).length;
    final filtersActive =
        filterCount > 0 || _editorMode != _EditorMode.translate;
    final textScaler = MediaQuery.textScalerOf(context);
    final compactToolbar =
        MediaQuery.sizeOf(context).width < 32 + 320 * textScaler.scale(14) / 14;
    final progressLabel = Text(
      uiMessages.editorPage7(
        '$translatedCount',
        '${script.lines.length}',
        '$issueCount',
      ),
      style: Theme.of(context).textTheme.bodySmall,
    );
    final historyActions = [
      IconButton(
        onPressed: _busy || !_history.canUndo ? null : _undo,
        tooltip: UiText.editorPage8,
        icon: const Icon(Icons.undo),
      ),
      IconButton(
        onPressed: _busy || !_history.canRedo ? null : _redo,
        tooltip: UiText.editorPage9,
        icon: const Icon(Icons.redo),
      ),
    ];
    final layoutKey = const ValueKey('editor-card-layout-toggle');
    return Column(
      children: [
        if (!keyboardOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Tooltip(
                        message: script.name,
                        excludeFromSemantics: true,
                        child: Text(
                          script.name,
                          maxLines: compactToolbar ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (saveState != null)
                        ValueListenableBuilder<ProjectSaveState>(
                          valueListenable: saveState,
                          builder: (context, state, _) {
                            final label = Text(
                              state.label,
                              style: Theme.of(context).textTheme.bodySmall,
                            );
                            return Semantics(
                              liveRegion: true,
                              child: state == ProjectSaveState.failed
                                  ? InkWell(
                                      onTap: widget.onSaveProject,
                                      child: label,
                                    )
                                  : label,
                            );
                          },
                        ),
                      if (compactToolbar) progressLabel,
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: _busy ? null : _showSaveActions,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(UiText.editorPage10),
                ),
                if (!compactToolbar) ...historyActions,
                IconButton(
                  onPressed: _busy ? null : () => _showEditorTools(script),
                  tooltip: UiText.editorPage11,
                  icon: const Icon(Icons.more_horiz),
                ),
              ],
            ),
          ),
        if (!keyboardOpen)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (!compactToolbar) Expanded(child: progressLabel),
                OutlinedButton(
                  onPressed: _busy ? null : _showImportActions,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: Text(UiText.editorPage12),
                ),
                if (compactToolbar) ...[
                  const Spacer(),
                  ...historyActions,
                  PopupMenuButton<bool>(
                    tooltip: UiText.editorPage13,
                    icon: const Icon(Icons.skip_next),
                    onSelected: (warning) =>
                        _jumpNext(script, warning: warning),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: false,
                        child: Text(UiText.editorPage14),
                      ),
                      PopupMenuItem(
                        value: true,
                        child: Text(UiText.editorPage15),
                      ),
                    ],
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => _jumpNext(script, warning: false),
                    child: Text(UiText.editorPage14),
                  ),
                  TextButton(
                    onPressed: () => _jumpNext(script, warning: true),
                    child: Text(UiText.editorPage15),
                  ),
                ],
              ],
            ),
          ),
        if (!keyboardOpen || _searchFocus.hasFocus)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _searchFocus.unfocus(),
                    onChanged: (value) => setState(() => _search = value),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: compactToolbar
                          ? UiText.editorPage16
                          : UiText.editorPage17,
                      hintText: UiText.editorPage18,
                      suffixIcon: _search.isEmpty
                          ? null
                          : IconButton(
                              tooltip: UiText.editorPage19,
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _search = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                if (!keyboardOpen) ...[
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: UiText.editorPage20,
                    isSelected: filtersActive,
                    icon: const Icon(Icons.tune),
                    selectedIcon: Badge(
                      label: filterCount == 0 ? null : Text('$filterCount'),
                      child: const Icon(Icons.tune),
                    ),
                    onPressed: () => _showEditorFilters(script),
                  ),
                  const SizedBox(width: 4),
                  if (compactToolbar)
                    IconButton.outlined(
                      key: layoutKey,
                      tooltip: _cardLayout
                          ? UiText.editorPage21
                          : UiText.editorPage22,
                      isSelected: _cardLayout,
                      icon: const Icon(Icons.view_agenda_outlined),
                      selectedIcon: const Icon(Icons.view_carousel_outlined),
                      onPressed: () => _setCardLayout(script, !_cardLayout),
                    )
                  else
                    OutlinedButton(
                      key: layoutKey,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        backgroundColor: _cardLayout
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                      ),
                      onPressed: () => _setCardLayout(script, !_cardLayout),
                      child: Text(
                        _cardLayout ? UiText.editorPage23 : UiText.editorPage24,
                      ),
                    ),
                ],
              ],
            ),
          ),
        if (!keyboardOpen)
          VoiceCacheControl(
            script: script,
            startAt: () => script.lines.indexWhere(
              (line) => _loadedKey(line) == _activeLineKey,
            ),
          ),
        if (!keyboardOpen && _message != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _message!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        Expanded(
          key: const ValueKey('editor-lines'),
          child: _cardLayout && visible.isNotEmpty
              ? _EditorCardPager(
                  key: ObjectKey(script),
                  lines: visible,
                  progress: [
                    for (final (index, line) in script.lines.indexed)
                      line.isUntranslated
                          ? _CardStatus.untranslated
                          : checks[index]
                          ? _CardStatus.translated
                          : _CardStatus.warning,
                  ],
                  visiblePositions: [
                    for (final (index, line) in script.lines.indexed)
                      if (visibleSet.contains(line)) index,
                  ],
                  selectedIndex: cardIndex < 0 ? 0 : cardIndex,
                  keyboardOpen: keyboardOpen,
                  itemBuilder: buildLine,
                  previewBuilder: (context, index) =>
                      buildLine(context, index, preview: true),
                  onSelected: (index) {
                    final line = visible[index];
                    final key = _loadedKey(line);
                    if (_activeLineKey == key) return;
                    FocusManager.instance.primaryFocus?.unfocus();
                    _update(() {
                      _activeLineKey = key;
                      _navigationLine = line;
                      _message = null;
                    });
                    _saveTranslationWorkspace();
                  },
                )
              : ListView.builder(
                  controller: _scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  itemCount: visible.isEmpty ? 1 : visible.length,
                  findChildIndexCallback: (key) {
                    final index = visible.indexOf(
                      (key as _EditorLineKey).value as StoryLine,
                    );
                    return index < 0 ? null : index;
                  },
                  itemBuilder: (context, index) => visible.isEmpty
                      ? Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text(UiText.editorPage25)),
                        )
                      : buildLine(context, index),
                ),
        ),
        if (!keyboardOpen) const VoiceStrip(),
      ],
    );
  }
}

class _EmptyEditor extends StatelessWidget {
  const _EmptyEditor({required this.onOpen, required this.showDropHint});

  final VoidCallback? onOpen;
  final bool showDropHint;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.edit_document,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              showDropHint ? UiText.editorPage26 : UiText.editorPage27,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.folder_open),
              label: Text(UiText.editorPage28),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeakerStat {
  int lines = 0;
  int translated = 0;
  int characters = 0;
}
