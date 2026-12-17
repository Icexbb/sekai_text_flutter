part of 'download_page.dart';

extension _CatalogView on _DownloadPageState {
  Widget _fillCatalogSpace(bool fill, Widget child) =>
      fill ? Expanded(child: child) : child;

  Widget _buildCatalogCard(BuildContext context, {bool fillChecklist = false}) {
    final catalog = _catalog;
    final collections = _collections;
    final story = _selectedCollection;
    final isArea = _category == StoryCategory.area;
    final isMain = _category == StoryCategory.main;
    final chapters = story == null
        ? const <StoryChapter>[]
        : _chaptersFor(story);
    final artwork = story == null ? const <Uri>[] : _artworkUrls(story);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cover = theme.brightness == Brightness.dark
        ? const Color(0xff302b4d)
        : const Color(0xffeee9fa);
    final coverInk = theme.brightness == Brightness.dark
        ? const Color(0xfff0e9ff)
        : const Color(0xff30254c);
    final showCharacterFilters = _category == StoryCategory.character;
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
        if (_catalogError case final error?)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 22, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  catalog == null ? UiText.catalogView1 : UiText.catalogView2,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  catalog == null ? UiText.catalogView3 : UiText.catalogView4,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _loadCatalog(refresh: true),
                      icon: const Icon(Icons.refresh),
                      label: const Text(UiText.catalogView5),
                    ),
                    TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text(UiText.catalogView6),
                          scrollable: true,
                          content: SelectableText('$error'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(UiText.projectSnapshot1),
                            ),
                          ],
                        ),
                      ),
                      child: const Text(UiText.catalogView7),
                    ),
                  ],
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
          if (!isArea && !isMain)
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
                      hintText: UiText.catalogView8,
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
                              tooltip: UiText.catalogView9,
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
                if (canFilter && !showCharacterFilters) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: _filtersExpanded
                        ? UiText.catalogView10
                        : UiText.catalogFilters7,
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
          if (isArea || showCharacterFilters || (_filtersExpanded && canFilter))
            _buildCatalogFilters(context),
          if (isArea && chapters.isNotEmpty)
            OutlinedButton.icon(
              onPressed: _batchSubmitting || _downloading
                  ? null
                  : () => _stageAreaResults(chapters),
              icon: const Icon(Icons.playlist_add),
              label: Text(uiMessages.catalogView11('${chapters.length}')),
            ),
          const SizedBox(height: 18),
          if (collections.isEmpty)
            ListTile(
              title: Text(isArea ? UiText.catalogView12 : UiText.catalogView13),
            )
          else
            _fillCatalogSpace(
              fillChecklist,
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
                          label: UiText.catalogView14,
                          child: AspectRatio(
                            aspectRatio: story.category == StoryCategory.event
                                ? 2.8
                                : 2.2,
                            child: CachedArtwork(
                              urls: artwork,
                              cardBundle: story.artworkBundle,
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
                    if (!isArea)
                      Material(
                        color: cover,
                        child: InkWell(
                          onTap: () async {
                            final chosen = await _pickStory(
                              showCharacterFilters
                                  ? _catalogCollections
                                        .where(_catalogSearchMatchesCollection)
                                        .toList()
                                  : collections,
                              story,
                              category: _category,
                            );
                            if (!mounted ||
                                chosen == null ||
                                _catalog != catalog) {
                              return;
                            }
                            _update(() {
                              if (showCharacterFilters) {
                                _catalogCharacterFilter = chosen.characterId;
                                _catalogRarityFilter = chosen.rarity;
                              }
                              _selectCollection(chosen.story);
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
                                      label: UiText.catalogView15,
                                      child: _eventBanner(artwork),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: StoryCardTitle(
                                    story: story,
                                    chapterCount: chapters.length,
                                    foreground: coverInk,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Tooltip(
                                  message: UiText.catalogView16,
                                  child: Icon(
                                    Icons.expand_more,
                                    color: coverInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (!isArea) const Divider(height: 1),
                    _fillCatalogSpace(
                      fillChecklist,
                      ChapterChecklist(
                        key: ValueKey(story?.id),
                        fillAvailableHeight: fillChecklist,
                        chapters: chapters,
                        descending: _areaDescending,
                        onSort: isArea
                            ? () => _update(
                                () => _areaDescending = !_areaDescending,
                              )
                            : null,
                        selectedIds: _checkedChapterIds,
                        onToggle: (id, selected) => _update(() {
                          if (selected) {
                            _checkedChapterIds.add(id);
                          } else {
                            _checkedChapterIds.remove(id);
                          }
                        }),
                        onToggleAll: (selected) => _update(() {
                          _checkedChapterIds.clear();
                          if (selected) {
                            _checkedChapterIds.addAll(
                              chapters.map((chapter) => chapter.id),
                            );
                          }
                        }),
                        onDetails: (item) => showWorkspaceSheet<void>(
                          context,
                          title: item.title,
                          children: [
                            _buildSelectedChapterDetails(context, item),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
