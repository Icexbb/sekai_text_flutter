import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'models.dart';
import 'services.dart';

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
    const primary = Color(0xff6750a4);
    return MaterialApp(
      title: 'Sekai Text',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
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
    final pages = [
      HomePage(
        key: ValueKey(_homeRevision),
        script: _script,
        refreshToken: _homeRevision,
        onOpenEditor: () => setState(() => _selectedIndex = 2),
        onOpenProject: _openProject,
        onDeleteProject: _deleteProject,
        onImportProject: _importProject,
        onExportProject: _exportProject,
        onShareProject: _shareProject,
      ),
      DownloadPage(
        onScriptDownloaded: _setScript,
        onDownloadedTranslation: _applyDownloadedTranslation,
      ),
      EditorPage(
        script: _script,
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
      body: SafeArea(child: pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.download_outlined),
            selectedIcon: Icon(Icons.download),
            label: '下载',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: '编辑',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '设置',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    required this.script,
    required this.refreshToken,
    required this.onOpenEditor,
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
    final hasScript = script != null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Text(
          'Sekai Text',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Project Sekai 剧本翻译与校对工具',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: onImportProject,
            icon: const Icon(Icons.file_upload_outlined),
            label: const Text('导入项目快照'),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  child: Icon(
                    Icons.menu_book,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasScript ? script!.name : '还没有打开剧本',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasScript
                            ? '${script!.lines.length} 个事件，可进入编辑'
                            : '从 JSON 剧本文件开始翻译',
                      ),
                    ],
                  ),
                ),
                if (hasScript)
                  IconButton(
                    onPressed: onOpenEditor,
                    icon: const Icon(Icons.arrow_forward),
                  ),
              ],
            ),
          ),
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
        const SizedBox(height: 16),
        const _FeatureCard(
          icon: Icons.cloud_download_outlined,
          title: '下载剧本',
          body: '从 Sekai Best、Haruki NEO 或自定义地址下载剧本。',
        ),
        const _FeatureCard(
          icon: Icons.translate,
          title: '翻译编辑',
          body: '逐行查看原文、填写译文，并保留角色与场景顺序。',
        ),
        const _FeatureCard(
          icon: Icons.compare_outlined,
          title: '校对对比',
          body: '加载另一份译文，快速定位新增、缺失和内容差异。',
        ),
        const SizedBox(height: 14),
        Text('兼容格式', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Text(
          '剧本：SekaiTools 导出的 GameScript JSON\n翻译：角色：译文；场景行直接写文本；分行使用 \\N。',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  String _formatProjectDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year}/${local.month.toString().padLeft(2, '0')}/${local.day.toString().padLeft(2, '0')}';
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(body),
    ),
  );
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
  agreement('合意');

  const _EditorMode(this.label);

  final String label;
}

class EditorPage extends StatefulWidget {
  const EditorPage({
    required this.script,
    required this.onScriptChanged,
    this.onEdited,
    this.initialScrollOffset = 0,
    this.onScrollChanged,
    super.key,
  });

