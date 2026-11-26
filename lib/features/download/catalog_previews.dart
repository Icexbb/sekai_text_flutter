part of 'download_page.dart';

typedef _StoryPick = ({StoryCollection story, int characterId, String rarity});

extension _CatalogPreviews on _DownloadPageState {
  Widget _buildSelectedChapterDetails(
    BuildContext context,
    StoryChapter chapter,
  ) {
    final details = <String>[
      if (chapter.scenarioId.isNotEmpty) '场景 ${chapter.scenarioId}',
      if (chapter.assetName.isNotEmpty) '资源包 ${chapter.assetName}',
      if (chapter.areaDialogue case final dialogue?) ...[
        if (dialogue.talkId case final id?) '对话编号 $id',
        'ActionSet ID ${dialogue.actionId}',
        AreaDialogueFilter.type.option(chapter).$2,
        dialogue.batch.$2,
        if (dialogue.releaseActivity case final activity?)
          '解锁：${activity.label}',
        if (dialogue.additionActivity case final activity?)
          '追加（推断）：${activity.label}',
        if (chapter.archivePublishedAt > 0)
          '归档：${AreaDialogueFilter.archive.option(chapter).$2}',
      ],
      if (chapter.scriptId.isNotEmpty) '脚本 ${chapter.scriptId}',
      if (chapter.isNextGrade) '后续年级',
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
    await showWorkspaceSheet<void>(
      context,
      title: story.displayTitle,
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
                child: CachedArtwork(
                  urls: _artworkUrls(story, trained: trained),
                  fit: BoxFit.contain,
                  label: story.displayTitle,
                  fallback: const Center(child: Text('暂未载入图片')),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<_StoryPick?> _pickStory(
    List<StoryCollection> items,
    StoryCollection? selected, {
    required StoryCategory category,
  }) => showModalBottomSheet<_StoryPick>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      var query = '';
      var selectedGroup = 0;
      final activities = category == StoryCategory.event;
      final special = category == StoryCategory.special;
      final characters = category == StoryCategory.character;
      final characterIds = characters ? _catalogCharacterIds : const <int>[];
      final rarities = characters ? _catalogRarities : const <String>[];
      var characterId = characterIds.contains(_catalogCharacterFilter)
          ? _catalogCharacterFilter
          : 0;
      var rarity = rarities.contains(_catalogRarityFilter)
          ? _catalogRarityFilter
          : '';
      void pick(BuildContext context, StoryCollection item) => Navigator.pop(
        context,
        (story: item, characterId: characterId, rarity: rarity),
      );

      var descending = activities || special || characters;
      int? groupOf(StoryCollection item) => switch (category) {
        StoryCategory.event => item.eventGroupStart,
        StoryCategory.special => item.startAt?.year ?? -1,
        StoryCategory.character => item.releaseAt?.year ?? -1,
        _ => null,
      };
      int? sortValue((int, StoryCollection) entry) => switch (category) {
        StoryCategory.event => entry.$2.eventNumber,
        StoryCategory.special => entry.$2.startAt?.millisecondsSinceEpoch,
        StoryCategory.character => entry.$2.releaseAt?.millisecondsSinceEpoch,
        _ => entry.$1,
      };
      final sortedItems = items.indexed.toList()
        ..sort((a, b) {
          final first = sortValue(a);
          final second = sortValue(b);
          if (first == second) return a.$1.compareTo(b.$1);
          if (first == null) return 1;
          if (second == null) return -1;
          return first.compareTo(second);
        });
      String groupLabel(int group) => special || characters
          ? (group == -1 ? '年份未知' : '$group 年')
          : '#$group–#${group + StoryCollection.eventGroupSize - 1}';
      return StatefulBuilder(
        builder: (context, refresh) {
          final orderedItems = descending
              ? [
                  ...sortedItems.reversed.where(
                    (entry) => sortValue(entry) != null,
                  ),
                  ...sortedItems.where((entry) => sortValue(entry) == null),
                ]
              : sortedItems;
          final groups = <int>{
            if (activities || special)
              for (final (_, item) in orderedItems) ?groupOf(item),
          };
          final rows = <({int? heading, StoryCollection? item})>[];
          int? previousGroup;
          for (final (_, item) in orderedItems) {
            final group = groupOf(item);
            if (selectedGroup != 0 && group != selectedGroup) continue;
            if (characterId != 0 && !item.characterIds.contains(characterId)) {
              continue;
            }
            if (rarity.isNotEmpty && item.cardRarity != rarity) continue;
            if (!item.catalogLabel.toLowerCase().contains(query) &&
                !(category == StoryCategory.area &&
                    item.chapters.any(
                      (chapter) =>
                          _catalogChapterMatches(chapter) &&
                          _chapterSearchMatches(chapter, query),
                    )) &&
                !(characters &&
                    cardRarityLabel(item.cardRarity)
                        .toLowerCase()
                        .contains(query))) {
              continue;
            }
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
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: switch (category) {
                                StoryCategory.event => '搜索活动',
                                StoryCategory.special => '搜索特殊剧情',
                                StoryCategory.area => '搜索地点或对话',
                                _ => '搜索故事',
                              },
                              prefixIcon: const Icon(Icons.search),
                            ),
                            onChanged: (value) => refresh(
                              () => query = value.trim().toLowerCase(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          tooltip: descending ? '从高到低，切换为从低到高' : '从低到高，切换为从高到低',
                          onPressed: () =>
                              refresh(() => descending = !descending),
                          icon: Icon(
                            descending
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (characters)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: CharacterStoryFilters(
                        characterIds: characterIds,
                        rarities: rarities,
                        characterId: characterId,
                        rarity: rarity,
                        onCharacterChanged: (value) =>
                            refresh(() => characterId = value),
                        onRarityChanged: (value) =>
                            refresh(() => rarity = value),
                      ),
                    ),
                  if (groups.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: ActivityGroupTabs(
                        labels: {
                          0: '全部',
                          for (final group in groups) group: groupLabel(group),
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
                            key: ValueKey((
                              query,
                              selectedGroup,
                              characterId,
                              rarity,
                              descending,
                            )),
                            itemCount: rows.length,
                            itemBuilder: (context, index) {
                              final row = rows[index];
                              if (row.heading case final heading?) {
                                if (special || characters) {
                                  final theme = Theme.of(context);
                                  return Semantics(
                                    header: true,
                                    child: ColoredBox(
                                      color: theme.colorScheme.surfaceContainer,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        child: Text(
                                          groupLabel(heading),
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ),
                                  );
                                }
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
                                      groupLabel(heading),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                );
                              }
                              final item = row.item!;
                              if (activities) {
                                return ActivityPickerRow(
                                  story: item,
                                  banner: _eventBanner(_artworkUrls(item)),
                                  selected: identical(item, selected),
                                  onTap: () => pick(context, item),
                                );
                              }
                              if (special) {
                                return SpecialStoryPickerRow(
                                  story: item,
                                  selected: identical(item, selected),
                                  onTap: () => pick(context, item),
                                );
                              }
                              if (characters) {
                                return CharacterStoryPickerRow(
                                  story: item,
                                  selected: identical(item, selected),
                                  onTap: () => pick(context, item),
                                );
                              }
                              return ListTile(
                                title: Text(
                                  item.displayTitle,
                                  locale: const Locale('ja'),
                                ),
                                subtitle: category == StoryCategory.area
                                    ? Text('${_chaptersFor(item).length} 条对话')
                                    : null,
                                selected: identical(item, selected),
                                trailing: identical(item, selected)
                                    ? const Icon(Icons.check)
                                    : null,
                                onTap: () => pick(context, item),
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
    child: CachedArtwork(
      urls: urls,
      fit: BoxFit.contain,
      cacheWidth: 320,
      fallback: const Center(child: Icon(Icons.image_outlined, size: 20)),
    ),
  );
}
