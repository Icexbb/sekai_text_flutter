import 'package:flutter/material.dart';

import '../../../models.dart';

class ChapterChecklist extends StatefulWidget {
  const ChapterChecklist({
    required this.chapters,
    required this.selectedIds,
    required this.onToggle,
    required this.onToggleAll,
    required this.onDetails,
    super.key,
  });

  final List<StoryChapter> chapters;
  final Set<String> selectedIds;
  final void Function(String id, bool selected) onToggle;
  final ValueChanged<bool> onToggleAll;
  final ValueChanged<StoryChapter> onDetails;

  @override
  State<ChapterChecklist> createState() => _ChapterChecklistState();
}

class _ChapterChecklistState extends State<ChapterChecklist> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chapters = widget.chapters;
    final count = chapters
        .where((chapter) => widget.selectedIds.contains(chapter.id))
        .length;
    final allSelected = chapters.isNotEmpty && count == chapters.length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '章节  $count/${chapters.length}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (chapters.isNotEmpty)
                TextButton(
                  onPressed: () => widget.onToggleAll(!allSelected),
                  child: Text(allSelected ? '取消全选' : '全选'),
                ),
            ],
          ),
        ),
        if (chapters.isEmpty)
          const ListTile(title: Text('暂无章节'))
        else
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (MediaQuery.sizeOf(context).height * 0.38).clamp(
                144.0,
                320.0,
              ),
            ),
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: ListView.builder(
                controller: _scrollController,
                primary: false,
                shrinkWrap: true,
                padding: const EdgeInsets.only(right: 8),
                itemCount: chapters.length,
                itemBuilder: (context, index) {
                  final chapter = chapters[index];
                  final selected = widget.selectedIds.contains(chapter.id);
                  return Material(
                    key: ValueKey(chapter.id),
                    color: selected
                        ? Theme.of(context).colorScheme.surfaceContainer
                        : Colors.transparent,
                    child: Row(
                      children: [
                        Expanded(
                          child: CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: const EdgeInsetsDirectional.only(
                              start: 12,
                              end: 4,
                            ),
                            title: Text(
                              chapter.title,
                              locale: const Locale('ja'),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            value: selected,
                            selected: selected,
                            onChanged: (value) =>
                                widget.onToggle(chapter.id, value == true),
                          ),
                        ),
                        IconButton(
                          tooltip: '章节信息',
                          icon: const Icon(Icons.info_outline, size: 20),
                          onPressed: () => widget.onDetails(chapter),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
