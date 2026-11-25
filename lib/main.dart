import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show listEquals;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter;

import 'models.dart';
import 'services.dart';
import 'workbench_theme.dart';

void main() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(
      ErrorLogService.record(
        details.exception,
        details.stack ?? StackTrace.current,
      ),
    );
  };
  runZonedGuarded(
    () => runApp(const SekaiTextApp()),
    (error, stackTrace) => unawaited(ErrorLogService.record(error, stackTrace)),
  );
}

class SekaiTextApp extends StatefulWidget {
  const SekaiTextApp({super.key});

  @override
  State<SekaiTextApp> createState() => _SekaiTextAppState();
}

class _SekaiTextAppState extends State<SekaiTextApp> {
  ThemeMode _themeMode = ThemeMode.system;
  double _textScale = 1.0;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreThemeMode());
    unawaited(_restoreTextScale());
  }

  Future<void> _restoreThemeMode() async {
    final saved = await SettingsService.loadThemeMode();
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (mounted && mode != _themeMode) setState(() => _themeMode = mode);
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    unawaited(SettingsService.saveThemeMode(mode.name));
  }

  Future<void> _restoreTextScale() async {
    final saved = await SettingsService.loadTextScale();
    if (mounted && saved != null && saved != _textScale) {
      setState(() => _textScale = saved);
    }
  }

  void _setTextScale(double scale) {
    setState(() => _textScale = scale);
    unawaited(SettingsService.saveTextScale(scale));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sekai Text',
      debugShowCheckedModeBanner: false,
      theme: workbenchTheme(Brightness.light),
      darkTheme: workbenchTheme(Brightness.dark),
      themeMode: _themeMode,
      builder: (context, child) {
        final media = MediaQuery.maybeOf(context);
        if (media == null) return child ?? const SizedBox.shrink();
        final systemScale = media.textScaler.scale(1.0);
        final effectiveScale = (systemScale * _textScale)
            .clamp(0.8, 3.0)
            .toDouble();
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(effectiveScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AppShell(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
        textScale: _textScale,
        onTextScaleChanged: _setTextScale,
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.textScale,
    required this.onTextScaleChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final double textScale;
  final ValueChanged<double> onTextScaleChanged;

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
  Timer? _saveTimer;
  late final ProjectSaveQueue _saveQueue = ProjectSaveQueue(_saveProject);
  Future<void> _incomingFileQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(DownloadTaskService.resumePending());
    unawaited(_initializeIncomingFiles());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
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
    unawaited(_flushPendingSave());
    super.dispose();
  }

  Future<void> _setScript(ScriptDocument script) async {
    await _persistCurrentProjectBeforeSwitch();
    if (!mounted) return;
    final project = ProjectSnapshot.create(script);
    setState(() {
      _script = script;
      _project = project;
      _selectedIndex = 2;
      _homeRevision++;
    });
    unawaited(_queueProjectSave(project));
  }

  Future<void> _persistCurrentProjectBeforeSwitch() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final project = _project;
    if (project != null) await _queueProjectSave(project);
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
            SnackBar(content: Text('已从系统文件打开 ${script.lines.length} 个剧本事件')),
          );
        }
        return;
      }
    } on FormatException {
      // Non-JSON files continue through the translation-file path below.
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('打开系统文件失败：$error')));
      }
      return;
    }

    final script = _script;
    if (script == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已收到 ${picked.name}，请先打开剧本再加载翻译文件')),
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('加载系统翻译文件失败：$error')));
      }
    }
  }

  Future<bool?> _chooseIncomingTranslation(String fileName) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('打开翻译文件：$fileName'),
        content: const Text('请选择这个系统文件在当前剧本中的用途。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('加载为译文'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('加载为校对文件'),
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
            .showSnackBar(const SnackBar(content: Text('请先打开剧本，再加载译文或校对文件')));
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('加载下载翻译文件失败：$error')));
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
                    line.reference.isNotEmpty ||
                    line.referenceSpeaker.isNotEmpty,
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
          title: Text(reference ? '替换校对参考？' : '替换当前译文？'),
          content: Text(
            reference ? '当前校对参考将被“$fileName”替换。' : '当前译文将被“$fileName”替换。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('继续'),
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
      setState(() => _selectedIndex = 2);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(report.summary)));
    }
  }

  Future<void> _openProject(ProjectSnapshot project) async {
    await _persistCurrentProjectBeforeSwitch();
    if (!mounted) return;
    setState(() {
      _project = project;
      _script = project.script;
      _selectedIndex = 2;
    });
  }

  void _onEdited(ScriptDocument script) {
    final project = _project;
    if (project == null) return;
    final updated = project.withScript(script);
    _project = updated;
    _script = script;
    _saveTimer?.cancel();
    _saveTimer = Timer(
      const Duration(milliseconds: 600),
      () => unawaited(_saveEditedProject(updated)),
    );
  }

  void _onScrollChanged(double offset) {
    final project = _project;
    if (project == null || (project.scrollOffset - offset).abs() < 1) return;
    final updated = project.withScrollOffset(offset);
    _project = updated;
    _saveTimer?.cancel();
    _saveTimer = Timer(
      const Duration(milliseconds: 600),
      () => unawaited(_saveEditedProject(updated)),
    );
  }

  Future<void> _saveEditedProject(ProjectSnapshot project) async {
    await _queueProjectSave(project);
    if (mounted) setState(() => _homeRevision++);
  }

  Future<void> _flushPendingSave() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final project = _project;
    if (project == null) return;
    await _queueProjectSave(project);
    if (mounted) setState(() => _homeRevision++);
  }

  Future<void> _queueProjectSave(ProjectSnapshot project) {
    return _saveQueue.enqueue(project);
  }

  Future<void> _saveProject(ProjectSnapshot project) async {
    try {
      await ProjectService.save(project);
    } catch (_) {
      // The editor remains usable if storage is temporarily unavailable.
    }
  }

  Future<void> _deleteProject(ProjectSnapshot project) async {
    await ProjectService.delete(project);
    if (!mounted) return;
    setState(() => _homeRevision++);
  }

  Future<void> _importProject() async {
    try {
      final picked = await FileService.pickTextFile();
      if (picked == null) return;
      final decoded = jsonDecode(picked.content);
      if (decoded is! Map) throw const FormatException('项目文件顶层必须是对象');
      final json = Map<String, dynamic>.from(decoded);
      if (!ProjectSnapshot.isSnapshotJson(json)) {
        throw const FormatException('项目文件不是 Sekai Text 项目快照');
      }
      final project = ProjectSnapshot.fromJson(json);
      await _openImportedProject(project);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('项目导入失败：$error')));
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
          title: const Text('覆盖本地项目？'),
          content: Text('本地已有“${project.name}”的项目快照。继续导入会覆盖本地译文、校对状态和滚动位置。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('覆盖'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }
    await _persistCurrentProjectBeforeSwitch();
    await _queueProjectSave(project);
    if (!mounted) return;
    setState(() {
      _project = project;
      _script = project.script;
      _selectedIndex = 2;
      _homeRevision++;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('已导入项目：${project.name}')));
  }

  Future<void> _exportProject(ProjectSnapshot project) async {
    try {
      final path = await FileService.saveJsonFile(
        fileName: '${project.name}_sekai_project.json',
        content: jsonEncode(project.toJson()),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(path == null ? '已取消导出' : '项目已导出')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('项目导出失败：$error')));
      }
    }
  }

  Future<void> _shareProject(ProjectSnapshot project) async {
    try {
      await FileService.shareJsonFile(
        fileName: '${project.name}_sekai_project.json',
        content: jsonEncode(project.toJson()),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('已打开项目快照分享面板')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('项目分享失败：$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _visitedPages.add(_selectedIndex);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final pages = [
      HomePage(
        key: ValueKey(_homeRevision),
        script: _script,
        refreshToken: _homeRevision,
        onOpenEditor: () => _selectPage(2),
        onOpenDownloads: () => _selectPage(1),
        onOpenProject: _openProject,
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
        script: _script,
        keyboardOpen: keyboardOpen,
        onScriptChanged: _setScript,
        onEdited: _onEdited,
        initialScrollOffset: _project?.scrollOffset ?? 0,
        onScrollChanged: _onScrollChanged,
      ),
      SettingsPage(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        textScale: widget.textScale,
        onTextScaleChanged: widget.onTextScaleChanged,
      ),
    ];
    return Scaffold(
      body: SafeArea(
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
                    for (final (index, item) in const [
                      (Icons.folder_outlined, '项目'),
                      (Icons.explore_outlined, '下载'),
                      (Icons.edit_note, '编辑'),
                      (Icons.settings_outlined, '设置'),
                    ].indexed)
                      _WorkspaceAction(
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

class HomePage extends StatelessWidget {
  const HomePage({
    required this.script,
    required this.refreshToken,
    required this.onOpenEditor,
    required this.onOpenDownloads,
    required this.onOpenProject,
    required this.onDeleteProject,
    required this.onImportProject,
    required this.onExportProject,
    required this.onShareProject,
    super.key,
  });

  final ScriptDocument? script;
  final int refreshToken;
  final VoidCallback onOpenEditor;
  final VoidCallback onOpenDownloads;
  final Future<void> Function(ProjectSnapshot) onOpenProject;
  final Future<void> Function(ProjectSnapshot) onDeleteProject;
  final Future<void> Function() onImportProject;
  final Future<void> Function(ProjectSnapshot) onExportProject;
  final Future<void> Function(ProjectSnapshot) onShareProject;

  Future<void> _confirmDelete(
    BuildContext context,
    ProjectSnapshot project,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除项目？'),
        content: Text('将删除“${project.name}”的本地翻译进度。下载缓存不会删除。'),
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
    if (confirmed == true) await onDeleteProject(project);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Text(
          'Sekai Text',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        _ProjectSpotlight(
          script: script,
          onOpenEditor: onOpenEditor,
          onOpenDownloads: onOpenDownloads,
        ),
        const SizedBox(height: 16),
        Text('最近项目', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        FutureBuilder<List<ProjectSnapshot>>(
          key: ValueKey('projects-$refreshToken'),
          future: ProjectService.listProjects(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LinearProgressIndicator();
            }
            final projects = snapshot.data ?? const <ProjectSnapshot>[];
            if (projects.isEmpty) return const Text('暂无已保存项目');
            return Column(
              children: projects
                  .map(
                    (project) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.book_outlined),
                        title: Text(project.name),
                        subtitle: Text(
                          '${project.script.lines.length} 个事件 · ${_formatProjectDate(project.updatedAt)}',
                        ),
                        onTap: () => unawaited(onOpenProject(project)),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'delete') {
                              _confirmDelete(context, project);
                            }
                            if (value == 'export') onExportProject(project);
                            if (value == 'share') onShareProject(project);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'export',
                              child: Text('导出项目快照'),
                            ),
                            PopupMenuItem(
                              value: 'share',
                              child: Text('分享项目快照'),
                            ),
                            PopupMenuItem(value: 'delete', child: Text('删除项目')),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onImportProject,
            icon: const Icon(Icons.file_upload_outlined),
            label: const Text('导入项目快照'),
          ),
        ),
      ],
    );
  }

  String _formatProjectDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year}/${local.month.toString().padLeft(2, '0')}/${local.day.toString().padLeft(2, '0')}';
  }
}

class _ProjectSpotlight extends StatelessWidget {
  const _ProjectSpotlight({
    required this.script,
    required this.onOpenEditor,
    required this.onOpenDownloads,
  });

  final ScriptDocument? script;
  final VoidCallback onOpenEditor;
  final VoidCallback onOpenDownloads;

  @override
  Widget build(BuildContext context) {
    final script = this.script;
    final translated =
        script?.lines.where((line) => !line.isUntranslated).length ?? 0;
    final count = script?.lines.length ?? 0;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xff142f46),
        borderRadius: BorderRadius.all(Radius.circular(15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.auto_stories_outlined,
              color: Color(0xff8eeadd),
              size: 30,
            ),
            const SizedBox(height: 14),
            Text(
              script?.name ?? '翻译编辑',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            if (script == null)
              const Text(
                '打开本地剧本，或从故事目录下载章节。',
                style: TextStyle(color: Color(0xffd9e7f5)),
              )
            else ...[
              Text(
                '已翻译 $translated / $count',
                style: const TextStyle(color: Color(0xffd9e7f5)),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: count == 0 ? 0 : translated / count,
                backgroundColor: const Color(0xff355067),
                color: const Color(0xff8eeadd),
                borderRadius: BorderRadius.circular(5),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xff8eeadd),
                    foregroundColor: const Color(0xff092e31),
                  ),
                  onPressed: onOpenEditor,
                  child: Text(script == null ? '打开剧本' : '继续编辑'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: onOpenDownloads,
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('下载剧本'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorHistory {
  static const _maxEntries = 60;
  final _undo = <ScriptDocument>[];
  final _redo = <ScriptDocument>[];

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void capture(ScriptDocument script) {
    _undo.add(script.copy());
    if (_undo.length > _maxEntries) _undo.removeAt(0);
    _redo.clear();
  }

  ScriptDocument? undo(ScriptDocument current) {
    if (_undo.isEmpty) return null;
    _redo.add(current.copy());
    return _undo.removeLast();
  }

  ScriptDocument? redo(ScriptDocument current) {
    if (_redo.isEmpty) return null;
    _undo.add(current.copy());
    return _redo.removeLast();
  }

  void clear() {
    _undo.clear();
    _redo.clear();
  }
}

enum _EditorMode {
  translate('翻译'),
  proofread('校对'),
  agreement('待确认');

  const _EditorMode(this.label);

  final String label;
}

enum _TranslationExportFormat { v2, legacy, legacyWithoutMarkers }

class EditorPage extends StatefulWidget {
  const EditorPage({
    required this.script,
    required this.onScriptChanged,
    this.onEdited,
    this.initialScrollOffset = 0,
    this.onScrollChanged,
    this.keyboardOpen = false,
    super.key,
  });

  final ScriptDocument? script;
  final Future<void> Function(ScriptDocument) onScriptChanged;
  final ValueChanged<ScriptDocument>? onEdited;
  final double initialScrollOffset;
  final ValueChanged<double>? onScrollChanged;
  final bool keyboardOpen;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _searchOpen = false;
  final _scrollController = ScrollController();
  _EditorMode _editorMode = _EditorMode.translate;
  String _search = '';
  bool _onlyDiff = false;
  bool _onlyProblems = false;
  bool _onlyUntranslated = false;
  bool _sceneOnly = false;
  String? _speakerFilter;
  StoryLine? _editingLine;
  String? _message;
  bool _busy = false;
  CharacterDirectory? _characterDirectory;
  final _history = _EditorHistory();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    _loadCharacterDirectory();
    _scheduleScrollRestore();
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
    if (oldWidget.script != widget.script) {
      unawaited(VoicePlaybackService.stop());
      _searchController.clear();
      _search = '';
      _searchOpen = false;
      _onlyDiff = false;
      _onlyProblems = false;
      _onlyUntranslated = false;
      _sceneOnly = false;
      _speakerFilter = null;
      _editorMode = _EditorMode.translate;
      _history.clear();
      _editingLine = null;
      _message = null;
      _scheduleScrollRestore();
    }
  }

  void _recordHistory() {
    final script = widget.script;
    if (script != null) _history.capture(script);
  }

  void _undo() {
    final script = widget.script;
    final snapshot = script == null ? null : _history.undo(script);
    if (script == null || snapshot == null) return;
    script.restoreFrom(snapshot);
    widget.onEdited?.call(script);
    setState(() => _message = '已撤销上一步编辑');
  }

  void _redo() {
    final script = widget.script;
    final snapshot = script == null ? null : _history.redo(script);
    if (script == null || snapshot == null) return;
    script.restoreFrom(snapshot);
    widget.onEdited?.call(script);
    setState(() => _message = '已重做上一步编辑');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickScript() async {
    setState(() => _busy = true);
    try {
      final picked = await FileService.pickTextFile();
      if (!mounted || picked == null) return;
      final script = ScriptDocument.fromJsonText(picked.name, picked.content);
      if (!mounted) return;
      await widget.onScriptChanged(script);
      setState(() => _message = '已加载 ${script.lines.length} 个剧本事件');
    } catch (error) {
      if (mounted) setState(() => _message = '读取剧本失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickTranslation({required bool reference}) async {
    final script = widget.script;
    if (script == null) {
      setState(() => _message = '请先加载剧本 JSON');
      return;
    }
    final picked = await FileService.pickTextFile();
    if (!mounted || picked == null || widget.script != script) return;
    try {
      final hasExisting = reference
          ? script.lines.any(
                  (line) =>
                      line.reference.isNotEmpty ||
                      line.referenceSpeaker.isNotEmpty,
                ) ||
                script.referenceExtras.isNotEmpty
          : script.lines.any(
                  (line) =>
                      line.translation.isNotEmpty ||
                      line.speakerTranslation.isNotEmpty,
                ) ||
                script.translationExtras.isNotEmpty;
      if (hasExisting && !await _confirmReplaceTranslation(reference)) return;
      if (!mounted || widget.script != script) return;
      final report = TranslationDocument.applyTo(
        script,
        picked.content,
        asReference: reference,
        beforeApply: _recordHistory,
      );
      widget.onEdited?.call(script);
      setState(() => _message = report.summary);
    } catch (error) {
      if (mounted) setState(() => _message = '读取翻译文件失败：$error');
    }
  }

  Future<bool> _confirmReplaceTranslation(bool reference) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reference ? '替换校对参考？' : '替换当前译文？'),
        content: Text(
          reference ? '当前校对参考、参考角色名和多余行将被新文件替换。' : '当前译文、角色译名和多余行将被新文件替换。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('继续'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _export({bool share = false}) async {
    final script = widget.script;
    if (script == null || _busy) return;
    final unavailable = script.translationV2UnavailableReason;
    final format = await showDialog<_TranslationExportFormat>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(share ? '分享译文' : '导出译文'),
        children: [
          if (unavailable == null)
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(context, _TranslationExportFormat.v2),
              child: const Text('TXT v2（推荐）'),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(unavailable),
            ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, _TranslationExportFormat.legacy),
            child: const Text(r'旧 TXT（保留 \N）'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(
              context,
              _TranslationExportFormat.legacyWithoutMarkers,
            ),
            child: const Text(r'旧 TXT（不保存 \N）'),
          ),
        ],
      ),
    );
    if (!mounted || format == null || widget.script != script || _busy) return;
    setState(() => _busy = true);
    try {
      final content = format == _TranslationExportFormat.v2
          ? TranslationDocument.exportV2(script)
          : TranslationDocument.export(
              script,
              saveLineBreakMarkers: format == _TranslationExportFormat.legacy,
            );
      final fileName =
          '${script.name.replaceFirst(RegExp(r'\.json$'), '')}_zh.txt';
      if (share) {
        await FileService.shareTextFile(fileName: fileName, content: content);
        if (mounted) setState(() => _message = '已打开系统分享面板');
      } else {
        final path = await FileService.saveTextFile(
          fileName: fileName,
          content: content,
        );
        if (mounted) {
          setState(() => _message = path == null ? '已取消导出' : '已导出翻译文件');
        }
      }
    } catch (error) {
      if (mounted) setState(() => _message = '${share ? '分享' : '导出'}失败：$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _playVoice(String voiceId, double volume) async {
    final script = widget.script;
    if (script == null) return;
    await VoicePlaybackService.toggle(
      voiceId,
      scenarioId: script.scenarioId,
      scriptName: script.name,
      volume: volume,
    );
  }

  Future<void> _exportIssueReport() async {
    final script = widget.script;
    if (script == null) {
      setState(() => _message = '请先加载剧本 JSON');
      return;
    }
    final issues = script.lines.where((line) {
      return !validateLine(line).isValid ||
          line.mismatch ||
          line.hasReferenceDifference ||
          (line.reference.isNotEmpty && !line.proofread);
    }).toList();
    final buffer = StringBuffer()
      ..writeln('Sekai Text 校对问题报告')
      ..writeln('剧本：${script.name}')
      ..writeln('问题行：${issues.length}')
      ..writeln('参考文件多出：${script.referenceExtras.length} 行')
      ..writeln('当前译文多出：${script.translationExtras.length} 行')
      ..writeln();
    for (final line in issues) {
      final check = validateLine(line);
      buffer
        ..writeln('第 ${line.sourceIndex + 1} 行 · ${line.label}')
        ..writeln('原文：${line.sourceText.replaceAll('\n', r'\N')}')
        ..writeln('译文：${line.translation.replaceAll('\n', r'\N')}')
        ..writeln('参考：${line.reference.replaceAll('\n', r'\N')}')
        ..writeln(
          '问题：${[...check.messages, if (line.mismatch) '角色/顺序不一致', if (line.hasReferenceDifference) '与参考译文不同', if (line.reference.isNotEmpty && !line.proofread) '尚未确认'].join('；')}',
        )
        ..writeln();
    }
    if (script.referenceExtras.isNotEmpty) {
      buffer
        ..writeln('校对文件多余行：')
        ..writeln(script.referenceExtras.join('\n'))
        ..writeln();
    }
    if (script.translationExtras.isNotEmpty) {
      buffer
        ..writeln('当前译文多余行：')
        ..writeln(script.translationExtras.join('\n'))
        ..writeln();
    }
    final path = await FileService.saveTextFile(
      fileName:
          '${script.name.replaceAll(RegExp(r'\.json$'), '')}_proofread_report.txt',
      content: buffer.toString().trimRight(),
      dialogTitle: '导出校对问题报告',
    );
    if (mounted) {
      setState(() => _message = path == null ? '已取消导出' : '已导出校对问题报告');
    }
  }

  Future<void> _showReplaceDialog() async {
    final script = widget.script;
    if (script == null) return;
    final findController = TextEditingController();
    final replaceController = TextEditingController();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('批量替换译文'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: findController,
              autofocus: true,
              decoration: const InputDecoration(labelText: '查找内容'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: replaceController,
              decoration: const InputDecoration(labelText: '替换为'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, [
              findController.text,
              replaceController.text,
            ]),
            child: const Text('替换'),
          ),
        ],
      ),
    );
    findController.dispose();
    replaceController.dispose();
    if (result == null || result.isEmpty || !mounted) return;
    final find = result[0];
    if (find.isEmpty) {
      setState(() => _message = '查找内容不能为空');
      return;
    }
    _recordHistory();
    final count = script.replaceTranslations(find, result[1]);
    widget.onEdited?.call(script);
    setState(() => _message = count == 0 ? '没有找到匹配译文' : '已替换 $count 处译文');
  }

  Future<void> _clearTranslations() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空全部译文？'),
        content: const Text('此操作会清空当前项目的全部译文，但可以使用撤销恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.clearTranslations();
    widget.onEdited?.call(script);
    setState(() => _message = count == 0 ? '当前没有译文' : '已清空 $count 行译文');
  }

  Future<void> _clearReference() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除校对参考？'),
        content: const Text('会移除参考译文、参考角色名和多余参考行；当前译文不会改变。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.clearReferences();
    widget.onEdited?.call(script);
    setState(() => _message = count == 0 ? '当前没有校对参考' : '已清除 $count 条校对参考');
  }

  Future<void> _fillSourceTranslations() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('用原文填充译文？'),
        content: const Text('会覆盖当前译文和角色译名，填充后的内容可以使用撤销恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('填充'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.fillSourceTranslations();
    widget.onEdited?.call(script);
    setState(() => _message = count == 0 ? '原文已经填充' : '已用原文填充 $count 行');
  }

  void _normalizeTranslations() {
    final script = widget.script;
    if (script == null) return;
    _recordHistory();
    final count = script.normalizeTranslations();
    widget.onEdited?.call(script);
    setState(() => _message = count == 0 ? '没有需要规范的对白标点' : '已规范 $count 行对白');
  }

  bool _needsReview(StoryLine line) =>
      line.mismatch ||
      line.hasReferenceDifference ||
      (line.reference.isNotEmpty && !line.proofread);

  Future<void> _showIssues() async {
    final script = widget.script;
    if (script == null) return;
    final issues = <MapEntry<StoryLine, List<String>>>[];
    for (final line in script.lines) {
      final check = validateLine(line);
      final messages = [
        ...check.messages,
        if (line.mismatch) '角色/顺序不一致',
        if (line.hasReferenceDifference) '与参考译文不同',
        if (line.reference.isNotEmpty && !line.proofread) '尚未确认',
      ];
      if (messages.isNotEmpty) issues.add(MapEntry(line, messages));
    }
    final extraGroups = {
      if (script.translationExtras.isNotEmpty)
        '译文多出条目': script.translationExtras,
      if (script.referenceExtras.isNotEmpty) '校对文件多出条目': script.referenceExtras,
    }.entries.toList();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('检查结果（${issues.length} 行）'),
        content: SizedBox(
          width: 520,
          height: MediaQuery.sizeOf(context).height * 0.58,
          child: issues.isEmpty && extraGroups.isEmpty
              ? const Center(child: Text('没有发现问题'))
              : ListView.builder(
                  itemCount: issues.length + extraGroups.length,
                  itemBuilder: (context, index) {
                    if (index < extraGroups.length) {
                      final group = extraGroups[index];
                      return ExpansionTile(
                        title: Text('${group.key} · ${group.value.length}'),
                        children: [
                          for (final text in group.value)
                            ListTile(title: Text(text)),
                        ],
                      );
                    }
                    final entry = issues[index - extraGroups.length];
                    return ListTile(
                      dense: true,
                      title: Text(
                        '第 ${entry.key.sourceIndex + 1} 行 · ${entry.key.label}',
                      ),
                      subtitle: Text(entry.value.join('；')),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  List<StoryLine> _visibleLines(ScriptDocument script) {
    final query = _search.trim().toLowerCase();
    final hasReference = script.lines.any((line) => line.reference.isNotEmpty);
    return script.lines.where((line) {
      if (identical(line, _editingLine)) return true;
      final matchesQuery =
          query.isEmpty ||
          '${line.speaker} ${line.speakerTranslation} ${line.reference} '
                  '${line.sourceText} ${line.translation}'
              .toLowerCase()
              .contains(query);
      final differs = !_onlyDiff || _needsReview(line);
      final problem =
          !_onlyProblems || !validateLine(line).isValid || _needsReview(line);
      final untranslated = !_onlyUntranslated || line.isUntranslated;
      final scene = !_sceneOnly || !line.isDialogue;
      final speaker = _speakerFilter == null || line.speaker == _speakerFilter;
      final mode = switch (_editorMode) {
        _EditorMode.translate => true,
        _EditorMode.proofread =>
          !hasReference ||
              line.reference.isNotEmpty ||
              line.mismatch ||
              line.hasReferenceDifference,
        _EditorMode.agreement => !hasReference || _needsReview(line),
      };
      return matchesQuery &&
          differs &&
          problem &&
          untranslated &&
          scene &&
          speaker &&
          mode;
    }).toList();
  }

  List<String> _speakers(ScriptDocument script) {
    final names = <String>{
      for (final line in script.lines)
        if (line.isDialogue) line.speaker,
    }.toList()..sort();
    return names;
  }

  void _confirmAllReference() {
    final script = widget.script;
    if (script == null) return;
    final pending = script.lines
        .where((line) => line.reference.isNotEmpty && !line.proofread)
        .toList();
    if (pending.isNotEmpty) _recordHistory();
    var count = 0;
    for (final line in pending) {
      line.proofread = true;
      count++;
    }
    widget.onEdited?.call(script);
    setState(() => _message = count == 0 ? '没有待确认的参考行' : '已确认 $count 行');
  }

  void _insertLineAfter(StoryLine line) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    script.insertDialogueAfter(index);
    widget.onEdited?.call(script);
    setState(() => _message = '已在第 ${index + 1} 行后新增对话');
  }

  Future<void> _removeLine(StoryLine line) async {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除事件？'),
        content: Text('将删除第 ${index + 1} 行“${line.label}”及其当前译文。'),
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
    if (confirmed != true || !mounted) return;
    _recordHistory();
    script.removeLineAt(index);
    widget.onEdited?.call(script);
    setState(() => _message = '已删除事件');
  }

  void _mergeLine(StoryLine line) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    if (!script.mergeLineWithNext(index)) {
      setState(() => _message = '只能合并相邻且角色相同的事件');
      return;
    }
    widget.onEdited?.call(script);
    setState(() => _message = '已合并当前事件与下一事件');
  }

  void _moveLine(StoryLine line, int offset) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    if (!script.moveLine(index, offset)) {
      setState(() => _message = offset < 0 ? '已经是第一行' : '已经是最后一行');
      return;
    }
    widget.onEdited?.call(script);
    setState(() => _message = offset < 0 ? '已上移当前事件' : '已下移当前事件');
  }

  Future<void> _showBatchReorder(ScriptDocument script) async {
    final selected = <StoryLine>{};
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, dialogSetState) {
          void moveSelected(int offset) {
            if (!script.moveLines(selected, offset)) {
              setState(
                () => _message = offset < 0 ? '所选事件无法继续上移' : '所选事件无法继续下移',
              );
              return;
            }
            widget.onEdited?.call(script);
            dialogSetState(() {});
            setState(() => _message = offset < 0 ? '已批量上移所选事件' : '已批量下移所选事件');
          }

          return AlertDialog(
            title: Text('批量重排（已选 ${selected.length} 行）'),
            content: SizedBox(
              width: 460,
              height: MediaQuery.sizeOf(context).height * 0.58,
              child: ListView.builder(
                itemCount: script.lines.length,
                itemBuilder: (context, index) {
                  final line = script.lines[index];
                  return CheckboxListTile(
                    key: ObjectKey(line),
                    dense: true,
                    value: selected.contains(line),
                    onChanged: (value) {
                      if (value == true) {
                        selected.add(line);
                      } else {
                        selected.remove(line);
                      }
                      dialogSetState(() {});
                    },
                    secondary: Text('${index + 1}'),
                    title: Text('${line.label} · ${line.sourceText}'),
                    subtitle: line.translation.isEmpty
                        ? null
                        : Text(line.translation),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: selected.isEmpty ? null : () => moveSelected(-1),
                child: const Text('上移所选'),
              ),
              TextButton(
                onPressed: selected.isEmpty ? null : () => moveSelected(1),
                child: const Text('下移所选'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('完成'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showSpeakerStats(ScriptDocument script) async {
    final stats = <String, _SpeakerStat>{};
    for (final line in script.lines.where((line) => line.isDialogue)) {
      final stat = stats.putIfAbsent(line.speaker, _SpeakerStat.new);
      stat.lines++;
      stat.translated += line.translation.trim().isEmpty ? 0 : 1;
      stat.characters += line.translation.replaceAll('\n', '').length;
    }
    final rows = stats.entries.toList()
      ..sort((a, b) => b.value.characters.compareTo(a.value.characters));
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('角色统计'),
        content: SizedBox(
          width: 420,
          child: rows.isEmpty
              ? const Text('暂无角色对话')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final entry = rows[index];
                    final stat = entry.value;
                    return ListTile(
                      dense: true,
                      title: Text(entry.key),
                      subtitle: Text(
                        '${stat.translated}/${stat.lines} 行已翻译 · ${stat.characters} 字',
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditorFilters(ScriptDocument script) async {
    await _showWorkspaceSheet<void>(
      context,
      title: '筛选与工作模式',
      children: [
        StatefulBuilder(
          builder: (sheetContext, refreshSheet) {
            void update(VoidCallback change) {
              if (!mounted || widget.script != script) return;
              setState(change);
              refreshSheet(() {});
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final mode in _EditorMode.values)
                      ChoiceChip(
                        label: Text(mode.label),
                        selected: _editorMode == mode,
                        onSelected: (_) => update(() => _editorMode = mode),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看未翻译'),
                  value: _onlyUntranslated,
                  onChanged: (value) => update(() => _onlyUntranslated = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看问题'),
                  value: _onlyProblems,
                  onChanged: (value) => update(() => _onlyProblems = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看待处理差异'),
                  value: _onlyDiff,
                  onChanged: (value) => update(() => _onlyDiff = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看场景'),
                  value: _sceneOnly,
                  onChanged: (value) => update(() {
                    _sceneOnly = value;
                    if (value) _speakerFilter = null;
                  }),
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey(_speakerFilter),
                  initialValue: _speakerFilter ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '角色'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('全部角色')),
                    for (final name in _speakers(script))
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  onChanged: (value) => update(() {
                    _speakerFilter = value == null || value.isEmpty
                        ? null
                        : value;
                    if (_speakerFilter != null) _sceneOnly = false;
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => update(() {
                        _editorMode = _EditorMode.translate;
                        _onlyDiff = false;
                        _onlyProblems = false;
                        _onlyUntranslated = false;
                        _sceneOnly = false;
                        _speakerFilter = null;
                      }),
                      child: const Text('重置'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('完成'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _showImportActions() async {
    await _showWorkspaceActions(
      context,
      title: '导入',
      actions: [
        (Icons.folder_open, '打开其他剧本', _pickScript),
        (Icons.translate, '导入译文', () => _pickTranslation(reference: false)),
        (
          Icons.compare_arrows,
          '导入校对文件',
          () => _pickTranslation(reference: true),
        ),
      ],
    );
  }

  Future<void> _showEditorTools(ScriptDocument script) async {
    await _showWorkspaceActions(
      context,
      title: '编辑工具',
      actions: [
        (Icons.share_outlined, '分享译文', () => _export(share: true)),
        (Icons.fact_check_outlined, '检查问题', _showIssues),
        (Icons.description_outlined, '导出问题报告', _exportIssueReport),
        if (script.lines.any((line) => line.reference.isNotEmpty))
          (Icons.done_all, '确认全部参考行', _confirmAllReference),
        (Icons.bar_chart, '角色统计', () => _showSpeakerStats(script)),
        (Icons.find_replace, '批量替换译文', _showReplaceDialog),
        (Icons.language, '填充原文', _fillSourceTranslations),
        (Icons.auto_fix_high_outlined, '规范标点', _normalizeTranslations),
        if (script.lines.length >= 2)
          (Icons.reorder, '批量重排', () => _showBatchReorder(script)),
        if (script.lines.any(
              (line) =>
                  line.reference.isNotEmpty ||
                  line.referenceSpeaker.isNotEmpty ||
                  line.referenceMismatch,
            ) ||
            script.referenceExtras.isNotEmpty)
          (Icons.clear_outlined, '清除校对参考', _clearReference),
        (Icons.delete_outline, '清空译文', _clearTranslations),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final script = widget.script;
    final visible = script == null
        ? const <StoryLine>[]
        : _visibleLines(script);
    final translatedCount =
        script?.lines
            .where((line) => line.translation.trim().isNotEmpty)
            .length ??
        0;
    final issueCount =
        (script?.lines
                .where(
                  (line) => !validateLine(line).isValid || _needsReview(line),
                )
                .length ??
            0) +
        (script?.referenceExtras.length ?? 0) +
        (script?.translationExtras.length ?? 0);
    final proofreadCount =
        script?.lines.where((line) => line.proofread).length ?? 0;
    Widget buildLine(BuildContext context, int index) {
      final line = visible[index];
      return _EditorLineCard(
        key: ObjectKey(line),
        line: line,
        character:
            _characterDirectory?.findBySpeaker(line.speaker) ??
            _characterDirectory?.findByCharacter2dId(line.character2dId),
        onFocusChanged: (focused) {
          if (!mounted || widget.script != script) return;
          if (focused) {
            setState(() => _editingLine = line);
          } else if (identical(_editingLine, line)) {
            setState(() => _editingLine = null);
          }
        },
        onInsertLine: () => _insertLineAfter(line),
        onRemoveLine: () => _removeLine(line),
        onMergeLine: () => _mergeLine(line),
        onMoveUp: () => _moveLine(line, -1),
        onMoveDown: () => _moveLine(line, 1),
        onPlayVoice: (id) => _playVoice(id, line.voiceVolume),
        scenarioId: script?.scenarioId ?? '',
        onEditStart: _recordHistory,
        onSpeakerChanged: (value) {
          final current = widget.script;
          if (current == null) return;
          current.replaceSpeakerTranslations(line.speaker, value);
          setState(() {});
          widget.onEdited?.call(current);
        },
        onChanged: () {
          setState(() {});
          final current = widget.script;
          if (current != null) widget.onEdited?.call(current);
        },
      );
    }

    if (script == null) {
      return Column(
        children: [
          const ListTile(title: Text('翻译编辑')),
          if (_message != null) ListTile(title: Text(_message!)),
          Expanded(child: _EmptyEditor(onOpen: _pickScript)),
        ],
      );
    }

    final keyboardOpen = widget.keyboardOpen;
    final scheme = Theme.of(context).colorScheme;
    final filterCount = [
      _onlyDiff,
      _onlyProblems,
      _onlyUntranslated,
      _sceneOnly,
      _speakerFilter != null,
    ].where((enabled) => enabled).length;
    return Column(
      children: [
        if (!keyboardOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    script.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: _busy || !_history.canUndo ? null : _undo,
                  tooltip: '撤销',
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  onPressed: _busy || !_history.canRedo ? null : _redo,
                  tooltip: '重做',
                  icon: const Icon(Icons.redo),
                ),
                IconButton(
                  onPressed: _busy ? null : () => _showEditorTools(script),
                  tooltip: '编辑工具',
                  icon: const Icon(Icons.more_horiz),
                ),
              ],
            ),
          ),
        if (!keyboardOpen)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '已译 $translatedCount / ${script.lines.length} · 已确认 $proofreadCount · 问题 $issueCount',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        if (_searchOpen && (!keyboardOpen || _searchFocus.hasFocus))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchFocus.unfocus(),
              onChanged: (value) => setState(() => _search = value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: '搜索角色或文本',
                suffixIcon: IconButton(
                  tooltip: '关闭搜索并清除关键词',
                  onPressed: () {
                    _searchFocus.unfocus();
                    _searchController.clear();
                    setState(() {
                      _searchOpen = false;
                      _search = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
              ),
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
          child: ListView.builder(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            itemCount: visible.isEmpty ? 1 : visible.length,
            findChildIndexCallback: (key) {
              final index = visible.indexOf(
                (key as ObjectKey).value as StoryLine,
              );
              return index < 0 ? null : index;
            },
            itemBuilder: (context, index) => visible.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('没有匹配的行')),
                  )
                : buildLine(context, index),
          ),
        ),
        if (!keyboardOpen) const _VoiceStrip(),
        if (!keyboardOpen)
          Material(
            color: scheme.surfaceContainer,
            child: Row(
              children: [
                _WorkspaceAction(
                  icon: Icons.search,
                  label: '搜索',
                  selected: _searchOpen,
                  onPressed: () {
                    setState(() => _searchOpen = true);
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _searchOpen) _searchFocus.requestFocus();
                    });
                  },
                ),
                _WorkspaceAction(
                  icon: Icons.tune,
                  label: filterCount > 0
                      ? '筛选 · $filterCount'
                      : _editorMode == _EditorMode.translate
                      ? '筛选'
                      : _editorMode.label,
                  tooltip: '筛选与工作模式',
                  selected:
                      filterCount > 0 || _editorMode != _EditorMode.translate,
                  onPressed: () => _showEditorFilters(script),
                ),
                _WorkspaceAction(
                  icon: Icons.file_open_outlined,
                  label: '导入',
                  onPressed: _busy ? null : _showImportActions,
                ),
                _WorkspaceAction(
                  icon: Icons.ios_share,
                  label: '导出',
                  tooltip: '导出译文',
                  onPressed: _busy ? null : () => _export(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

Future<T?> _showWorkspaceSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    top: false,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  ),
);

Future<void> _showWorkspaceActions(
  BuildContext context, {
  required String title,
  required List<(IconData, String, VoidCallback)> actions,
}) async {
  final action = await _showWorkspaceSheet<VoidCallback>(
    context,
    title: title,
    children: [
      for (final (icon, label, run) in actions)
        Builder(
          builder: (context) => ListTile(
            leading: Icon(icon),
            title: Text(label),
            onTap: () => Navigator.pop(context, run),
          ),
        ),
    ],
  );
  if (context.mounted) action?.call();
}

class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.id, required this.onPressed});
  final String id;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<VoicePreview?>(
    valueListenable: VoicePlaybackService.state,
    builder: (context, preview, _) {
      final phase = preview?.id == id ? preview?.phase : null;
      return IconButton(
        tooltip: switch (phase) {
          VoicePreviewPhase.loading => '取消加载语音',
          VoicePreviewPhase.playing => '暂停语音',
          VoicePreviewPhase.paused => '继续语音',
          VoicePreviewPhase.failed => '重试语音',
          null => '播放语音',
        },
        icon: Icon(switch (phase) {
          VoicePreviewPhase.loading => Icons.hourglass_top,
          VoicePreviewPhase.playing => Icons.pause_circle_outline,
          VoicePreviewPhase.failed => Icons.refresh,
          _ => Icons.play_circle_outline,
        }),
        onPressed: onPressed,
      );
    },
  );
}

class _VoiceStrip extends StatelessWidget {
  const _VoiceStrip();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<VoicePreview?>(
    valueListenable: VoicePlaybackService.state,
    builder: (context, preview, _) {
      if (preview == null) return const SizedBox.shrink();
      final scheme = Theme.of(context).colorScheme;
      final phase = preview.phase;
      return Material(
        color: scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 6, 3),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.graphic_eq, color: scheme.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      switch (phase) {
                        VoicePreviewPhase.loading => '正在加载原声',
                        VoicePreviewPhase.playing => '播放原声',
                        VoicePreviewPhase.paused => '原声已暂停',
                        VoicePreviewPhase.failed => '原声播放失败',
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                  if (phase == VoicePreviewPhase.playing ||
                      phase == VoicePreviewPhase.paused)
                    IconButton(
                      tooltip: phase == VoicePreviewPhase.playing
                          ? '暂停原声'
                          : '继续原声',
                      icon: Icon(
                        phase == VoicePreviewPhase.playing
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      onPressed: VoicePlaybackService.toggleCurrent,
                    ),
                  if (preview.error != null)
                    IconButton(
                      tooltip: '查看播放错误',
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => _showWorkspaceSheet<void>(
                        context,
                        title: '播放失败',
                        children: [SelectableText(preview.error!)],
                      ),
                    ),
                  IconButton(
                    tooltip: '关闭播放器',
                    icon: const Icon(Icons.close),
                    onPressed: VoicePlaybackService.stop,
                  ),
                ],
              ),
              if (phase == VoicePreviewPhase.loading)
                const LinearProgressIndicator()
              else if (phase != VoicePreviewPhase.failed)
                StreamBuilder<Duration>(
                  stream: VoicePlaybackService.position,
                  builder: (context, position) {
                    final total =
                        VoicePlaybackService.duration?.inMilliseconds ?? 0;
                    final elapsed = position.data?.inMilliseconds ?? 0;
                    return LinearProgressIndicator(
                      value: total <= 0
                          ? 0
                          : (elapsed / total).clamp(0, 1).toDouble(),
                      semanticsLabel: '语音播放进度',
                    );
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _WorkspaceAction extends StatelessWidget {
  const _WorkspaceAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: Tooltip(
          message: tooltip ?? label,
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 56),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              foregroundColor: selected ? scheme.primary : scheme.onSurface,
              shape: const RoundedRectangleBorder(),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    child: Icon(icon, size: 21),
                  ),
                ),
                const SizedBox(height: 2),
                Text(label, maxLines: 2, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyEditor extends StatelessWidget {
  const _EmptyEditor({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Center(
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
          const Text('导入一个剧本 JSON 开始工作'),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.folder_open),
            label: const Text('选择文件'),
          ),
        ],
      ),
    ),
  );
}

class _SpeakerStat {
  int lines = 0;
  int translated = 0;
  int characters = 0;
}

({Color background, Color foreground}) _characterAvatarColors(
  BuildContext context,
  CharacterProfile? character,
) {
  final colors = Theme.of(context).colorScheme;
  return switch (character?.unit) {
    'light_sound' => (
      background: colors.primaryContainer,
      foreground: colors.onPrimaryContainer,
    ),
    'idol' => (
      background: colors.secondaryContainer,
      foreground: colors.onSecondaryContainer,
    ),
    'street' => (
      background: colors.tertiaryContainer,
      foreground: colors.onTertiaryContainer,
    ),
    _ => (
      background: colors.surfaceContainerHighest,
      foreground: colors.onSurfaceVariant,
    ),
  };
}

class _CachedArtwork extends StatefulWidget {
  const _CachedArtwork({
    required this.urls,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.label,
    this.cacheWidth,
  });

  final List<Uri> urls;
  final Widget fallback;
  final BoxFit fit;
  final String? label;
  final int? cacheWidth;

  @override
  State<_CachedArtwork> createState() => _CachedArtworkState();
}

class _CachedArtworkState extends State<_CachedArtwork> {
  Future<Uint8List>? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _CachedArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.urls, widget.urls)) _load();
  }

  void _load() =>
      _bytes = widget.urls.isEmpty ? null : MediaStore.image(widget.urls);

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: _bytes,
    builder: (context, snapshot) {
      final bytes = snapshot.connectionState == ConnectionState.done
          ? snapshot.data
          : null;
      if (bytes == null) return widget.fallback;
      return Image.memory(
        bytes,
        fit: widget.fit,
        cacheWidth: widget.cacheWidth,
        semanticLabel: widget.label,
        excludeFromSemantics: widget.label == null,
        errorBuilder: (context, error, stackTrace) => widget.fallback,
      );
    },
  );
}

class _CharacterAvatar extends StatelessWidget {
  const _CharacterAvatar({
    required this.character,
    required this.fallbackText,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final CharacterProfile? character;
  final String fallbackText;
  final Color backgroundColor;
  final Color foregroundColor;
  static const double radius = 16;

  @override
  Widget build(BuildContext context) {
    final uri = character == null
        ? null
        : CharacterImageService.avatarUri(character!);
    final fallback = Center(child: Text(fallbackText));
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      child: uri == null
          ? fallback
          : ClipOval(
              child: SizedBox(
                width: radius * 2,
                height: radius * 2,
                child: _CachedArtwork(
                  urls: [uri],
                  fallback: fallback,
                  cacheWidth:
                      (radius * 2 * MediaQuery.devicePixelRatioOf(context))
                          .ceil(),
                ),
              ),
            ),
    );
  }
}

class _EditorLineCard extends StatefulWidget {
  const _EditorLineCard({
    required this.line,
    required this.character,
    required this.onChanged,
    required this.onFocusChanged,
    required this.onInsertLine,
    required this.onRemoveLine,
    required this.onMergeLine,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onPlayVoice,
    required this.scenarioId,
    required this.onEditStart,
    required this.onSpeakerChanged,
    super.key,
  });

  final StoryLine line;
  final CharacterProfile? character;
  final VoidCallback onChanged;
  final ValueChanged<bool> onFocusChanged;
  final VoidCallback onInsertLine;
  final VoidCallback onRemoveLine;
  final VoidCallback onMergeLine;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final ValueChanged<String> onPlayVoice;
  final String scenarioId;
  final VoidCallback onEditStart;
  final ValueChanged<String> onSpeakerChanged;

  @override
  State<_EditorLineCard> createState() => _EditorLineCardState();
}

class _EditorLineCardState extends State<_EditorLineCard> {
  late final _translationController = TextEditingController(
    text: widget.line.translation,
  );

  @override
  void didUpdateWidget(covariant _EditorLineCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = widget.line.translation;
    if (_translationController.text != text) {
      _translationController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  Future<void> _editSpeaker() async {
    final line = widget.line;
    var name = line.speakerTranslation;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('角色译名 · ${line.speaker}'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: '应用到该角色的所有对话'),
          onChanged: (value) => name = value,
          onFieldSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, name),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (!mounted || widget.line != line || value == null) return;
    if (value.trim() == line.speakerTranslation && !line.explicitEmptySpeaker) {
      return;
    }
    widget.onEditStart();
    widget.onSpeakerChanged(value);
  }

  @override
  void dispose() {
    _translationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.line;
    final character = widget.character;
    final onChanged = widget.onChanged;
    final onInsertLine = widget.onInsertLine;
    final onRemoveLine = widget.onRemoveLine;
    final onMergeLine = widget.onMergeLine;
    final onMoveUp = widget.onMoveUp;
    final onMoveDown = widget.onMoveDown;
    final onPlayVoice = widget.onPlayVoice;
    final onEditStart = widget.onEditStart;
    final check = validateLine(line);
    final isDifferent = line.hasReferenceDifference;
    final colorScheme = Theme.of(context).colorScheme;
    final background = colorScheme.surfaceContainerLow;
    final avatarColors = _characterAvatarColors(context, character);
    final avatarText =
        character?.avatarLabel ??
        (line.speaker.trim().isEmpty
            ? '?'
            : line.speaker.trim().substring(0, 1));

    return Focus(
      onFocusChange: widget.onFocusChanged,
      child: Card(
        color: background,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CharacterAvatar(
                    character: character,
                    fallbackText: avatarText,
                    backgroundColor: avatarColors.background,
                    foregroundColor: avatarColors.foreground,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${line.sourceIndex + 1} · ${line.isDialogue ? line.effectiveSpeaker : line.label}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  if (line.voiceIds.isNotEmpty)
                    _VoiceButton(
                      id: '${widget.scenarioId}\n${line.voiceIds.first}',
                      onPressed: () => onPlayVoice(line.voiceIds.first),
                    ),
                  IconButton(
                    tooltip: '事件操作',
                    icon: const Icon(Icons.more_horiz),
                    onPressed: () => _showWorkspaceActions(
                      context,
                      title: '第 ${line.sourceIndex + 1} 个事件',
                      actions: [
                        if (line.isDialogue)
                          (Icons.badge_outlined, '修改角色译名', _editSpeaker),
                        (Icons.arrow_upward, '移动到上一事件', onMoveUp),
                        (Icons.arrow_downward, '移动到下一事件', onMoveDown),
                        (Icons.add, '在下方新增对话', onInsertLine),
                        (Icons.merge, '与下一事件合并', onMergeLine),
                        (Icons.delete_outline, '删除此事件', onRemoveLine),
                      ],
                    ),
                  ),
                ],
              ),
              if (isDifferent ||
                  line.mismatch ||
                  line.inserted ||
                  line.closeWindow ||
                  line.shake ||
                  line.proofread ||
                  !line.isDialogue)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    [
                      if (line.inserted) '新增事件',
                      if (line.effectType == 8) '地点横幅',
                      if (line.effectType == 18) '地点角标',
                      if (line.mismatch) '顺序不一致',
                      if (isDifferent) '与参考有差异',
                      if (line.hasReferenceSpeakerDifference) '参考角色名不同',
                      if (line.closeWindow) '结束对话框',
                      if (line.shake) '震动',
                      if (line.proofread) '已确认',
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: line.mismatch
                          ? colorScheme.error
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (line.sourceText.isNotEmpty) ...[
                Text(
                  line.sourceText,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _translationController,
                minLines: 2,
                maxLines: StoryLine.maxTranslationLines,
                keyboardType: TextInputType.multiline,
                onTap: onEditStart,
                inputFormatters: [
                  TextInputFormatter.withFunction((previous, next) {
                    if (!next.composing.isCollapsed) return next;
                    final lines = StoryLine.textLineCount(next.text);
                    if (lines <= StoryLine.maxTranslationLines ||
                        lines <= StoryLine.textLineCount(line.translation)) {
                      return next;
                    }
                    if (previous.text == line.translation) return previous;
                    return TextEditingValue(
                      text: line.translation,
                      selection: TextSelection.collapsed(
                        offset: line.translation.length,
                      ),
                    );
                  }),
                ],
                onChanged: (text) {
                  if (StoryLine.textLineCount(text) >
                          StoryLine.maxTranslationLines &&
                      StoryLine.textLineCount(text) >
                          StoryLine.textLineCount(line.translation)) {
                    return;
                  }
                  line.translation = text;
                  onChanged();
                },
                decoration: InputDecoration(
                  labelText: line.isDialogue ? '译文' : '场景译文',
                  helperText: '最多 ${StoryLine.maxTranslationLines} 行',
                ),
              ),
              if (line.reference.isNotEmpty) ...[
                const Divider(),
                Text(
                  '参考${line.referenceSpeaker.isEmpty ? '' : '（${line.referenceSpeaker}）'}\n${line.reference}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed:
                          StoryLine.textLineCount(line.reference) >
                              StoryLine.maxTranslationLines
                          ? null
                          : () {
                              onEditStart();
                              TranslationDocument.adoptReference(line);
                              onChanged();
                            },
                      icon: const Icon(Icons.content_copy_outlined),
                      label: const Text('采用参考'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        onEditStart();
                        line.proofread = !line.proofread;
                        onChanged();
                      },
                      icon: Icon(
                        line.proofread
                            ? Icons.verified
                            : Icons.check_circle_outline,
                      ),
                      label: Text(line.proofread ? '取消确认' : '确认此行'),
                    ),
                  ],
                ),
              ],
              if (!check.isValid)
                Text(
                  check.messages.join(' · '),
                  style: TextStyle(color: colorScheme.onSurface),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogCategoryButton extends StatelessWidget {
  const _CatalogCategoryButton({
    required this.category,
    required this.selected,
    required this.onPressed,
  });

  final StoryCategory category;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = switch (category) {
      StoryCategory.main => '主线',
      StoryCategory.event => '活动',
      StoryCategory.special => '特殊',
      StoryCategory.character => '角色',
      StoryCategory.area => '地图',
      StoryCategory.greet => '语音',
    };
    return Semantics(
      selected: selected,
      child: Tooltip(
        message: category.label,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: selected
                ? colors.onPrimary
                : colors.onSurfaceVariant,
            backgroundColor: selected ? colors.primary : Colors.transparent,
            minimumSize: const Size(48, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _ActivityGroupTabs extends StatelessWidget {
  const _ActivityGroupTabs({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final Map<int, String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final behavior = ScrollConfiguration.of(context);
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: ScrollConfiguration(
        behavior: behavior.copyWith(
          dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final group in labels.entries)
                Semantics(
                  selected: group.key == selected,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelected(group.key),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: 48,
                        minWidth: 52,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: group.key == selected
                                ? colors.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        group.value,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: group.key == selected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: group.key == selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _DownloadPanel {
  catalog('故事', '故事目录'),
  tasks('任务', '下载任务'),
  files('文件', '已下载文件');

  const _DownloadPanel(this.label, this.description);
  final String label;
  final String description;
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
  final _catalogSearchController = TextEditingController();
  List<DownloadedFile> _files = const [];
  List<DownloadTaskRecord> _tasks = const [];
  String? _message;
  bool _downloading = false;
  bool _catalogLoading = false;
  StoryCatalog? _catalog;
  StoryCategory _category = StoryCategory.main;
  int _catalogCharacterFilter = 0;
  String _catalogEventTypeFilter = '';
  int _catalogAreaFilter = 0;
  String _catalogRarityFilter = '';
  String _catalogActionFilter = '';
  bool _catalogGreetByTime = false;
  String _catalogSearch = '';
  String? _collectionId;
  String? _chapterId;
  DownloadCancellationToken? _downloadToken;
  DownloadTaskRecord? _activeTask;
  double? _downloadProgress;
  Timer? _taskPollTimer;
  int _catalogRevision = 0;

  @override
  void initState() {
    super.initState();
    _refreshFiles();
    _refreshTasks();
    DownloadSourceService.setting.addListener(_sourceChanged);
    unawaited(_loadCatalog());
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

  Future<void> _refreshFiles() async {
    final files = await FileService.listDownloads();
    if (mounted) setState(() => _files = files);
  }

  Future<void> _refreshTasks() async {
    final tasks = await DownloadTaskService.list();
    if (mounted) {
      setState(() => _tasks = tasks);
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

  List<StoryCollection> _collectionsFor(
    StoryCatalog catalog,
    StoryCategory category,
  ) => category == StoryCategory.greet
      ? catalog.forGreetSort(byTime: _catalogGreetByTime)
      : catalog.forCategory(category);

  List<StoryCollection> get _catalogCollections {
    final catalog = _catalog;
    return catalog == null
        ? const <StoryCollection>[]
        : _collectionsFor(catalog, _category);
  }

  List<StoryCollection> get _collections {
    final collections = _catalogCollections;
    return collections
        .where((collection) => _eventTypeMatches(collection))
        .where(_catalogSearchMatchesCollection)
        .where((collection) => collection.chapters.any(_catalogChapterMatches))
        .toList();
  }

  List<StoryChapter> _chaptersFor(StoryCollection collection) {
    final query = _catalogSearch.trim().toLowerCase();
    final collectionMatches =
        query.isNotEmpty && collection.title.toLowerCase().contains(query);
    return collection.chapters
        .where(_catalogChapterMatches)
        .where(
          (chapter) =>
              query.isEmpty ||
              collectionMatches ||
              chapter.title.toLowerCase().contains(query),
        )
        .toList();
  }

  bool _catalogSearchMatchesCollection(StoryCollection collection) {
    final query = _catalogSearch.trim().toLowerCase();
    if (query.isEmpty) return true;
    return collection.title.toLowerCase().contains(query) ||
        collection.chapters.any(
          (chapter) => chapter.title.toLowerCase().contains(query),
        );
  }

  bool _eventTypeMatches(StoryCollection collection) =>
      _catalogEventTypeFilter.isEmpty ||
      collection.eventType == _catalogEventTypeFilter;

  bool _catalogChapterMatches(StoryChapter chapter) {
    if (_catalogCharacterFilter > 0 &&
        !chapter.characterIds.contains(_catalogCharacterFilter)) {
      return false;
    }
    if (_catalogAreaFilter > 0 && chapter.areaId != _catalogAreaFilter) {
      return false;
    }
    if (_catalogRarityFilter.isNotEmpty &&
        chapter.rarity != _catalogRarityFilter) {
      return false;
    }
    if (_category == StoryCategory.area && _catalogActionFilter.isNotEmpty) {
      final matches = switch (_catalogActionFilter) {
        'initial' => chapter.isBaseArea && !chapter.isNextGrade,
        'upgrade' => chapter.isBaseArea && chapter.isNextGrade,
        'additional' => !chapter.isBaseArea,
        _ => true,
      };
      if (!matches) return false;
    }
    return true;
  }

  List<int> get _catalogCharacterIds {
    final ids = <int>{};
    for (final collection in _catalogCollections) {
      ids.addAll(collection.characterIds);
      for (final chapter in collection.chapters) {
        ids.addAll(chapter.characterIds);
      }
    }
    return ids.toList()..sort();
  }

  Map<int, String> get _catalogAreas {
    final areas = <int, String>{};
    for (final collection in _catalogCollections) {
      for (final chapter in collection.chapters) {
        if (chapter.areaId > 0) areas[chapter.areaId] = chapter.areaName;
      }
    }
    return areas;
  }

  List<String> get _catalogEventTypes {
    final types = <String>{
      for (final collection in _catalogCollections)
        if (collection.eventType.isNotEmpty) collection.eventType,
    };
    return types.toList()..sort();
  }

  List<String> get _catalogRarities {
    final rarities = <String>{};
    for (final collection in _catalogCollections) {
      for (final chapter in collection.chapters) {
        if (chapter.rarity.isNotEmpty) rarities.add(chapter.rarity);
      }
    }
    return rarities.toList()..sort();
  }

  List<String> get _catalogActionFilters =>
      _category == StoryCategory.area &&
          (_catalog?.forCategory(StoryCategory.area) ??
                  const <StoryCollection>[])
              .expand((collection) => collection.chapters)
              .isNotEmpty
      ? const ['initial', 'upgrade', 'additional']
      : const [];

  String _eventTypeLabel(String value) => switch (value) {
    'marathon' => '马拉松活动',
    'cheerful_carnival' => '欢乐嘉年华',
    'world_bloom' => 'World Bloom',
    _ => value,
  };

  void _resetCatalogSelection() {
    final collections = _collections;
    _collectionId = collections.isEmpty ? null : collections.first.id;
    final chapters = collections.isEmpty
        ? const <StoryChapter>[]
        : _chaptersFor(collections.first);
    _chapterId = chapters.isEmpty ? null : chapters.first.id;
  }

  void _setCatalogFilters({
    int? character,
    String? eventType,
    int? area,
    String? rarity,
    String? actionFilter,
    bool? greetByTime,
  }) {
    setState(() {
      if (character != null) _catalogCharacterFilter = character;
      if (eventType != null) _catalogEventTypeFilter = eventType;
      if (area != null) _catalogAreaFilter = area;
      if (rarity != null) _catalogRarityFilter = rarity;
      if (actionFilter != null) _catalogActionFilter = actionFilter;
      if (greetByTime != null) _catalogGreetByTime = greetByTime;
      _resetCatalogSelection();
    });
  }

  StoryCollection? get _selectedCollection {
    for (final collection in _collections) {
      if (collection.id == _collectionId) return collection;
    }
    return _collections.isEmpty ? null : _collections.first;
  }

  StoryChapter? get _selectedChapter {
    final collection = _selectedCollection;
    if (collection == null) return null;
    for (final chapter in _chaptersFor(collection)) {
      if (chapter.id == _chapterId) return chapter;
    }
    final chapters = _chaptersFor(collection);
    return chapters.isEmpty ? null : chapters.first;
  }

  void _sourceChanged() => unawaited(_loadCatalog());

  Future<void> _loadCatalog({bool refresh = false}) async {
    final revision = ++_catalogRevision;
    setState(() {
      _catalogLoading = true;
      _message = refresh ? '正在刷新故事目录…' : '正在加载故事目录…';
    });
    try {
      final catalog = await CatalogService.load(refresh: refresh);
      if (!mounted || revision != _catalogRevision) return;
      setState(() {
        final previousStory = _collectionId;
        final previousChapter = _chapterId;
        _catalog = catalog;
        final collections = _collections;
        final story =
            collections.where((item) => item.id == previousStory).firstOrNull ??
            collections.firstOrNull;
        final chapters = story == null
            ? const <StoryChapter>[]
            : _chaptersFor(story);
        _collectionId = story?.id;
        _chapterId =
            (chapters.where((item) => item.id == previousChapter).firstOrNull ??
                    chapters.firstOrNull)
                ?.id;
        _message = null;
      });
    } catch (error) {
      if (mounted && revision == _catalogRevision) {
        setState(() => _message = '故事目录加载失败：$error');
      }
    } finally {
      if (mounted && revision == _catalogRevision) {
        setState(() => _catalogLoading = false);
      }
    }
  }

  void _selectCategory(StoryCategory category) {
    final collections =
        _catalog?.forCategory(category) ?? const <StoryCollection>[];
    setState(() {
      _category = category;
      _catalogSearch = '';
      _catalogSearchController.clear();
      _catalogCharacterFilter = 0;
      _catalogEventTypeFilter = '';
      _catalogAreaFilter = 0;
      _catalogRarityFilter = '';
      _catalogActionFilter = '';
      _catalogGreetByTime = false;
      _collectionId = collections.isEmpty ? null : collections.first.id;
      _chapterId = collections.isEmpty || collections.first.chapters.isEmpty
          ? null
          : collections.first.chapters.first.id;
    });
  }

  Future<void> _downloadChapter() async {
    final chapter = _selectedChapter;
    if (chapter == null) {
      setState(() => _message = '当前目录没有可下载的章节');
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
    setState(() {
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
      if (mounted) setState(() => _message = '已生成并打开：${chapter.title}');
    } catch (error) {
      if (mounted) setState(() => _message = '生成失败：$error');
    } finally {
      if (mounted) {
        setState(() {
          _downloading = false;
          _downloadProgress = null;
        });
      }
    }
  }

  Future<void> _downloadAllChapters() async {
    final collection = _selectedCollection;
    if (collection == null || collection.chapters.isEmpty) {
      setState(() => _message = '当前故事没有可下载章节');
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
      if (mounted) setState(() => _message = '已生成 $generated 个主界面语音剧本');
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
      setState(() {
        _panel = _DownloadPanel.tasks;
        _message = '已加入 $added 个后台下载任务，跳过 $skipped 个已完成章节';
      });
    }
  }

  void _cancelDownload() {
    _downloadToken?.cancel();
    final task = _activeTask;
    if (task != null) unawaited(BackgroundDownloadService.pauseTask(task.id));
    if (mounted) setState(() => _message = '正在取消下载…');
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
    setState(() {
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
          if (mounted) setState(() => _downloadProgress = progress);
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
          setState(() {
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
      if (mounted) setState(() => _message = successMessage);
    } catch (error) {
      if (mounted) {
        setState(
          () => _message = error is DownloadCancelledException
              ? '已暂停下载，可在任务列表中继续'
              : '下载失败：$error',
        );
      }
    } finally {
      await _refreshTasks();
      if (mounted) {
        setState(() {
          _downloading = false;
          _downloadToken = null;
          _activeTask = null;
          _downloadProgress = null;
        });
      }
    }
  }

  Widget _buildCatalogFilters(BuildContext context) {
    final characterIds = _catalogCharacterIds;
    final eventTypes = _catalogEventTypes;
    final areas = _catalogAreas.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final rarities = _catalogRarities;
    final actionFilters = _catalogActionFilters;
    final hasFilters =
        characterIds.isNotEmpty ||
        eventTypes.isNotEmpty ||
        areas.isNotEmpty ||
        rarities.isNotEmpty ||
        actionFilters.isNotEmpty;
    if (!hasFilters) return const SizedBox.shrink();

    final characterValue = characterIds.contains(_catalogCharacterFilter)
        ? _catalogCharacterFilter
        : 0;
    final areaValue = areas.any((entry) => entry.key == _catalogAreaFilter)
        ? _catalogAreaFilter
        : 0;
    final eventTypeValue = eventTypes.contains(_catalogEventTypeFilter)
        ? _catalogEventTypeFilter
        : '';
    final rarityValue = rarities.contains(_catalogRarityFilter)
        ? _catalogRarityFilter
        : '';
    final actionFilterValue = actionFilters.contains(_catalogActionFilter)
        ? _catalogActionFilter
        : '';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('目录筛选', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (characterIds.isNotEmpty)
                SizedBox(
                  width: 210,
                  child: DropdownButtonFormField<int>(
                    initialValue: characterValue,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _category == StoryCategory.character
                          ? '角色名'
                          : '角色',
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: 0,
                        child: Text('全部角色'),
                      ),
                      ...characterIds.map(
                        (id) => DropdownMenuItem<int>(
                          value: id,
                          child: Text(StoryCatalog.characterLabel(id)),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        _setCatalogFilters(character: value ?? 0),
                  ),
                ),
              if (eventTypes.isNotEmpty)
                SizedBox(
                  width: 210,
                  child: DropdownButtonFormField<String>(
                    initialValue: eventTypeValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '活动类型'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('全部活动类型'),
                      ),
                      ...eventTypes.map(
                        (type) => DropdownMenuItem<String>(
                          value: type,
                          child: Text(_eventTypeLabel(type)),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        _setCatalogFilters(eventType: value ?? ''),
                  ),
                ),
              if (areas.isNotEmpty)
                SizedBox(
                  width: 230,
                  child: DropdownButtonFormField<int>(
                    initialValue: areaValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '地点'),
                    items: [
                      const DropdownMenuItem<int>(
                        value: 0,
                        child: Text('全部地点'),
                      ),
                      ...areas.map(
                        (entry) => DropdownMenuItem<int>(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      ),
                    ],
                    onChanged: (value) => _setCatalogFilters(area: value ?? 0),
                  ),
                ),
              if (actionFilters.isNotEmpty)
                SizedBox(
                  width: 230,
                  child: DropdownButtonFormField<String>(
                    initialValue: actionFilterValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '地图类型'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('全部地图对话'),
                      ),
                      ...actionFilters.map(
                        (filter) => DropdownMenuItem<String>(
                          value: filter,
                          child: Text(_actionFilterLabel(filter)),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        _setCatalogFilters(actionFilter: value ?? ''),
                  ),
                ),
              if (rarities.isNotEmpty)
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String>(
                    initialValue: rarityValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '稀有度'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('全部稀有度'),
                      ),
                      ...rarities.map(
                        (rarity) => DropdownMenuItem<String>(
                          value: rarity,
                          child: Text(_rarityLabel(rarity)),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        _setCatalogFilters(rarity: value ?? ''),
                  ),
                ),
              if (_catalogCharacterFilter > 0 ||
                  _catalogEventTypeFilter.isNotEmpty ||
                  _catalogAreaFilter > 0 ||
                  _catalogRarityFilter.isNotEmpty ||
                  _catalogActionFilter.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _setCatalogFilters(
                    character: 0,
                    eventType: '',
                    area: 0,
                    rarity: '',
                    actionFilter: '',
                  ),
                  icon: const Icon(Icons.clear),
                  label: const Text('清除筛选'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _rarityLabel(String value) {
    final match = RegExp(r'rarity_(\d+)').firstMatch(value);
    return match == null ? value : '${match.group(1)} 星';
  }

  String _actionFilterLabel(String value) => switch (value) {
    'initial' => '初始地图对话',
    'upgrade' => '后续年级地图对话',
    'additional' => '追加地图对话',
    _ => value,
  };

  Widget _buildSelectedChapterDetails(
    BuildContext context,
    StoryChapter chapter,
  ) {
    final details = <String>[
      if (chapter.scenarioId.isNotEmpty) '场景 ${chapter.scenarioId}',
      if (chapter.assetName.isNotEmpty) '资源包 ${chapter.assetName}',
      if (chapter.actionSetType.isNotEmpty) '类型 ${chapter.actionSetType}',
      if (chapter.scriptId.isNotEmpty) '脚本 ${chapter.scriptId}',
      if (chapter.isNextGrade) '后续年级',
      if (_category == StoryCategory.area &&
          chapter.isBaseArea &&
          !chapter.isNextGrade)
        '初始地图',
      if (_category == StoryCategory.area && !chapter.isBaseArea) '追加地图',
      if (chapter.releaseConditionId > 0) '解锁条件 ${chapter.releaseConditionId}',
      if (chapter.voiceId.isNotEmpty) '语音 ${chapter.voiceId}',
    ];
    if (details.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        details.join(' · '),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  List<Uri> _artworkUrls(StoryCollection story, {bool trained = false}) => [
    for (final source in [_catalog?.source, ...DownloadSourceService.known])
      ?source?.artworkUri(story, trained: trained),
  ];

  Future<void> _showArtwork(StoryCollection story) async {
    var trained = false;
    await _showWorkspaceSheet<void>(
      context,
      title: story.title,
      children: [
        StatefulBuilder(
          builder: (context, refresh) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (story.hasTrainedArtwork)
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('特训前'),
                      selected: !trained,
                      onSelected: (_) => refresh(() => trained = false),
                    ),
                    ChoiceChip(
                      label: const Text('特训后'),
                      selected: trained,
                      onSelected: (_) => refresh(() => trained = true),
                    ),
                  ],
                ),
              AspectRatio(
                aspectRatio: story.category == StoryCategory.event ? 2.8 : 1.4,
                child: _CachedArtwork(
                  urls: _artworkUrls(story, trained: trained),
                  fit: BoxFit.contain,
                  label: story.title,
                  fallback: const Center(child: Text('暂未载入图片')),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<T?> _pickCatalogItem<T extends Object>(
    String title,
    List<T> items,
    String Function(T) label,
    T? selected, {
    int? Function(T)? groupOf,
    Widget? Function(T)? leading,
  }) => showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      var query = '';
      var selectedGroup = 0;
      final groups = <int>{
        if (groupOf != null)
          for (final item in items) ?groupOf(item),
      };
      String range(int first) =>
          '#$first–#${first + StoryCollection.eventGroupSize - 1}';
      return StatefulBuilder(
        builder: (context, refresh) {
          final rows = <({int? heading, T? item})>[];
          int? previousGroup;
          for (final item in items) {
            final group = groupOf?.call(item);
            if (selectedGroup != 0 && group != selectedGroup) continue;
            if (!label(item).toLowerCase().contains(query)) continue;
            if (selectedGroup == 0 && group != null && group != previousGroup) {
              rows.add((heading: group, item: null));
              previousGroup = group;
            }
            rows.add((heading: null, item: item));
          }
          final media = MediaQuery.of(context);
          return Padding(
            padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
            child: SizedBox(
              height: (media.size.height - media.viewInsets.bottom) * 0.75,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: title,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (value) =>
                          refresh(() => query = value.trim().toLowerCase()),
                    ),
                  ),
                  if (groups.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: _ActivityGroupTabs(
                        labels: {
                          0: '全部',
                          for (final group in groups) group: range(group),
                        },
                        selected: selectedGroup,
                        onSelected: (group) =>
                            refresh(() => selectedGroup = group),
                      ),
                    ),
                  Expanded(
                    child: rows.isEmpty
                        ? const Center(child: Text('没有匹配的项目'))
                        : ListView.builder(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            key: ValueKey((query, selectedGroup)),
                            itemCount: rows.length,
                            itemBuilder: (context, index) {
                              final row = rows[index];
                              if (row.heading case final heading?) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    4,
                                  ),
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      range(heading),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                );
                              }
                              final item = row.item!;
                              return ListTile(
                                leading: leading?.call(item),
                                title: Text(label(item)),
                                selected: identical(item, selected),
                                trailing: identical(item, selected)
                                    ? const Icon(Icons.check)
                                    : null,
                                onTap: () => Navigator.pop(context, item),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  Widget _eventBanner(List<Uri> urls) => SizedBox(
    width: 104,
    height: 48,
    child: _CachedArtwork(
      urls: urls,
      fit: BoxFit.contain,
      cacheWidth: 320,
      fallback: const Center(child: Icon(Icons.image_outlined, size: 20)),
    ),
  );

  Widget _buildCatalogCard(BuildContext context) {
    final catalog = _catalog;
    final collections = _collections;
    final story = _selectedCollection;
    final chapter = _selectedChapter;
    final chapters = story == null
        ? const <StoryChapter>[]
        : _chaptersFor(story);
    final visibleChapters = chapters.length <= 4
        ? chapters
        : chapter != null && chapters.indexOf(chapter) >= 4
        ? [...chapters.take(3), chapter]
        : chapters.take(4).toList();
    final artwork = story == null ? const <Uri>[] : _artworkUrls(story);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cover = theme.brightness == Brightness.dark
        ? const Color(0xff302b4d)
        : const Color(0xffeee9fa);
    final coverInk = theme.brightness == Brightness.dark
        ? const Color(0xfff0e9ff)
        : const Color(0xff30254c);
    final canFilter =
        _catalogCharacterIds.isNotEmpty ||
        _catalogEventTypes.isNotEmpty ||
        _catalogAreas.isNotEmpty ||
        _catalogRarities.isNotEmpty ||
        _catalogActionFilters.isNotEmpty;
    final hasFilters =
        _catalogCharacterFilter > 0 ||
        _catalogEventTypeFilter.isNotEmpty ||
        _catalogAreaFilter > 0 ||
        _catalogRarityFilter.isNotEmpty ||
        _catalogActionFilter.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (catalog == null && !_catalogLoading)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 22, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('目录暂不可用', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text('检查连接后可以重新载入。'),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _loadCatalog(refresh: true),
                  icon: const Icon(Icons.refresh),
                  label: const Text('重新载入'),
                ),
              ],
            ),
          ),
        if (catalog != null) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final category in storyDirectoryCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: _CatalogCategoryButton(
                      category: category,
                      selected: _category == category,
                      onPressed: () {
                        if (category == _category) return;
                        setState(() => _filtersExpanded = false);
                        _selectCategory(category);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _catalogSearchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() {
                    _catalogSearch = value;
                    _resetCatalogSelection();
                  }),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, size: 21),
                    hintText: '搜索故事或章节',
                    labelText: null,
                    border: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: _catalogSearch.isEmpty
                        ? null
                        : IconButton(
                            tooltip: '清除搜索',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _catalogSearchController.clear();
                              setState(() {
                                _catalogSearch = '';
                                _resetCatalogSelection();
                              });
                            },
                          ),
                  ),
                ),
              ),
              if (canFilter) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: _filtersExpanded ? '收起筛选' : '目录筛选',
                  isSelected: _filtersExpanded || hasFilters,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    backgroundColor: (_filtersExpanded || hasFilters)
                        ? colors.primaryContainer
                        : colors.surfaceContainerLow,
                  ),
                  onPressed: () =>
                      setState(() => _filtersExpanded = !_filtersExpanded),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ],
          ),
          if (_filtersExpanded && canFilter) _buildCatalogFilters(context),
          const SizedBox(height: 18),
          if (collections.isEmpty)
            const ListTile(title: Text('没有匹配的故事'))
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (story != null &&
                      story.category != StoryCategory.event &&
                      artwork.isNotEmpty)
                    InkWell(
                      onTap: () => _showArtwork(story),
                      child: Semantics(
                        button: true,
                        label: '预览故事图片',
                        child: AspectRatio(
                          aspectRatio: story.category == StoryCategory.event
                              ? 2.8
                              : 2.2,
                          child: _CachedArtwork(
                            urls: artwork,
                            cacheWidth: 960,
                            fallback: ColoredBox(
                              color: cover,
                              child: Icon(
                                Icons.auto_stories_outlined,
                                color: coverInk,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Material(
                    color: cover,
                    child: InkWell(
                      onTap: () async {
                        final chosen = await _pickCatalogItem<StoryCollection>(
                          _category == StoryCategory.event ? '搜索活动' : '搜索故事',
                          collections,
                          (item) => item.title,
                          story,
                          groupOf: _category == StoryCategory.event
                              ? (event) => event.eventGroupStart
                              : null,
                          leading: _category == StoryCategory.event
                              ? (event) => _eventBanner(_artworkUrls(event))
                              : null,
                        );
                        if (!mounted || chosen == null || _catalog != catalog) {
                          return;
                        }
                        setState(() {
                          _collectionId = chosen.id;
                          _chapterId = _chaptersFor(chosen).firstOrNull?.id;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
                        child: Row(
                          children: [
                            if (story != null &&
                                story.category == StoryCategory.event &&
                                artwork.isNotEmpty) ...[
                              InkWell(
                                onTap: () => _showArtwork(story),
                                child: Semantics(
                                  button: true,
                                  label: '放大活动横幅',
                                  child: _eventBanner(artwork),
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    story?.title ?? '选择故事',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: coverInk,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (story != null)
                                    Text(
                                      '${chapters.length} 个章节',
                                      style: TextStyle(color: coverInk),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Tooltip(
                              message: '选择故事',
                              child: Icon(Icons.expand_more, color: coverInk),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('章节', style: theme.textTheme.titleSmall),
                        ),
                        if (chapters.length > visibleChapters.length)
                          TextButton(
                            onPressed: () async {
                              final chosen =
                                  await _pickCatalogItem<StoryChapter>(
                                    '搜索章节',
                                    chapters,
                                    (item) => item.title,
                                    chapter,
                                  );
                              if (!mounted ||
                                  chosen == null ||
                                  _selectedCollection != story) {
                                return;
                              }
                              setState(() => _chapterId = chosen.id);
                            },
                            child: const Text('查看全部'),
                          ),
                      ],
                    ),
                  ),
                  if (chapters.isEmpty) const ListTile(title: Text('暂无章节')),
                  for (final item in visibleChapters)
                    ListTile(
                      minTileHeight: 48,
                      title: Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      selected: item.id == chapter?.id,
                      selectedTileColor: colors.surfaceContainer,
                      leading: Icon(
                        item.id == chapter?.id
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 19,
                      ),
                      trailing: item.id == chapter?.id
                          ? IconButton(
                              tooltip: '章节信息',
                              icon: const Icon(Icons.info_outline, size: 20),
                              onPressed: () => _showWorkspaceSheet<void>(
                                context,
                                title: item.title,
                                children: [
                                  _buildSelectedChapterDetails(context, item),
                                ],
                              ),
                            )
                          : null,
                      onTap: () => setState(() => _chapterId = item.id),
                    ),
                  if (chapters.length > 1)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: TextButton.icon(
                          onPressed: _downloading ? null : _downloadAllChapters,
                          icon: const Icon(Icons.playlist_add),
                          label: const Text('下载全部章节'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Future<void> _resumeTask(DownloadTaskRecord task) async {
    await _runTask(task, successMessage: '已完成下载：${task.fileName}');
  }

  Future<void> _removeTask(DownloadTaskRecord task) async {
    if (_activeTask?.id == task.id) {
      if (mounted) setState(() => _message = '当前下载请先暂停，再移除任务');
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
              ? '将取消“${task.title.isEmpty ? task.fileName : task.title}”的后台任务，并移除任务记录。'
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
    if (mounted) setState(() => _message = '已移除下载任务记录');
  }

  Future<void> _clearCompletedTasks() async {
    final count = await DownloadTaskService.removeCompleted();
    await _refreshTasks();
    if (mounted) {
      setState(
        () => _message = count == 0 ? '没有已完成的任务记录' : '已清理 $count 条已完成任务记录',
      );
    }
  }

  String _taskStatusLabel(DownloadTaskStatus status) => switch (status) {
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
      final script = ScriptDocument.fromJsonText(downloaded.name, content);
      await widget.onScriptDownloaded(script);
      if (mounted) setState(() => _message = '已打开 ${downloaded.name}');
    } catch (error) {
      if (mounted) setState(() => _message = '该文件不是可识别的剧本 JSON：$error');
    }
  }

  Future<void> _deleteDownloaded(DownloadedFile downloaded) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除下载文件？'),
        content: Text('将从应用下载目录删除“${downloaded.name}”，不会影响本地翻译项目。'),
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
      if (mounted) setState(() => _message = '已删除 ${downloaded.name}');
    } catch (error) {
      if (mounted) setState(() => _message = '删除文件失败：$error');
    }
  }

  Future<void> _showDownloadedFileActions(DownloadedFile file) {
    final name = file.name.toLowerCase();
    return _showWorkspaceActions(
      context,
      title: file.name,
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

  Widget _buildDownloadHeader(BuildContext context, int activeCount) {
    final theme = Theme.of(context);
    const header = Color(0xff25213b);
    const headerText = Color(0xfff9f5ff);
    const secondaryText = Color(0xffd1c9e6);
    const indicator = Color(0xffd9c2ff);
    final source = _catalog?.source.name;
    return Material(
      color: header,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '下载',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: headerText,
                        ),
                      ),
                      if (_panel == _DownloadPanel.catalog && source != null)
                        Text(
                          source,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: secondaryText,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_panel == _DownloadPanel.catalog)
                  IconButton(
                    tooltip: '刷新目录',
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
    final keyboardOpen = widget.keyboardOpen;
    final activeCount = _tasks
        .where(
          (task) =>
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
          child: ListView(
            key: PageStorageKey(_panel),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
            children: switch (_panel) {
              _DownloadPanel.catalog => [_buildCatalogCard(context)],
              _DownloadPanel.tasks => _buildDownloadTasks(),
              _DownloadPanel.files => _buildDownloadedFiles(),
            },
          ),
        ),
        if (!keyboardOpen &&
            (_downloading ||
                (_panel == _DownloadPanel.catalog && _selectedChapter != null)))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _downloading
                    ? (_downloadToken == null ? null : _cancelDownload)
                    : _downloadChapter,
                icon: Icon(
                  _downloading ? Icons.pause : Icons.download_outlined,
                ),
                label: Text(_downloading ? '暂停下载' : '下载并打开章节'),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildDownloadTasks() => [
    if (_tasks.isEmpty)
      const ListTile(
        leading: Icon(Icons.downloading_outlined),
        title: Text('暂无下载任务'),
        subtitle: Text('在故事目录选择要下载的章节'),
      )
    else ...[
      Row(
        children: [
          Expanded(
            child: Text('下载任务', style: Theme.of(context).textTheme.titleMedium),
          ),
          if (_tasks.any((task) => task.status == DownloadTaskStatus.completed))
            TextButton(
              onPressed: _clearCompletedTasks,
              child: const Text('清理已完成'),
            ),
        ],
      ),
      const SizedBox(height: 8),
      ..._tasks.map(
        (task) => Card(
          child: ListTile(
            leading: Icon(
              task.status == DownloadTaskStatus.completed
                  ? Icons.check_circle_outline
                  : Icons.downloading_outlined,
            ),
            title: Text(task.title.isEmpty ? task.fileName : task.title),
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
                    tooltip: '继续下载',
                    onPressed: _downloading ? null : () => _resumeTask(task),
                    icon: const Icon(Icons.play_arrow_outlined),
                  ),
                if (_activeTask?.id != task.id)
                  IconButton(
                    tooltip: '移除任务记录',
                    onPressed: _downloading ? null : () => _removeTask(task),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  ];

  List<Widget> _buildDownloadedFiles() => [
    if (_files.isEmpty)
      const ListTile(leading: Icon(Icons.folder_open), title: Text('暂无已下载文件')),
    for (final file in _files)
      Card(
        child: ListTile(
          leading: const Icon(Icons.insert_drive_file_outlined),
          title: Text(file.name, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: IconButton(
            tooltip: '文件操作',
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

const _textScaleOptions = <double>[0.85, 1.0, 1.15, 1.3];

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.textScale,
    required this.onTextScaleChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final double textScale;
  final ValueChanged<double> onTextScaleChanged;

  Future<void> _clearCaches(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清理下载缓存？'),
        content: const Text('会删除已下载剧本和故事目录缓存，不会删除当前项目。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清理'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DownloadTaskService.cancelAllAndClear();
    await FileService.clearCaches();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('下载和目录缓存已清理')));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
    children: [
      Text('设置', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 18),
      Text('显示', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('界面主题'),
              subtitle: Text(_themeModeLabel(themeMode)),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<ThemeMode>(
                  value: themeMode,
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('跟随系统'),
                    ),
                    DropdownMenuItem(value: ThemeMode.light, child: Text('浅色')),
                    DropdownMenuItem(value: ThemeMode.dark, child: Text('深色')),
                  ],
                  onChanged: (mode) {
                    if (mode != null) onThemeModeChanged(mode);
                  },
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.format_size),
              title: const Text('文字大小'),
              subtitle: Text('${_textScaleLabel(textScale)} · 与系统字体大小叠加生效'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<double>(
                  value: _nearestTextScale(textScale),
                  items: [
                    for (final scale in _textScaleOptions)
                      DropdownMenuItem(
                        value: scale,
                        child: Text(_textScaleLabel(scale)),
                      ),
                  ],
                  onChanged: (scale) {
                    if (scale != null) onTextScaleChanged(scale);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Text('内容与存储', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            const _DataSourceSettingCard(),
            const Divider(height: 1),
            const _MediaCacheSetting(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.folder_delete_outlined),
              title: const Text('清理已下载剧本'),
              subtitle: const Text('同时清理故事目录和下载任务'),
              onTap: () => _clearCaches(context),
            ),
          ],
        ),
      ),
    ],
  );

  String _themeModeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => '当前跟随系统设置',
    ThemeMode.light => '当前使用浅色主题',
    ThemeMode.dark => '当前使用深色主题',
  };
}

double _nearestTextScale(double value) => _textScaleOptions.reduce(
  (a, b) => (a - value).abs() <= (b - value).abs() ? a : b,
);

String _textScaleLabel(double scale) => switch (scale) {
  0.85 => '较小',
  1.15 => '较大',
  1.3 => '特大',
  _ => '标准',
};

class _DataSourceSettingCard extends StatefulWidget {
  const _DataSourceSettingCard();

  @override
  State<_DataSourceSettingCard> createState() => _DataSourceSettingCardState();
}

class _DataSourceSettingCardState extends State<_DataSourceSettingCard> {
  String _name = StoryDataSource.automatic;

  @override
  void initState() {
    super.initState();
    _loadSource();
  }

  Future<void> _loadSource() async {
    final name = await SettingsService.loadDataSourceName();
    if (mounted) setState(() => _name = name ?? StoryDataSource.automatic);
  }

  Future<void> _chooseSource() async {
    final selected = await _showWorkspaceSheet<String>(
      context,
      title: '故事数据源',
      children: [
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.speed_outlined),
            selected: _name == StoryDataSource.automatic,
            title: const Text('自动'),
            subtitle: const Text('发现、测速并按可用性切换来源'),
            onTap: () => Navigator.pop(context, StoryDataSource.automatic),
          ),
        ),
        FutureBuilder<List<StoryDataSource>>(
          future: DownloadSourceService.available(),
          builder: (context, snapshot) => Column(
            children: [
              if (snapshot.connectionState != ConnectionState.done)
                const LinearProgressIndicator(),
              for (final source in snapshot.data ?? StoryDataSource.presets)
                ListTile(
                  leading: const Icon(Icons.dns_outlined),
                  selected: source.name == _name,
                  title: Text(source.name),
                  onTap: () => Navigator.pop(context, source.name),
                ),
            ],
          ),
        ),
      ],
    );
    if (selected == null || selected == _name) return;
    await SettingsService.saveDataSourceName(selected);
    if (mounted) setState(() => _name = selected);
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.cloud_outlined),
    title: const Text('故事数据源'),
    subtitle: Text(_name),
    trailing: const Icon(Icons.chevron_right),
    onTap: _chooseSource,
  );
}

class _MediaCacheSetting extends StatefulWidget {
  const _MediaCacheSetting();

  @override
  State<_MediaCacheSetting> createState() => _MediaCacheSettingState();
}

class _MediaCacheSettingState extends State<_MediaCacheSetting> {
  int _limit = MediaStore.defaultLimitMiB;
  int? _bytes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      final limit = await SettingsService.loadMediaLimitMiB();
      final bytes = await MediaStore.cache.sizeBytes();
      if (mounted) {
        setState(() {
          _limit = limit;
          _bytes = bytes;
        });
      }
    } catch (_) {
      // Storage can be unavailable while the app is starting.
    }
  }

  Future<void> _manage() async {
    final action = await _showWorkspaceSheet<int>(
      context,
      title: '图片和语音缓存',
      children: [
        const ListTile(
          title: Text('按最近使用自动清理'),
          subtitle: Text('达到上限时先清除最久未使用的资源。正在试听的文件会保留到停止播放。'),
        ),
        for (final limit in MediaStore.limitsMiB)
          Builder(
            builder: (context) => ListTile(
              title: Text('$limit MiB'),
              selected: _limit == limit,
              trailing: _limit == limit ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, limit),
            ),
          ),
        const Divider(),
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('立即清理图片和语音'),
            onTap: () => Navigator.pop(context, 0),
          ),
        ),
      ],
    );
    if (action == null || !mounted) return;
    setState(() => _busy = true);
    try {
      if (action == 0) {
        await VoicePlaybackService.stop();
        await MediaStore.cache.trim(clear: true);
      } else {
        await SettingsService.saveMediaLimitMiB(action);
      }
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('无法管理媒体缓存：$error')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final used = _bytes == null
        ? '正在读取'
        : '${(_bytes! / MediaStore.mib).toStringAsFixed(1)} MiB';
    return ListTile(
      leading: const Icon(Icons.storage_outlined),
      title: const Text('图片和语音缓存'),
      subtitle: Text('$used / $_limit MiB'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _busy ? null : _manage,
    );
  }
}
