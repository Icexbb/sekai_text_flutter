import '../../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

import '../../../models.dart';
import 'area_dialogue_cast.dart';

class ChapterChecklist extends StatefulWidget {
  const ChapterChecklist({
    required this.chapters,
    required this.selectedIds,
    required this.onToggle,
    required this.onToggleAll,
    required this.onDetails,
    this.onSort,
    this.descending = false,
    this.fillAvailableHeight = false,
    super.key,
  });

  final VoidCallback? onSort;
  final bool descending;
  final bool fillAvailableHeight;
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
    watchLanguage(context);
    final chapters = widget.chapters;
    final count = chapters
        .where((chapter) => widget.selectedIds.contains(chapter.id))
        .length;
    final dialogues = widget.onSort != null;
    final rows = <Object>[];
    if (dialogues) {
      final groups = <int, List<StoryChapter>>{};
      for (final chapter in chapters) {
        final year =
            AreaDialogueFilter.archiveDay(chapter.archivePublishedAt)?.year ??
            0;
        (groups[year] ??= []).add(chapter);
      }
      final years = groups.keys.where((year) => year != 0).toList()..sort();
      for (final year in [
        ...(widget.descending ? years.reversed : years),
        if (groups.containsKey(0)) 0,
      ]) {
        final group = groups[year]!;
        rows.add(
          year == 0
              ? UiText.areaDialogue20
              : uiMessages.areaDialogue19('$year'),
        );
        rows.addAll(widget.descending ? group.reversed : group);
      }
    } else {
      int? previousChapter;
      for (final chapter in chapters) {
        final number = chapter.mainChapterNumber;
        if (number != null && number != previousChapter) {
          rows.add(uiMessages.chapterChecklist1('$number'));
          previousChapter = number;
        }
        rows.add(chapter);
      }
    }
    final maxHeight = (MediaQuery.sizeOf(context).height * 0.38).clamp(
      144.0,
      320.0,
    );
    // Long lists use a tight viewport so scrolling does not resize the
    // checklist or trigger layout of its enclosing download panel.
    final boundedViewport = widget.fillAvailableHeight || chapters.length >= 8;
    final allSelected = chapters.isNotEmpty && count == chapters.length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  uiMessages.chapterChecklist2(
                    dialogues
                        ? UiText.chapterChecklist3
                        : UiText.chapterChecklist4,
                    '$count',
                    '${chapters.length}',
                  ),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (widget.onSort != null)
                IconButton(
                  tooltip: widget.descending
                      ? UiText.chapterChecklist5
                      : UiText.chapterChecklist6,
                  onPressed: widget.onSort,
                  icon: Icon(
                    widget.descending
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                  ),
                ),
              if (chapters.isNotEmpty)
                TextButton(
                  onPressed: () => widget.onToggleAll(!allSelected),
                  child: Text(
                    allSelected
                        ? UiText.chapterChecklist7
                        : UiText.chapterChecklist8,
                  ),
                ),
            ],
          ),
        ),
        if (chapters.isEmpty)
          ListTile(title: Text(UiText.chapterChecklist9))
        else
          _viewport(
            maxHeight: maxHeight,
            bounded: boundedViewport,
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: ListView.builder(
                // Each keyed row owns its semantics. Avoid extra indexed
                // wrappers around rows as they enter and leave the viewport.
                addSemanticIndexes: !dialogues,
                controller: _scrollController,
                primary: false,
                shrinkWrap: !boundedViewport,
                padding: const EdgeInsets.only(right: 8),
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final row = rows[index];
                  if (row is String) {
                    return Semantics(
                      key: ValueKey(row),
                      header: true,
                      child: ColoredBox(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            row,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ),
                    );
                  }
                  final chapter = row as StoryChapter;
                  final dialogue = chapter.areaDialogue;
                  final selected = widget.selectedIds.contains(chapter.id);
                  return Semantics(
                    key: ValueKey(chapter.id),
                    container: dialogues,
                    explicitChildNodes: dialogues,
                    child: Material(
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
                                switch (chapter.mainEpisodeNumber) {
                                  final int episode =>
                                    uiMessages.storyCatalog32(
                                      '$episode',
                                      chapter.displayTitle,
                                    ),
                                  null =>
                                    dialogue == null
                                        ? chapter.displayTitle
                                        : chapter.areaName,
                                },
                                locale: const Locale('ja'),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              subtitle: dialogue == null
                                  ? null
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          [
                                            if (dialogue.talkId case final id?)
                                              '#$id'
                                            else
                                              'ID ${dialogue.actionId}',
                                            AreaDialogueFilter.type
                                                .option(chapter)
                                                .$2,
                                            dialogue.batch.$2,
                                          ].join(' · '),
                                        ),
                                        if (chapter
                                            .characterIds
                                            .isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Semantics(
                                            label: chapter.characterIds
                                                .map(
                                                  StoryCatalog.characterLabel,
                                                )
                                                .join('、'),
                                            excludeSemantics: true,
                                            child: AreaDialogueCast(
                                              characterIds:
                                                  chapter.characterIds,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                              value: selected,
                              selected: selected,
                              onChanged: (value) =>
                                  widget.onToggle(chapter.id, value == true),
                            ),
                          ),
                          IconButton(
                            tooltip: dialogues
                                ? UiText.chapterChecklist10
                                : UiText.chapterChecklist11,
                            icon: const Icon(Icons.info_outline, size: 20),
                            onPressed: () => widget.onDetails(chapter),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _viewport({
    required double maxHeight,
    required bool bounded,
    required Widget child,
  }) => widget.fillAvailableHeight
      ? Expanded(child: child)
      : ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: bounded ? maxHeight : 0,
            maxHeight: maxHeight,
          ),
          child: child,
        );
}
