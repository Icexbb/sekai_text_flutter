import 'dart:async';

import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services.dart';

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