  final ScriptDocument? script;
  final Future<void> Function(ScriptDocument) onScriptChanged;
  final ValueChanged<ScriptDocument>? onEdited;
  final double initialScrollOffset;
  final ValueChanged<double>? onScrollChanged;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _lineKeys = <int, GlobalKey>{};
  _EditorMode _editorMode = _EditorMode.translate;
  String _search = '';
  bool _onlyDiff = false;
  bool _onlyProblems = false;
  bool _onlyUntranslated = false;
  bool _sceneOnly = false;
  String? _speakerFilter;
  int? _focusedSourceIndex;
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
      _searchController.clear();
      _search = '';
      _onlyDiff = false;
      _onlyProblems = false;
      _onlyUntranslated = false;
      _sceneOnly = false;
      _speakerFilter = null;
      _editorMode = _EditorMode.translate;
      _history.clear();
      _lineKeys.clear();
      _focusedSourceIndex = null;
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
    _lineKeys.clear();
    widget.onEdited?.call(script);
    setState(() => _message = '已撤销上一步编辑');
  }

  void _redo() {
    final script = widget.script;
    final snapshot = script == null ? null : _history.redo(script);
    if (script == null || snapshot == null) return;
    script.restoreFrom(snapshot);
    _lineKeys.clear();
    widget.onEdited?.call(script);
    setState(() => _message = '已重做上一步编辑');
  }

  @override
  void dispose() {
    _searchController.dispose();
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
      _recordHistory();
      final report = TranslationDocument.applyTo(
        script,
        picked.content,
        asReference: reference,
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

  Future<void> _export({bool saveLineBreakMarkers = true}) async {
    final script = widget.script;
    if (script == null) {
      setState(() => _message = '请先加载剧本 JSON');
      return;
    }
    final path = await FileService.saveTextFile(
      fileName: '${script.name.replaceAll(RegExp(r'\.json$'), '')}_zh.txt',
      content: TranslationDocument.export(
        script,
        saveLineBreakMarkers: saveLineBreakMarkers,
      ),
    );
    if (mounted) setState(() => _message = path == null ? '已取消导出' : '已导出翻译文件');
  }

  Future<void> _share() async {
    final script = widget.script;
    if (script == null) {
      setState(() => _message = '请先加载剧本 JSON');
      return;
    }
    try {
      await FileService.shareTextFile(
        fileName: '${script.name.replaceAll(RegExp(r'\.json$'), '')}_zh.txt',
        content: TranslationDocument.export(script),
      );
      if (mounted) setState(() => _message = '已打开系统分享面板');
    } catch (error) {
      if (mounted) setState(() => _message = '分享失败：$error');
    }
  }

  Future<void> _playVoice(String voiceId) async {
    try {
      await VoicePlaybackService.toggle(voiceId);
      if (mounted) {
        setState(
          () => _message = VoicePlaybackService.currentVoiceId == voiceId
              ? '正在播放语音：$voiceId'
              : '已暂停语音：$voiceId',
        );
      }
    } catch (error) {
      if (mounted) setState(() => _message = '语音加载失败：$error');
    }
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
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('检查结果（${issues.length} 行）'),
        content: SizedBox(
          width: 520,
          height: MediaQuery.sizeOf(context).height * 0.58,
          child: issues.isEmpty
              ? const Center(child: Text('没有发现问题'))
              : ListView.builder(
                  itemCount: issues.length,
                  itemBuilder: (context, index) {
                    final entry = issues[index];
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

  void _nextProblem() {
    final script = widget.script;
    if (script == null) return;
    final problems = script.lines.where((line) {
      return !validateLine(line).isValid || _needsReview(line);
    }).toList();
    if (problems.isEmpty) {
      setState(() => _message = '当前没有待处理问题');
      return;
    }
    final current = _focusedSourceIndex == null
        ? -1
        : problems.indexWhere(
            (line) => line.sourceIndex == _focusedSourceIndex,
          );
    final target = problems[(current + 1) % problems.length];
    setState(() => _focusedSourceIndex = target.sourceIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _lineKeys[target.sourceIndex]?.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          alignment: 0.18,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  void _jumpToSearchMatch(int direction) {
    final script = widget.script;
    if (script == null) return;
    if (_search.trim().isEmpty) {
      setState(() => _message = '请先输入搜索内容');
      return;
    }
    final matches = _visibleLines(script);
    if (matches.isEmpty) {
      setState(() => _message = '没有找到匹配的行');
      return;
    }
    final current = _focusedSourceIndex == null
        ? -1
        : matches.indexWhere((line) => line.sourceIndex == _focusedSourceIndex);
    final start = current < 0
        ? (direction > 0 ? 0 : matches.length - 1)
        : (current + direction + matches.length) % matches.length;
    final target = matches[start];
    setState(() => _focusedSourceIndex = target.sourceIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _lineKeys[target.sourceIndex]?.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          alignment: 0.18,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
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
    _lineKeys.clear();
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
    _lineKeys.clear();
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
    _lineKeys.clear();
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
    _lineKeys.clear();
    _focusedSourceIndex = line.sourceIndex;
    widget.onEdited?.call(script);
    setState(() => _message = offset < 0 ? '已上移当前事件' : '已下移当前事件');
  }

  void _reorderLine(int oldIndex, int newIndex, List<StoryLine> visible) {
    final script = widget.script;
    if (script == null || oldIndex == newIndex) return;
    final line = visible[oldIndex];
    final from = script.lines.indexOf(line);
    _recordHistory();
    if (!script.moveLineTo(from, newIndex)) return;
    _lineKeys.clear();
    _focusedSourceIndex = line.sourceIndex;
    widget.onEdited?.call(script);
    setState(() => _message = '已拖拽调整事件顺序，当前行需要重新校对');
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
            _lineKeys.clear();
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
    final canDrag =
        _editorMode == _EditorMode.translate &&
        _search.trim().isEmpty &&
        !_onlyDiff &&
        !_onlyProblems &&
        !_onlyUntranslated &&
        !_sceneOnly &&
        _speakerFilter == null;
    Widget buildLine(BuildContext context, int index) {
      final line = visible[index];
      final key = _lineKeys.putIfAbsent(line.sourceIndex, GlobalKey.new);
      return KeyedSubtree(
        key: key,
        child: _EditorLineCard(
          key: ValueKey('${script?.name}-${line.sourceIndex}'),
          line: line,
          character:
              _characterDirectory?.findBySpeaker(line.speaker) ??
              _characterDirectory?.findByCharacter2dId(line.character2dId),
          isFocused: line.sourceIndex == _focusedSourceIndex,
          onInsertLine: () => _insertLineAfter(line),
          onRemoveLine: () => _removeLine(line),
          onMergeLine: () => _mergeLine(line),
          onMoveUp: () => _moveLine(line, -1),
          onMoveDown: () => _moveLine(line, 1),
          onPlayVoice: _playVoice,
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
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '翻译编辑',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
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
                onPressed: _busy ? null : _pickScript,
                tooltip: '打开剧本',
                icon: const Icon(Icons.folder_open),
              ),
              PopupMenuButton<String>(
                tooltip: '导出',
                enabled: !_busy,
                onSelected: (value) =>
                    _export(saveLineBreakMarkers: value == 'markers'),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'markers', child: Text('导出（保留 \\N）')),
                  PopupMenuItem(value: 'expanded', child: Text('导出（不保存 \\N）')),
                ],
                icon: const Icon(Icons.file_download_outlined),
              ),
              IconButton(
                onPressed: _busy ? null : _share,
                tooltip: '分享',
                icon: const Icon(Icons.share_outlined),
              ),
              IconButton(
                onPressed: _busy ? null : _exportIssueReport,
                tooltip: '导出问题报告',
                icon: const Icon(Icons.rule_folder_outlined),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _pickScript,
                icon: const Icon(Icons.description_outlined),
                label: const Text('导入剧本'),
              ),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _pickTranslation(reference: false),
                icon: const Icon(Icons.translate),
                label: const Text('导入译文'),
              ),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _pickTranslation(reference: true),
                icon: const Icon(Icons.compare_arrows),
                label: const Text('导入校对文件'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _showReplaceDialog,
                icon: const Icon(Icons.find_replace),
                label: const Text('批量替换译文'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _clearTranslations,
                icon: const Icon(Icons.clear_all),
                label: const Text('清空译文'),
              ),
              if (script != null &&
                  (script.lines.any(
                        (line) =>
                            line.reference.isNotEmpty ||
                            line.referenceSpeaker.isNotEmpty,
                      ) ||
                      script.referenceExtras.isNotEmpty))
                OutlinedButton.icon(
                  onPressed: _busy ? null : _clearReference,
                  icon: const Icon(Icons.clear_outlined),
                  label: const Text('清除校对参考'),
                ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _fillSourceTranslations,
                icon: const Icon(Icons.language),
                label: const Text('填充原文'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _normalizeTranslations,
                icon: const Icon(Icons.auto_fix_high_outlined),
                label: const Text('规范标点'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _showIssues,
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('检查问题'),
              ),
            ],
          ),
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _message!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        if (script == null)
          Expanded(child: _EmptyEditor(onOpen: _pickScript))
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '共 ${script.lines.length} 行 · 已翻译 $translatedCount 行 · 已确认 $proofreadCount 行 · 问题 $issueCount 条',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          if (script.referenceExtras.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: Text('校对文件多出 ${script.referenceExtras.length} 行'),
                  subtitle: Text(script.referenceExtras.take(2).join('\n')),
                ),
              ),
            ),
          if (script.translationExtras.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.info_outline),
                  title: Text('当前译文多出 ${script.translationExtras.length} 行'),
                  subtitle: Text(script.translationExtras.take(2).join('\n')),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _search = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: '搜索角色或文本',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('只看待处理差异'),
                  selected: _onlyDiff,
                  onSelected: (value) => setState(() => _onlyDiff = value),
                ),
                FilterChip(
                  label: const Text('只看问题'),
                  selected: _onlyProblems,
                  onSelected: (value) => setState(() => _onlyProblems = value),
                ),
                FilterChip(
                  label: const Text('只看未翻译'),
                  selected: _onlyUntranslated,
                  onSelected: (value) =>
                      setState(() => _onlyUntranslated = value),
                ),
                FilterChip(
                  label: const Text('只看场景'),
                  selected: _sceneOnly,
                  onSelected: (value) => setState(() => _sceneOnly = value),
                ),
                PopupMenuButton<String>(
                  tooltip: '按角色筛选',
                  onSelected: (value) => setState(
                    () => _speakerFilter = value == '__all__' ? null : value,
                  ),
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: '__all__',
                      child: Text('全部角色'),
                    ),
                    ..._speakers(script).map(
                      (speaker) => PopupMenuItem<String>(
                        value: speaker,
                        child: Text(speaker),
                      ),
                    ),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.person_outline, size: 18),
                    label: Text(_speakerFilter ?? '全部角色'),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _jumpToSearchMatch(-1),
                  icon: const Icon(Icons.keyboard_arrow_up),
                  label: const Text('上一个匹配'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _jumpToSearchMatch(1),
                  icon: const Icon(Icons.keyboard_arrow_down),
                  label: const Text('下一个匹配'),
                ),
                OutlinedButton.icon(
                  onPressed: _nextProblem,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('下一条问题'),
                ),
                if (script.lines.any((line) => line.reference.isNotEmpty))
                  OutlinedButton.icon(
                    onPressed: _confirmAllReference,
                    icon: const Icon(Icons.done_all),
                    label: const Text('全部确认'),
                  ),
                OutlinedButton.icon(
                  onPressed: () => _showSpeakerStats(script),
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('角色统计'),
                ),
                OutlinedButton.icon(
                  onPressed: script.lines.length < 2
                      ? null
                      : () => _showBatchReorder(script),
                  icon: const Icon(Icons.reorder),
                  label: const Text('批量重排'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('工作模式'),
                  for (final mode in _EditorMode.values)
                    ChoiceChip(
                      label: Text(mode.label),
                      selected: _editorMode == mode,
                      onSelected: (_) => setState(() => _editorMode = mode),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('没有匹配的行'))
                : canDrag
                ? ReorderableListView.builder(
                    buildDefaultDragHandles: true,
                    scrollController: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: visible.length,
                    onReorderItem: (oldIndex, newIndex) =>
                        _reorderLine(oldIndex, newIndex, visible),
                    itemBuilder: buildLine,
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: visible.length,
                    itemBuilder: buildLine,
                  ),
          ),
        ],
      ],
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

class _CharacterAvatar extends StatelessWidget {
  const _CharacterAvatar({
    required this.character,
    required this.fallbackText,
    required this.backgroundColor,
    required this.foregroundColor,
    this.radius = 16,
  });

  final CharacterProfile? character;
  final String fallbackText;
  final Color backgroundColor;
  final Color foregroundColor;
  final double radius;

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
                child: Image.network(
                  uri.toString(),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => fallback,
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : fallback,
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
    required this.isFocused,
    required this.onInsertLine,
    required this.onRemoveLine,
    required this.onMergeLine,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onPlayVoice,
    required this.onEditStart,
    required this.onSpeakerChanged,
    super.key,
  });

  final StoryLine line;
  final CharacterProfile? character;
  final VoidCallback onChanged;
  final bool isFocused;
  final VoidCallback onInsertLine;
  final VoidCallback onRemoveLine;
  final VoidCallback onMergeLine;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final ValueChanged<String> onPlayVoice;
  final VoidCallback onEditStart;
  final ValueChanged<String> onSpeakerChanged;

  @override
  State<_EditorLineCard> createState() => _EditorLineCardState();
}

class _EditorLineCardState extends State<_EditorLineCard> {
  late final TextEditingController _speakerController;
  final _translationControllers = <TextEditingController>[];

  @override
  void initState() {
    super.initState();
    _speakerController = TextEditingController(
      text: widget.line.speakerTranslation,
    );
  }

  @override
  void didUpdateWidget(covariant _EditorLineCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.line.speakerTranslation;
    if (value != _speakerController.text) {
      _speakerController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  void dispose() {
    _speakerController.dispose();
    for (final controller in _translationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _syncTranslationControllers(List<String> parts) {
    while (_translationControllers.length < parts.length) {
      final index = _translationControllers.length;
      _translationControllers.add(TextEditingController(text: parts[index]));
    }
    for (var index = 0; index < parts.length; index++) {
      final controller = _translationControllers[index];
      if (controller.text == parts[index]) continue;
      controller.value = TextEditingValue(
        text: parts[index],
        selection: TextSelection.collapsed(offset: parts[index].length),
      );
    }
    while (_translationControllers.length > parts.length) {
      _translationControllers.removeLast().dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.line;
    final character = widget.character;
    final onChanged = widget.onChanged;
    final isFocused = widget.isFocused;
    final onInsertLine = widget.onInsertLine;
    final onRemoveLine = widget.onRemoveLine;
    final onMergeLine = widget.onMergeLine;
    final onMoveUp = widget.onMoveUp;
    final onMoveDown = widget.onMoveDown;
    final onPlayVoice = widget.onPlayVoice;
    final onEditStart = widget.onEditStart;
    final onSpeakerChanged = widget.onSpeakerChanged;
    final check = validateLine(line);
    final isDifferent = line.hasReferenceDifference;
    final colorScheme = Theme.of(context).colorScheme;
    final background = line.mismatch
        ? colorScheme.errorContainer
        : isDifferent
        ? colorScheme.tertiaryContainer
        : colorScheme.surfaceContainerHighest;
    final sourceParts = line.sourceParts;
    final translationParts = line.translationParts;
    final partCount = sourceParts.length > translationParts.length
        ? sourceParts.length
        : translationParts.length;
    _syncTranslationControllers(translationParts);

    void updateParts(List<String> parts) {
      line.setTranslationParts(parts);
      onChanged();
    }

    final avatarColors = _characterAvatarColors(context, character);
    final avatarText =
        character?.avatarLabel ??
        (line.speaker.trim().isEmpty
            ? '?'
            : line.speaker.trim().substring(0, 1));

    return Card(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isFocused
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Tooltip(
                  message: character == null
                      ? line.speaker
                      : '${character.displayName} · ${character.unitLabel} · ${character.assetName}',
                  child: _CharacterAvatar(
                    character: character,
                    fallbackText: avatarText,
                    backgroundColor: avatarColors.background,
                    foregroundColor: avatarColors.foreground,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${line.sourceIndex + 1} · ${line.label}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                if (line.inserted)
                  const Chip(
                    avatar: Icon(Icons.add, size: 16),
                    label: Text('新增'),
                  ),
                PopupMenuButton<String>(
                  tooltip: '事件操作',
                  onSelected: (value) {
                    if (value == 'insert') onInsertLine();
                    if (value == 'merge') onMergeLine();
                    if (value == 'remove') onRemoveLine();
                    if (value == 'up') onMoveUp();
                    if (value == 'down') onMoveDown();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'up', child: Text('移动到上一事件')),
                    PopupMenuItem(value: 'down', child: Text('移动到下一事件')),
                    PopupMenuItem(value: 'insert', child: Text('在下方新增对话')),
                    PopupMenuItem(value: 'merge', child: Text('与下一事件合并')),
                    PopupMenuItem(value: 'remove', child: Text('删除此事件')),
                  ],
                ),
                if (line.voiceIds.isNotEmpty)
                  IconButton(
                    tooltip: '播放语音 ${line.voiceIds.first}',
                    onPressed: () => onPlayVoice(line.voiceIds.first),
                    icon: const Icon(Icons.volume_up_outlined),
                  ),
                if (line.reference.isNotEmpty)
                  IconButton(
                    tooltip: '采用参考译文',
                    onPressed: () {
                      onEditStart();
                      TranslationDocument.adoptReference(line);
                      onChanged();
                    },
                    icon: const Icon(Icons.copy_all_outlined),
                  ),
                if (line.reference.isNotEmpty)
                  IconButton(
                    tooltip: line.proofread ? '取消确认' : '确认此行',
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
                  ),
                if (line.hasPartMismatch) const Chip(label: Text('分行不一致')),
                if (line.mismatch) const Chip(label: Text('顺序不一致')),
                if (isDifferent) const Chip(label: Text('有差异')),
                if (line.hasSpeakerDifference) const Chip(label: Text('角色名译文')),
                if (line.hasReferenceSpeakerDifference)
                  const Chip(label: Text('参考角色名不同')),
                if (line.closeWindow) const Chip(label: Text('结束对话框')),
                if (line.shake) const Chip(label: Text('震动')),
                if (line.effectType == 8) const Chip(label: Text('地点横幅')),
                if (line.effectType == 18) const Chip(label: Text('地点角标')),
                if (line.proofread) const Chip(label: Text('已确认')),
              ],
            ),
            if (line.reference.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '参考${line.referenceSpeaker.isEmpty ? '' : '（${line.referenceSpeaker}）'}：${line.reference}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
            if (line.isDialogue) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _speakerController,
                onTap: onEditStart,
                onChanged: onSpeakerChanged,
                decoration: InputDecoration(
                  labelText: '角色译名（${line.speaker}）',
                  hintText: line.speaker,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
              ),
            ],
            const SizedBox(height: 10),
            for (var index = 0; index < partCount; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text('${index + 1}'),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            index < sourceParts.length
                                ? sourceParts[index]
                                : '（新增分行）',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 5),
                          TextFormField(
                            key: ValueKey(_EditorPartKey(line, index)),
                            controller: _translationControllers[index],
                            minLines: 1,
                            maxLines: 4,
                            onTap: onEditStart,
                            onChanged: (value) {
                              final parts = List<String>.from(translationParts);
                              while (parts.length <= index) {
                                parts.add('');
                              }
                              parts[index] = value;
                              updateParts(parts);
                            },
                            decoration: InputDecoration(
                              labelText: line.isDialogue
                                  ? '译文第 ${index + 1} 行'
                                  : '场景译文第 ${index + 1} 行',
                              helperText:
                                  check.isValid && index == partCount - 1
                                  ? ' '
                                  : null,
                              helperStyle: TextStyle(color: colorScheme.error),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '在下方新增分行',
                      onPressed: () {
                        onEditStart();
                        final parts = List<String>.from(translationParts);
                        while (parts.length <= index) {
                          parts.add('');
                        }
                        parts.insert(index + 1, '');
                        updateParts(parts);
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                    IconButton(
                      tooltip: '删除此分行',
                      onPressed: translationParts.length <= 1
                          ? null
                          : () {
                              onEditStart();
                              final parts = List<String>.from(translationParts);
                              if (index < parts.length) parts.removeAt(index);
                              updateParts(parts);
                            },
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  ],
                ),
              ),
            if (!check.isValid)
              Text(
                check.messages.join(' · '),
                style: TextStyle(color: colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}

class _EditorPartKey {
  const _EditorPartKey(this.line, this.index);

  final StoryLine line;
  final int index;

  @override
  bool operator ==(Object other) =>
      other is _EditorPartKey &&
      identical(other.line, line) &&
      other.index == index;

  @override
  int get hashCode => Object.hash(identityHashCode(line), index);
}

class DownloadPage extends StatefulWidget {
  const DownloadPage({
    required this.onScriptDownloaded,
    required this.onDownloadedTranslation,
    super.key,
  });

  final Future<void> Function(ScriptDocument) onScriptDownloaded;
  final Future<void> Function(DownloadedFile file, bool reference)
  onDownloadedTranslation;

  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  final _urlController = TextEditingController(
    text: 'https://sekai-world.github.io/sekai-master-db-diff/events.json',
  );
  final _nameController = TextEditingController(text: 'events.json');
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

  @override
  void initState() {
    super.initState();
    _refreshFiles();
    _refreshTasks();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _nameController.dispose();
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

  Future<void> _loadCatalog({bool refresh = false}) async {
    setState(() {
      _catalogLoading = true;
      _message = refresh ? '正在刷新故事目录…' : '正在加载故事目录…';
    });
    try {
      final catalog = await CatalogService.load(refresh: refresh);
      final collections = catalog.forCategory(_category);
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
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
        _message = '故事目录已更新，共 ${collections.length} 个${_category.label}项目';
      });
    } catch (error) {
      if (mounted) setState(() => _message = '故事目录加载失败：$error');
    } finally {
      if (mounted) setState(() => _catalogLoading = false);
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
    await _runTask(
      task,
      openScript: true,
      successMessage: '已下载并打开：${chapter.title}',
    );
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
      setState(() => _message = '已加入 $added 个后台下载任务，跳过 $skipped 个已完成章节');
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
    try {
      final downloaded = await DownloadTaskService.run(
        task,
        cancellationToken: token,
        onProgress: (progress) {
          if (mounted) setState(() => _downloadProgress = progress);
        },
      );
      if (!mounted) return;
      await _refreshFiles();
      if (openScript) {
        final content = await File(downloaded.path).readAsString();
        if (!mounted) return;
        final script = ScriptDocument.fromJsonText(downloaded.name, content);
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
    final greetSortAvailable =
        _category == StoryCategory.greet &&
        (_catalog?.greetTimeStories.isNotEmpty ?? false);
    final hasFilters =
        characterIds.isNotEmpty ||
        eventTypes.isNotEmpty ||
        areas.isNotEmpty ||
        rarities.isNotEmpty ||
        actionFilters.isNotEmpty ||
        greetSortAvailable;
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
    final greetSortValue = _catalogGreetByTime ? 'time' : 'character';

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
                    decoration: const InputDecoration(labelText: '角色'),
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
              if (greetSortAvailable)
                SizedBox(
                  width: 210,
                  child: DropdownButtonFormField<String>(
                    initialValue: greetSortValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '主界面语音'),
                    items: const [
                      DropdownMenuItem<String>(
                        value: 'character',
                        child: Text('按人物浏览'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'time',
                        child: Text('按时间浏览'),
                      ),
                    ],
                    onChanged: (value) =>
                        _setCatalogFilters(greetByTime: value == 'time'),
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
                  _catalogActionFilter.isNotEmpty ||
                  _catalogGreetByTime)
                OutlinedButton.icon(
                  onPressed: () => _setCatalogFilters(
                    character: 0,
                    eventType: '',
                    area: 0,
                    rarity: '',
                    actionFilter: '',
                    greetByTime: false,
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

  Widget _buildCatalogCard(BuildContext context) {
    final collections = _collections;
    final selectedCollection = _selectedCollection;
    final chapters = selectedCollection == null
        ? const <StoryChapter>[]
        : _chaptersFor(selectedCollection);
    final selectedChapter = _selectedChapter;
    final collectionValue = collections.any((item) => item.id == _collectionId)
        ? _collectionId
        : null;
    final chapterValue = chapters.any((item) => item.id == _chapterId)
        ? _chapterId
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '故事目录',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: '刷新目录',
                  onPressed: _catalogLoading
                      ? null
                      : () => _loadCatalog(refresh: true),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            Text(
              '数据源：${_catalog?.source.name ?? '未选择'}\n目录数据会缓存到应用私有目录，网络不可用时优先使用对应来源缓存。',
            ),
            const SizedBox(height: 12),
            if (_catalogLoading) const LinearProgressIndicator(),
            if (_catalog == null && !_catalogLoading)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: OutlinedButton.icon(
                  onPressed: () => _loadCatalog(refresh: true),
                  icon: const Icon(Icons.cloud_download_outlined),
                  label: const Text('加载故事目录'),
                ),
              )
            else if (!_catalogLoading && _catalog != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: StoryCategory.values
                    .map(
                      (category) => ChoiceChip(
                        label: Text(category.label),
                        selected: _category == category,
                        onSelected: (_) => _selectCategory(category),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _catalogSearchController,
                onChanged: (value) {
                  setState(() {
                    _catalogSearch = value;
                    _resetCatalogSelection();
                  });
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: '搜索故事或章节',
                  hintText: '输入标题关键词',
                ),
              ),
              _buildCatalogFilters(context),
              const SizedBox(height: 12),
              if (collections.isEmpty)
                const Text('此类型暂无可用章节')
              else ...[
                DropdownButtonFormField<String>(
                  key: ValueKey('collection-${_category.name}'),
                  initialValue: collectionValue,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '故事'),
                  items: collections
                      .map(
                        (collection) => DropdownMenuItem<String>(
                          value: collection.id,
                          child: Text(collection.title),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    final next = collections.firstWhere(
                      (item) => item.id == value,
                    );
                    final nextChapters = _chaptersFor(next);
                    setState(() {
                      _collectionId = next.id;
                      _chapterId = nextChapters.isEmpty
                          ? null
                          : nextChapters.first.id;
                    });
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  key: ValueKey('chapter-$_collectionId'),
                  initialValue: chapterValue,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '章节'),
                  items: chapters
                      .map(
                        (chapter) => DropdownMenuItem<String>(
                          value: chapter.id,
                          child: Text(chapter.title),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _chapterId = value),
                ),
                if (selectedChapter != null)
                  _buildSelectedChapterDetails(context, selectedChapter),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _downloading
                      ? _cancelDownload
                      : selectedChapter == null
                      ? null
                      : _downloadChapter,
                  icon: Icon(
                    _downloading
                        ? Icons.cancel_outlined
                        : Icons.download_for_offline_outlined,
                  ),
                  label: Text(_downloading ? '取消下载' : '下载并打开章节'),
                ),
                if (selectedCollection != null && chapters.length > 1)
                  OutlinedButton.icon(
                    onPressed: _downloading ? null : _downloadAllChapters,
                    icon: const Icon(Icons.playlist_add),
                    label: const Text('下载当前故事全部章节'),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _download() async {
    if (_urlController.text.trim().isEmpty) return;
    try {
      final task = await _taskFor(
        url: _urlController.text,
        fileName: _nameController.text,
        title: '自定义下载',
      );
      await _runTask(task, successMessage: '已保存到应用文档目录：${task.fileName}');
    } catch (error) {
      if (mounted) setState(() => _message = '下载地址无效：$error');
    }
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

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
    children: [
      _buildCatalogCard(context),
      if (_downloading) ...[
        const SizedBox(height: 10),
        LinearProgressIndicator(value: _downloadProgress),
        const SizedBox(height: 4),
        Text(
          _downloadProgress == null
              ? '下载中…'
              : '下载中 ${(100 * _downloadProgress!).round()}%',
          textAlign: TextAlign.center,
        ),
      ],
      const SizedBox(height: 18),
      Text(
        '自定义下载',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 6),
      const Text('输入可访问的 JSON、.asset 或 TXT 地址；iOS 需要使用 HTTPS。文件会保存到应用私有目录。'),
      const SizedBox(height: 18),
      TextField(
        controller: _urlController,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          labelText: '下载地址',
          prefixIcon: Icon(Icons.link),
        ),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _nameController,
        decoration: const InputDecoration(
          labelText: '保存文件名',
          prefixIcon: Icon(Icons.drive_file_rename_outline),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: _downloading ? _cancelDownload : _download,
        icon: Icon(_downloading ? Icons.cancel_outlined : Icons.download),
        label: Text(_downloading ? '取消下载' : '下载并保存'),
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        children: [
          ActionChip(
            label: const Text('events.json'),
            onPressed: () => _setPreset(
              'events.json',
              'https://sekai-world.github.io/sekai-master-db-diff/events.json',
            ),
          ),
          ActionChip(
            label: const Text('eventStories.json'),
            onPressed: () => _setPreset(
              'eventStories.json',
              'https://sekai-world.github.io/sekai-master-db-diff/eventStories.json',
            ),
          ),
          ActionChip(
            label: const Text('unitStories.json'),
            onPressed: () => _setPreset(
              'unitStories.json',
              'https://sekai-world.github.io/sekai-master-db-diff/unitStories.json',
            ),
          ),
        ],
      ),
      if (_message != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_message!),
        ),
      if (_tasks.isNotEmpty) ...[
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                '下载任务',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (_tasks.any(
              (task) => task.status == DownloadTaskStatus.completed,
            ))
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
      const SizedBox(height: 24),
      Text('已下载文件', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (_files.isEmpty)
        const Text('暂无文件')
      else
        ..._files.map(
          (file) => Card(
            child: ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(file.name),
              trailing: PopupMenuButton<String>(
                tooltip: '使用文件',
                onSelected: (value) {
                  if (value == 'script') {
                    unawaited(_openDownloaded(file));
                  } else if (value == 'translation') {
                    unawaited(widget.onDownloadedTranslation(file, false));
                  } else if (value == 'reference') {
                    unawaited(widget.onDownloadedTranslation(file, true));
                  } else if (value == 'delete') {
                    unawaited(_deleteDownloaded(file));
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(value: 'script', child: Text('作为剧本打开')),
                  PopupMenuItem<String>(
                    value: 'translation',
                    child: Text('加载为译文'),
                  ),
                  PopupMenuItem<String>(
                    value: 'reference',
                    child: Text('加载为校对文件'),
                  ),
                  PopupMenuItem<String>(value: 'delete', child: Text('删除下载文件')),
                ],
              ),
              onTap: () => _openDownloaded(file),
            ),
          ),
        ),
    ],
  );

  void _setPreset(String name, String url) {
    _nameController.text = name;
    _urlController.text = url;
  }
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
      Text(
        '设置',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 16),
      Card(
        child: ListTile(
          leading: const Icon(Icons.dark_mode_outlined),
          title: const Text('界面主题'),
          subtitle: Text(_themeModeLabel(themeMode)),
          trailing: DropdownButtonHideUnderline(
            child: DropdownButton<ThemeMode>(
              value: themeMode,
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('跟随系统')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('浅色')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('深色')),
              ],
              onChanged: (mode) {
                if (mode != null) onThemeModeChanged(mode);
              },
            ),
          ),
        ),
      ),
      Card(
        child: ListTile(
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
      ),
      const _DataSourceSettingCard(),
      Card(
        child: ListTile(
          leading: const Icon(Icons.cleaning_services_outlined),
          title: const Text('清理下载缓存'),
          subtitle: const Text('删除剧本下载和故事目录缓存，保留本地翻译项目'),
          onTap: () => _clearCaches(context),
        ),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.people_outline),
          title: const Text('角色目录'),
          subtitle: const Text('查看官方角色名称、组合和素材标识'),
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => const _CharacterDirectoryDialog(),
          ),
        ),
      ),
      const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('关于 Sekai Text'),
          subtitle: Text('移动端剧本下载、翻译和校对工具'),
        ),
      ),
      const Card(
        child: ListTile(
          leading: Icon(Icons.file_present_outlined),
          title: Text('文件格式'),
          subtitle: Text('兼容 GameScript JSON 与角色：译文格式的 UTF-8 文本'),
        ),
      ),
      const Card(
        child: ListTile(
          leading: Icon(Icons.phone_android),
          title: Text('目标平台'),
          subtitle: Text('Android / iOS'),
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
  var _source = StoryDataSource.sekaiBest;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSource());
  }

  Future<void> _loadSource() async {
    final name = await SettingsService.loadDataSourceName();
    if (!mounted) return;
    setState(() => _source = StoryDataSource.fromName(name));
  }

  Future<void> _chooseSource() async {
    final selected = await showDialog<StoryDataSource>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('选择故事数据源'),
        children: [
          for (final source in StoryDataSource.presets)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, source),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  source.name == _source.name
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(source.name),
                subtitle: Text(source.storageBaseUrl),
              ),
            ),
        ],
      ),
    );
    if (selected == null) return;
    await SettingsService.saveDataSourceName(selected.name);
    if (mounted) setState(() => _source = selected);
  }

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.cloud_outlined),
      title: const Text('故事数据源'),
      subtitle: Text('${_source.name} · 切换后刷新故事目录生效'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _chooseSource,
    ),
  );
}

class _CharacterDirectoryDialog extends StatefulWidget {
  const _CharacterDirectoryDialog();

  @override
  State<_CharacterDirectoryDialog> createState() =>
      _CharacterDirectoryDialogState();
}

class _CharacterDirectoryDialogState extends State<_CharacterDirectoryDialog> {
  final _searchController = TextEditingController();
  late Future<CharacterDirectory> _directoryFuture;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _directoryFuture = CharacterDirectoryService.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {
      _directoryFuture = CharacterDirectoryService.load(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Row(
      children: [
        const Expanded(child: Text('角色目录')),
        IconButton(
          tooltip: '刷新目录',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    content: SizedBox(
      width: 560,
      height: 520,
      child: FutureBuilder<CharacterDirectory>(
        future: _directoryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('角色目录加载失败：${snapshot.error}'));
          }
          final profiles =
              (snapshot.data?.profiles ?? const <CharacterProfile>[]).where((
                profile,
              ) {
                final query = _search.trim().toLowerCase();
                if (query.isEmpty) return true;
                return '${profile.displayName} ${profile.givenName} '
                        '${profile.unitLabel} ${profile.assetName}'
                    .toLowerCase()
                    .contains(query);
              }).toList();
          return Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _search = value),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: '搜索角色、组合或素材标识',
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('共 ${profiles.length} 个角色'),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: profiles.isEmpty
                    ? const Center(child: Text('没有匹配的角色'))
                    : ListView.builder(
                        itemCount: profiles.length,
                        itemBuilder: (context, index) {
                          final profile = profiles[index];
                          final avatarColors = _characterAvatarColors(
                            context,
                            profile,
                          );
                          return ListTile(
                            dense: true,
                            leading: _CharacterAvatar(
                              character: profile,
                              fallbackText: profile.avatarLabel,
                              backgroundColor: avatarColors.background,
                              foregroundColor: avatarColors.foreground,
                              radius: 20,
                            ),
                            title: Text(profile.displayName),
                            subtitle: Text(
                              '${profile.unitLabel}\n素材：${profile.assetName.isEmpty ? '未提供' : profile.assetName}',
                            ),
                            isThreeLine: true,
                          );
                        },
                      ),
              ),
            ],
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
  );
}
