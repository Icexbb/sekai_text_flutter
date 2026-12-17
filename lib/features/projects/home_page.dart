import '../../l10n/ui_text.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services.dart';
import '../../shared/widgets/story_file_title.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.script,
    required this.refreshToken,
    required this.onOpenEditor,
    required this.onOpenDownloads,
    required this.onOpenProject,
    required this.onOpenProjectReview,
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
  final Future<void> Function(ProjectSnapshot) onOpenProjectReview;
  final Future<void> Function(ProjectSnapshot) onDeleteProject;
  final Future<void> Function() onImportProject;
  final Future<void> Function(ProjectSnapshot) onExportProject;
  final Future<void> Function(ProjectSnapshot) onShareProject;

  @override
  State<HomePage> createState() => _HomePageState();
}

enum _ProjectFilter {
  all(SourceText.homePage1),
  untouched(SourceText.homePage2),
  inProgress(SourceText.homePage3),
  complete(SourceText.homePage4);

  const _ProjectFilter(this._label);
  final String _label;
  String get label => localizeLabel(_label);
}

enum _ProjectSort {
  recent(SourceText.homePage5),
  oldest(SourceText.homePage6),
  name(SourceText.homePage7),
  nameDescending(SourceText.homePage8);

  const _ProjectSort(this._label);
  final String _label;
  String get label => localizeLabel(_label);
}

class _ProjectEntry {
  _ProjectEntry(this.project, this.origin)
    : processed = project.script.lines
          .where((line) => !line.isUntranslated)
          .length,
      reviewTotal = project.script.lines
          .where((line) => line.isReviewCandidate)
          .length,
      pendingReview = project.script.lines
          .where((line) => line.needsReview)
          .length,
      fileName = project.script.name.split(RegExp(r'[/\\]')).last;

  final ProjectSnapshot project;
  final StoryOrigin origin;
  final int processed;
  final int reviewTotal;
  final int pendingReview;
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

  Future<List<_ProjectEntry>> _loadProjects() async {
    final projects = await ProjectService.listProjects();
    final missing = <String>{
      for (final project in projects)
        if (project.script.origin case final origin?)
          if (origin.category == StoryCategory.event.label &&
              origin.eventTitle == null)
            '${origin.label}-${origin.fileName}',
    };
    final titles = await CatalogService.cachedEventTitles(missing);
    return projects.map((project) {
      final script = project.script;
      final origin =
          script.origin ??
          StoryOrigin.resolve(script.name.split(RegExp(r'[/\\]')).last);
      final title = titles['${origin.label}-${origin.fileName}'];
      return _ProjectEntry(
        project,
        title == null || origin.eventTitle != null
            ? origin
            : StoryOrigin(origin.fileName, origin.label, title),
      );
    }).toList();
  }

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
              entry.origin.headline.toLowerCase().contains(query) ||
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
        title: Text(UiText.homePage9),
        content: Text(uiMessages.homePage10(entry.fileName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(UiText.downloadFileActions23),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.onDeleteProject(entry.project);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.homePage11('$error'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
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
                    onImportProject: projects.isEmpty
                        ? widget.onImportProject
                        : null,
                    empty: snapshot.hasData && projects.isEmpty,
                  ),
                  if (projects.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          UiText.homePage12,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        TextButton.icon(
                          onPressed: widget.onImportProject,
                          icon: const Icon(Icons.file_upload_outlined),
                          label: Text(UiText.homePage13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        labelText: UiText.homePage14,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: UiText.catalogView9,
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
                          tooltip: UiText.homePage15,
                          onSelected: (value) =>
                              setState(() => _filter = value),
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
                          tooltip: UiText.homePage16,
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
                  ],
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const LinearProgressIndicator(),
                  if (snapshot.hasError) ...[
                    Text(UiText.homePage17),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _projects = _loadProjects()),
                        child: Text(UiText.homePage18),
                      ),
                    ),
                  ] else if (projects.isNotEmpty)
                    Text(
                      visible.isEmpty
                          ? UiText.homePage19
                          : uiMessages.homePage20(
                              '${visible.length}',
                              '${projects.length}',
                            ),
                    ),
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
                        label: Text(UiText.homePage21),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            horizontalTitleGap: 4,
            minVerticalPadding: 12,
            title: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: StoryFileTitle(entry.origin),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  uiMessages.homePage22('${entry.processed}', '${entry.total}'),
                ),
                Text(
                  entry.reviewTotal == 0
                      ? uiMessages.homePage23(
                          project.script.referenceExtras.isEmpty
                              ? UiText.homePage24
                              : UiText.homePage25,
                        )
                      : uiMessages.homePage26(
                          '${entry.reviewTotal - entry.pendingReview}',
                          '${entry.reviewTotal}',
                        ),
                ),
                if (project.script.referenceExtras.isNotEmpty)
                  Text(
                    uiMessages.homePage27(
                      '${project.script.referenceExtras.length}',
                    ),
                  ),
                Text(date, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            onTap: () {
              FocusScope.of(context).unfocus();
              unawaited(widget.onOpenProject(project));
            },
            trailing: PopupMenuButton<String>(
              tooltip: UiText.homePage28,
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
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'export',
                  child: Text(UiText.fileService9),
                ),
                PopupMenuItem(value: 'share', child: Text(UiText.homePage29)),
                PopupMenuItem(value: 'delete', child: Text(UiText.homePage30)),
              ],
            ),
          ),
          if (entry.pendingReview > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: TextButton.icon(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  unawaited(widget.onOpenProjectReview(project));
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text(uiMessages.homePage31('${entry.pendingReview}')),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProjectMenuLabel extends StatelessWidget {
  const _ProjectMenuLabel(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return Padding(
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
}

class _ProjectSpotlight extends StatelessWidget {
  const _ProjectSpotlight({
    required this.script,
    required this.onOpenEditor,
    required this.onOpenDownloads,
    required this.onImportProject,
    required this.empty,
  });

  final ScriptDocument? script;
  final VoidCallback onOpenEditor;
  final VoidCallback onOpenDownloads;
  final VoidCallback? onImportProject;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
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
            Text(
              script?.name ?? UiText.editorPage6,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            if (script == null)
              Text(
                empty ? UiText.homePage32 : UiText.homePage33,
                style: const TextStyle(color: Color(0xffd9e7f5)),
              )
            else ...[
              Text(
                uiMessages.homePage34('$translated', '$count'),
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
                  child: Text(
                    script == null ? UiText.homePage35 : UiText.homePage36,
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: onOpenDownloads,
                  icon: const Icon(Icons.download_outlined),
                  label: Text(UiText.homePage37),
                ),
                if (onImportProject != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: onImportProject,
                    icon: const Icon(Icons.file_upload_outlined),
                    label: Text(UiText.homePage13),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
