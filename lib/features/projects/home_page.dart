import 'dart:async';

import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services.dart';

class HomePage extends StatefulWidget {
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

  @override
  State<HomePage> createState() => _HomePageState();
}

enum _ProjectFilter {
  all('全部项目'),
  untouched('未开始'),
  inProgress('翻译中'),
  complete('正文已处理');

  const _ProjectFilter(this.label);
  final String label;
}

enum _ProjectSort {
  recent('最近更新'),
  oldest('最早更新'),
  name('文件名升序'),
  nameDescending('文件名降序');

  const _ProjectSort(this.label);
  final String label;
}

class _ProjectEntry {
  _ProjectEntry(this.project)
    : processed = project.script.lines
          .where((line) => !line.isUntranslated)
          .length,
      fileName = project.script.name.split(RegExp(r'[/\\]')).last;

  final ProjectSnapshot project;
  final int processed;
  final String fileName;

  int get total => project.script.lines.length;

  _ProjectFilter get status {
    if (processed == 0) return _ProjectFilter.untouched;
    return processed == total
        ? _ProjectFilter.complete
        : _ProjectFilter.inProgress;
  }
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();
  var _filter = _ProjectFilter.all;
  var _sort = _ProjectSort.recent;
  late var _projects = _loadProjects();

  Future<List<_ProjectEntry>> _loadProjects() async =>
      (await ProjectService.listProjects()).map(_ProjectEntry.new).toList();

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _projects = _loadProjects();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<_ProjectEntry> _visibleProjects(List<_ProjectEntry> projects) {
    final query = _search.text.trim().toLowerCase();
    return projects.where((entry) {
      return (_filter == _ProjectFilter.all || entry.status == _filter) &&
          (entry.fileName.toLowerCase().contains(query) ||
              entry.project.name.toLowerCase().contains(query));
    }).toList()..sort((a, b) {
      final nameOrder = a.fileName.toLowerCase().compareTo(
        b.fileName.toLowerCase(),
      );
      final dateOrder = b.project.updatedAt.compareTo(a.project.updatedAt);
      final order = switch (_sort) {
        _ProjectSort.recent => dateOrder,
        _ProjectSort.oldest => -dateOrder,
        _ProjectSort.name => nameOrder,
        _ProjectSort.nameDescending => -nameOrder,
      };
      if (order != 0) return order;
      return a.project.id.compareTo(b.project.id);
    });
  }

  Future<void> _confirmDelete(_ProjectEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除项目？'),
        content: Text('将删除“${entry.fileName}”的本地翻译进度。下载缓存不会删除。'),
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
    try {
      await widget.onDeleteProject(entry.project);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('删除项目失败：$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_ProjectEntry>>(
      future: _projects,
      builder: (context, snapshot) {
        final projects = snapshot.data ?? const <_ProjectEntry>[];
        final visible = _visibleProjects(projects);
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverList.list(
                children: [
                  Text(
                    'Sekai Text',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  _ProjectSpotlight(
                    script: widget.script,
                    onOpenEditor: widget.onOpenEditor,
                    onOpenDownloads: widget.onOpenDownloads,
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        '项目管理',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton.icon(
                        onPressed: widget.onImportProject,
                        icon: const Icon(Icons.file_upload_outlined),
                        label: const Text('导入项目快照'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: '搜索文件名',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: '清除搜索',
                              onPressed: () => setState(_search.clear),
                              icon: const Icon(Icons.clear),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      PopupMenuButton<_ProjectFilter>(
                        tooltip: '筛选项目',
                        onSelected: (value) => setState(() => _filter = value),
                        itemBuilder: (context) => [
                          for (final option in _ProjectFilter.values)
                            CheckedPopupMenuItem(
                              value: option,
                              checked: _filter == option,
                              child: Text(option.label),
                            ),
                        ],
                        child: _ProjectMenuLabel(
                          Icons.filter_list,
                          _filter.label,
                        ),
                      ),
                      PopupMenuButton<_ProjectSort>(
                        tooltip: '排序项目',
                        onSelected: (value) => setState(() => _sort = value),
                        itemBuilder: (context) => [
                          for (final option in _ProjectSort.values)
                            CheckedPopupMenuItem(
                              value: option,
                              checked: _sort == option,
                              child: Text(option.label),
                            ),
                        ],
                        child: _ProjectMenuLabel(Icons.sort, _sort.label),
                      ),
                    ],
                  ),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const LinearProgressIndicator(),
                  if (snapshot.hasError) ...[
                    const Text('无法读取本地项目'),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _projects = _loadProjects()),
                        child: const Text('重试'),
                      ),
                    ),
                  ] else if (snapshot.hasData)
                    Text(switch ((projects.isEmpty, visible.isEmpty)) {
                      (true, _) => '暂无已保存项目',
                      (_, true) => '没有符合条件的项目',
                      _ => '显示 ${visible.length} / ${projects.length} 个项目',
                    }),
                  if (!snapshot.hasError &&
                      projects.isNotEmpty &&
                      visible.isEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          FocusManager.instance.primaryFocus?.unfocus();
                          setState(() {
                            _search.clear();
                            _filter = _ProjectFilter.all;
                          });
                        },
                        icon: const Icon(Icons.filter_alt_off_outlined),
                        label: const Text('清除搜索和筛选'),
                      ),
                    ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) => _projectTile(visible[index]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _projectTile(_ProjectEntry entry) {
    final project = entry.project;
    final date = MaterialLocalizations.of(context)
        .formatCompactDate(project.updatedAt.toLocal());
    return Card(
      key: ValueKey(project.id),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.book_outlined),
        title: Text(
          entry.fileName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${entry.status.label} · ${entry.processed}/${entry.total}\n$date',
        ),
        onTap: () {
          FocusScope.of(context).unfocus();
          unawaited(widget.onOpenProject(project));
        },
        trailing: PopupMenuButton<String>(
          tooltip: '项目操作',
          onSelected: (value) {
            switch (value) {
              case 'export':
                unawaited(widget.onExportProject(project));
              case 'share':
                unawaited(widget.onShareProject(project));
              case 'delete':
                unawaited(_confirmDelete(entry));
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'export', child: Text('导出项目快照')),
            PopupMenuItem(value: 'share', child: Text('分享项目快照')),
            PopupMenuItem(value: 'delete', child: Text('删除项目')),
          ],
        ),
      ),
    );
  }
}

class _ProjectMenuLabel extends StatelessWidget {
  const _ProjectMenuLabel(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 6),
        Text(label),
        const Icon(Icons.arrow_drop_down),
      ],
    ),
  );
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
