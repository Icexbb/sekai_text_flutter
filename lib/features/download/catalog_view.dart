part of 'download_page.dart';

extension _CatalogView on _DownloadPageState {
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
                    child: CatalogCategoryButton(
                      category: category,
                      selected: _category == category,
                      onPressed: () {
                        if (category == _category) return;
                        _update(() => _filtersExpanded = false);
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
                  onChanged: (value) => _update(() {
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
                              _update(() {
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
                      _update(() => _filtersExpanded = !_filtersExpanded),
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
                          child: CachedArtwork(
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
                        _update(() {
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
                              _update(() => _chapterId = chosen.id);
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
                              onPressed: () => showWorkspaceSheet<void>(
                                context,
                                title: item.title,
                                children: [
                                  _buildSelectedChapterDetails(context, item),
                                ],
                              ),
                            )
                          : null,
                      onTap: () => _update(() => _chapterId = item.id),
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
}
