import '../l10n/ui_text.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../l10n/app_localizations.dart';
import '../l10n/app_localizations_zh.dart';
import '../features/download/download_page.dart';
import '../features/editor/editor_page.dart';
import '../features/projects/home_page.dart';
import '../features/settings/settings_page.dart';
import '../shared/widgets/workspace_action.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.textScale,
    required this.onTextScaleChanged,
    this.locale = const Locale('zh'),
    this.onLanguageChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final double textScale;
  final ValueChanged<double> onTextScaleChanged;
  final Locale locale;
  final ValueChanged<Locale>? onLanguageChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  var _selectedIndex = 0;
  final _visitedPages = <int>{0};

  void _selectPage(int index) {
    if (index == _selectedIndex) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (_selectedIndex == 2) unawaited(VoicePlaybackService.stop());
    setState(() => _selectedIndex = index);
  }

  ScriptDocument? _script;
  ProjectSnapshot? _project;
  var _homeRevision = 0;
  var _reviewJumpRevision = 0;
  var _translationLoadRevision = 0;
  Timer? _saveTimer;
  bool _openingLocalScript = false;
  bool _checkingProjectSwitch = false;
  bool _writingImportedProject = false;
  final _projectSaveState = ValueNotifier(ProjectSaveState.saved);
  late final ProjectSaveQueue _saveQueue = ProjectSaveQueue(
    ProjectService.save,
  );
  Future<void> _incomingFileQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(MediaStore.maintainCache());
    unawaited(DownloadTaskService.resumePending());
    unawaited(_initializeIncomingFiles());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(MediaStore.maintainCache());
    }
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_flushPendingSave());
      unawaited(VoicePlaybackService.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveTimer?.cancel();
    unawaited(VoicePlaybackService.cancelPrefetch());
    unawaited(_flushPendingSave());
    _projectSaveState.dispose();
    super.dispose();
  }

  Future<void> _setScript(ScriptDocument script) async {
    if (!await _persistCurrentProjectBeforeSwitch()) {
      throw const ProjectSwitchBlocked();
    }
    if (!mounted) return;
    final project = ProjectSnapshot.create(script);
    unawaited(VoicePlaybackService.prefetchScript(script));
    setState(() {
      _script = script;
      _project = project;
      _selectedIndex = 2;
      _homeRevision++;
    });
    _projectSaveState.value = ProjectSaveState.pending;
    unawaited(_saveEditedProject(project));
  }

  Future<bool> _persistCurrentProjectBeforeSwitch() async {
    if (_checkingProjectSwitch || _writingImportedProject) return false;
    _checkingProjectSwitch = true;
    try {
      while (mounted) {
        _saveTimer?.cancel();
        _saveTimer = null;
        final project = _project;
        if (project == null) return true;
        final saved = await _queueProjectSave(project);
        if (!mounted) return false;
        if (saved) {
          if (identical(project, _project)) return true;
          continue;
        }
        final retry = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(UiText.appShell1),
            content: Text(UiText.appShell2),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(UiText.appShell3),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(UiText.appShell4),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(UiText.appShell5),
              ),
            ],
          ),
        );
        if (!mounted) return false;
        if (retry == true) continue;
        _selectPage(2);
        if (retry == false) await _exportProject(_project ?? project);
        return false;
      }
      return false;
    } finally {
      _checkingProjectSwitch = false;
    }
  }

  Future<void> _openLocalScript() async {
    if (_openingLocalScript) return;
    _openingLocalScript = true;
    try {
      final picked = await FileService.pickTextFile();
      if (!mounted || picked == null) return;
      final script = ScriptDocument.fromJsonText(picked.name, picked.content);
      if (script.lines.isEmpty) throw FormatException(UiText.appShell6);
      await _setScript(script);
    } on ProjectSwitchBlocked {
      // The current project's recovery dialog already handled the failure.
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(uiMessages.appShell7('$error'))));
      }
    } finally {
      _openingLocalScript = false;
    }
  }

  Future<void> _initializeIncomingFiles() async {
    await IncomingFileService.initialize((file) {
      _incomingFileQueue = _incomingFileQueue.then(
        (_) => _handleIncomingFile(file),
      );
    });
  }

  Future<void> _handleIncomingFile(PickedTextFile picked) async {
    if (!mounted) return;
    try {
      final decoded = jsonDecode(picked.content);
      if (decoded is Map &&
          ProjectSnapshot.isSnapshotJson(Map<String, dynamic>.from(decoded))) {
        final project = ProjectSnapshot.fromJson(
          Map<String, dynamic>.from(decoded),
        );
        await _openImportedProject(project);
        return;
      }
      if (decoded is Map &&
          (decoded['TalkData'] is List || decoded['Snippets'] is List)) {
        final script = ScriptDocument.fromJsonText(picked.name, picked.content);
        await _setScript(script);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(uiMessages.appShell8('${script.lines.length}')),
            ),
          );
        }
        return;
      }
    } on ProjectSwitchBlocked {
      return;
    } on FormatException {
      // Non-JSON files continue through the translation-file path below.
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(uiMessages.appShell9('$error'))));
      }
      return;
    }

    final script = _script;
    if (script == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(uiMessages.appShell10(picked.name))),
      );
      return;
    }
    final reference = await _chooseIncomingTranslation(picked.name);
    if (reference == null || !mounted || _script != script) return;
    try {
      await _applyTranslationContent(
        script,
        picked.content,
        fileName: picked.name,
        reference: reference,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.appShell11('$error'))),
        );
      }
    }
  }

  Future<bool?> _chooseIncomingTranslation(String fileName) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(uiMessages.appShell12(fileName)),
        content: Text(UiText.appShell13),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(UiText.appShell14),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(UiText.appShell15),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(UiText.appShell16),
          ),
        ],
      ),
    );
  }

  Future<void> _applyDownloadedTranslation(
    DownloadedFile downloaded,
    bool reference,
  ) async {
    final script = _script;
    if (script == null) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(UiText.appShell17)));
      }
      return;
    }
    try {
      final content = await File(downloaded.path).readAsString();
      await _applyTranslationContent(
        script,
        content,
        fileName: downloaded.name,
        reference: reference,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.appShell18('$error'))),
        );
      }
    }
  }

  Future<void> _applyTranslationContent(
    ScriptDocument script,
    String content, {
    required String fileName,
    required bool reference,
  }) async {
    if (!mounted || _script != script) return;
    final hasExisting = reference
        ? script.lines.any(
                (line) =>
                    line.hasReferenceBody || line.referenceSpeaker.isNotEmpty,
              ) ||
              script.referenceExtras.isNotEmpty
        : script.lines.any(
                (line) =>
                    line.translation.isNotEmpty ||
                    line.speakerTranslation.isNotEmpty,
              ) ||
              script.translationExtras.isNotEmpty;
    if (hasExisting) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(reference ? UiText.appShell19 : UiText.appShell20),
          content: Text(
            reference
                ? uiMessages.appShell21(fileName)
                : uiMessages.appShell22(fileName),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(UiText.appShell14),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(UiText.appShell23),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    if (!mounted || _script != script) return;
    final report = TranslationDocument.applyTo(
      script,
      content,
      asReference: reference,
    );
    _onEdited(script);
    if (mounted) {
      setState(() {
        _selectedIndex = 2;
        if (!reference) _translationLoadRevision++;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(report.summary)));
    }
  }

  Future<void> _openProject(
    ProjectSnapshot project, {
    bool jumpToReview = false,
  }) async {
    if (!await _persistCurrentProjectBeforeSwitch() || !mounted) return;
    setState(() {
      _project = _project?.id == project.id ? _project : project;
      _script = _project!.script;
      _selectedIndex = 2;
      _homeRevision++;
      if (jumpToReview) _reviewJumpRevision++;
    });
    _prefetchProjectVoices(_project!);
    _projectSaveState.value = ProjectSaveState.saved;
  }

  void _onEdited(ScriptDocument script) {
    final project = _project;
    if (project == null) return;
    final updated = project.withScript(script);
    _project = updated;
    _script = script;
    _scheduleProjectSave(updated);
  }

  void _onTranslationSyncChanged(TranslationSyncOptions options) {
    final project = _project;
    if (project == null || project.translationSync == options) return;
    _project = project.withScript(project.script, translationSync: options);
    _onEdited(project.script);
  }

  void _onTranslationWorkspaceChanged(TranslationWorkspaceState workspace) {
    final project = _project;
    if (project == null) return;
    _project = project.withScript(
      project.script,
      translationWorkspace: workspace,
    );
    _onEdited(project.script);
  }

  void _onScrollChanged(double offset) {
    final project = _project;
    if (project == null || (project.scrollOffset - offset).abs() < 1) return;
    final updated = project.withScrollOffset(offset);
    _project = updated;
    _scheduleProjectSave(updated);
  }

  void _scheduleProjectSave(ProjectSnapshot project) {
    scheduleMicrotask(() {
      if (mounted && identical(_project, project)) {
        _projectSaveState.value = ProjectSaveState.pending;
      }
    });
    _saveTimer?.cancel();
    _saveTimer = Timer(
      const Duration(milliseconds: 600),
      () => unawaited(_saveEditedProject(project)),
    );
  }

  void _saveCurrentProject() {
    final project = _project;
    if (project == null) return;
    _projectSaveState.value = ProjectSaveState.pending;
    unawaited(_flushPendingSave());
  }

  Future<void> _saveEditedProject(ProjectSnapshot project) async {
    if (_writingImportedProject) return;
    await _queueProjectSave(project);
    if (mounted) setState(() => _homeRevision++);
  }

  Future<void> _flushPendingSave() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final project = _project;
    if (project == null || _writingImportedProject) return;
    await _queueProjectSave(project);
    if (mounted) setState(() => _homeRevision++);
  }

  Future<bool> _queueProjectSave(ProjectSnapshot project) async {
    var saved = false;
    try {
      await _saveQueue.enqueue(project);
      saved = true;
    } catch (error, stackTrace) {
      unawaited(
        ErrorLogService.record(error, stackTrace, operation: 'project.save'),
      );
    }
    if (mounted && identical(_project, project)) {
      _projectSaveState.value = saved
          ? ProjectSaveState.saved
          : ProjectSaveState.failed;
    }
    return saved;
  }

  Future<void> _deleteProject(ProjectSnapshot project) async {
    final active = _project?.id == project.id ? _project : null;
    if (active != null) {
      _saveTimer?.cancel();
      _saveTimer = null;
      setState(() {
        _project = null;
        _script = null;
      });
    }
    try {
      await _saveQueue.delete(project);
    } catch (_) {
      if (mounted && active != null && _project == null) {
        setState(() {
          _project = active;
          _script = active.script;
        });
        _scheduleProjectSave(active);
      }
      rethrow;
    }
    if (active != null && _script == null) {
      unawaited(VoicePlaybackService.cancelPrefetch());
    }
    if (mounted) setState(() => _homeRevision++);
  }

  Future<void> _importProject() async {
    try {
      final picked = await FileService.pickTextFile();
      if (picked == null) return;
      final decoded = jsonDecode(picked.content);
      if (decoded is! Map) throw FormatException(UiText.appShell24);
      final json = Map<String, dynamic>.from(decoded);
      if (!ProjectSnapshot.isSnapshotJson(json)) {
        throw FormatException(UiText.appShell25);
      }
      final project = ProjectSnapshot.fromJson(json);
      await _openImportedProject(project);
    } catch (error, stackTrace) {
      unawaited(
        ErrorLogService.record(error, stackTrace, operation: 'project.import'),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.appShell26('$error'))),
        );
      }
    }
  }

  Future<void> _openImportedProject(ProjectSnapshot project) async {
    final hasExisting =
        _project?.id == project.id || await ProjectService.exists(project);
    if (!mounted) return;
    if (hasExisting) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(UiText.appShell27),
          content: Text(uiMessages.appShell28(project.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(UiText.appShell14),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(UiText.appShell29),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }
    if (!await _persistCurrentProjectBeforeSwitch() || !mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _writingImportedProject = true);
    try {
      if (!await _queueProjectSave(project)) {
        throw FileSystemException(UiText.appShell30);
      }
    } finally {
      if (mounted) setState(() => _writingImportedProject = false);
    }
    if (!mounted) return;
    _projectSaveState.value = ProjectSaveState.saved;
    _prefetchProjectVoices(project);
    setState(() {
      _project = project;
      _script = project.script;
      _selectedIndex = 2;
      _homeRevision++;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(uiMessages.appShell31(project.name))),
    );
  }

  Future<void> _exportProject(ProjectSnapshot project) async {
    try {
      final path = await FileService.saveJsonFile(
        fileName: '${project.name}_sekai_project.json',
        content: jsonEncode(project.toJson()),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(path == null ? UiText.appShell32 : UiText.appShell33),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.appShell34('$error'))),
        );
      }
    }
  }

  void _prefetchProjectVoices(ProjectSnapshot project) {
    final key = project.translationWorkspace?.lineKey;
    final start = project.script.lines.indexWhere(
      (line) => line.editorWorkspaceKey == key,
    );
    unawaited(
      VoicePlaybackService.prefetchScript(project.script, startAt: start),
    );
  }

  Future<void> _shareProject(ProjectSnapshot project) async {
    try {
      await FileService.shareJsonFile(
        fileName: '${project.name}_sekai_project.json',
        content: jsonEncode(project.toJson()),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(UiText.appShell35)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.appShell36('$error'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizationsZh();
    _visitedPages.add(_selectedIndex);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final pages = [
      HomePage(
        script: _script,
        refreshToken: _homeRevision,
        onOpenEditor: () {
          if (_script == null) {
            unawaited(_openLocalScript());
          } else {
            _selectPage(2);
          }
        },
        onOpenDownloads: () => _selectPage(1),
        onOpenProject: _openProject,
        onOpenProjectReview: (project) =>
            _openProject(project, jumpToReview: true),
        onDeleteProject: _deleteProject,
        onImportProject: _importProject,
        onExportProject: _exportProject,
        onShareProject: _shareProject,
      ),
      DownloadPage(
        onScriptDownloaded: _setScript,
        onDownloadedTranslation: _applyDownloadedTranslation,
        keyboardOpen: keyboardOpen,
        active: _selectedIndex == 1,
      ),
      EditorPage(
        reviewJumpRevision: _reviewJumpRevision,
        translationLoadRevision: _translationLoadRevision,
        translationSync: _project?.translationSync ?? defaultTranslationSync,
        onTranslationSyncChanged: _onTranslationSyncChanged,
        translationWorkspace: _project?.translationWorkspace,
        projectSaveState: _projectSaveState,
        onSaveProject: _saveCurrentProject,
        onTranslationWorkspaceChanged: _onTranslationWorkspaceChanged,
        enableFileDrop: _selectedIndex == 2,
        script: _script,
        keyboardOpen: keyboardOpen,
        onScriptChanged: _setScript,
        onEdited: _onEdited,
        initialScrollOffset: _project?.scrollOffset ?? 0,
        onScrollChanged: _onScrollChanged,
      ),
      SettingsPage(
        locale: widget.locale,
        onLanguageChanged: widget.onLanguageChanged,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        textScale: widget.textScale,
        onTextScaleChanged: widget.onTextScaleChanged,
      ),
    ];
    return Scaffold(
      body: AbsorbPointer(
        absorbing: _writingImportedProject,
        child: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              for (var i = 0; i < pages.length; i++)
                if (_visitedPages.contains(i))
                  TickerMode(
                    enabled: i == _selectedIndex,
                    child: ExcludeFocus(
                      excluding: i != _selectedIndex,
                      child: pages[i],
                    ),
                  )
                else
                  const SizedBox.shrink(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: keyboardOpen
          ? null
          : SafeArea(
              top: false,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  border: Border(
                    top: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                ),
                child: Row(
                  children: [
                    for (final (index, item) in [
                      (Icons.folder_outlined, messages.projectsTab),
                      (Icons.explore_outlined, messages.downloadsTab),
                      (Icons.edit_note, messages.editorTab),
                      (Icons.settings_outlined, messages.settingsTab),
                    ].indexed)
                      WorkspaceAction(
                        icon: item.$1,
                        label: item.$2,
                        selected: index == _selectedIndex,
                        onPressed: () => _selectPage(index),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
