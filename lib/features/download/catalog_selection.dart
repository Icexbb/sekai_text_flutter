part of 'download_page.dart';

extension _CatalogSelection on _DownloadPageState {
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
    if (_category == StoryCategory.area) {
      final chapters =
          [
            for (final place in collections)
              ...place.chapters.where(_catalogChapterMatches),
          ]..sort(
            (a, b) =>
                a.areaDialogue!.actionId.compareTo(b.areaDialogue!.actionId),
          );
      return [
        if (chapters.isNotEmpty)
          StoryCollection(
            id: 'area:filtered',
            title: '地图对话',
            category: StoryCategory.area,
            chapters: chapters,
          ),
      ];
    }
    return collections
        .where((collection) => _eventTypeMatches(collection))
        .where(_catalogSearchMatchesCollection)
        .where((collection) => collection.chapters.any(_catalogChapterMatches))
        .toList();
  }

  List<StoryChapter> _chaptersFor(StoryCollection collection) {
    final query = _catalogSearch.trim().toLowerCase();
    final collectionMatches =
        query.isNotEmpty &&
        collection.catalogLabel.toLowerCase().contains(query);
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
    return collection.catalogLabel.toLowerCase().contains(query) ||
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
    if (_category == StoryCategory.area) {
      final dialogue = chapter.areaDialogue;
      return dialogue != null &&
          _areaRange.matches(dialogue) &&
          (_catalogActionFilter.isEmpty ||
              _catalogActionMode.option(chapter).$1 == _catalogActionFilter);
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

  Map<String, String> get _catalogActionFilters {
    if (_category != StoryCategory.area) return const {};
    final options = <String, String>{};
    for (final collection in _catalogCollections) {
      for (final chapter in collection.chapters) {
        if (chapter.areaDialogue == null) continue;
        final (key, label) = _catalogActionMode.option(chapter);
        options[key] = label;
      }
    }
    if (_catalogActionMode != AreaDialogueFilter.archive) return options;
    final unknown = options.remove('unknown');
    final years = options.keys.toList()
      ..sort((a, b) => int.parse(b).compareTo(int.parse(a)));
    return {
      for (final year in years) year: options[year]!,
      'unknown': ?unknown,
    };
  }

  String _eventTypeLabel(String value) => switch (value) {
    'marathon' => '马拉松活动',
    'cheerful_carnival' => '欢乐嘉年华',
    'world_bloom' => 'World Bloom',
    _ => value,
  };

  void _resetCatalogSelection() {
    final collections = _collections;
    final story =
        collections.where((item) => item.id == _collectionId).firstOrNull ??
        collections.firstOrNull;
    _selectCollection(story);
  }

  void _selectCollection(StoryCollection? story, {bool reset = false}) {
    final changed = reset || _collectionId != story?.id;
    _collectionId = story?.id;
    final chapters = story == null
        ? const <StoryChapter>[]
        : _chaptersFor(story);
    if (changed) {
      _checkedChapterIds.clear();
      if (chapters.isNotEmpty) _checkedChapterIds.add(chapters.first.id);
    } else {
      _checkedChapterIds.retainAll(chapters.map((chapter) => chapter.id));
    }
  }

  void _setCatalogFilters({
    int? character,
    String? eventType,
    int? area,
    String? rarity,
    String? actionFilter,
    AreaDialogueFilter? actionMode,
    bool? greetByTime,
  }) {
    _update(() {
      if (character != null) _catalogCharacterFilter = character;
      if (eventType != null) _catalogEventTypeFilter = eventType;
      if (area != null) _catalogAreaFilter = area;
      if (rarity != null) _catalogRarityFilter = rarity;
      if (actionMode != null) _catalogActionMode = actionMode;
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

  List<StoryChapter> get _selectedChapters {
    final collection = _selectedCollection;
    if (collection == null) return const [];
    return _chaptersFor(collection)
        .where((chapter) => _checkedChapterIds.contains(chapter.id))
        .toList();
  }

  void _sourceChanged() => unawaited(_loadCatalog());

  Future<void> _loadCatalog({bool refresh = false}) async {
    final revision = ++_catalogRevision;
    _update(() {
      _catalogLoading = true;
      _catalogError = null;
    });
    try {
      final catalog = await CatalogService.load(refresh: refresh);
      if (!mounted || revision != _catalogRevision) return;
      _update(() {
        _catalog = catalog;
        _eventTitles = {
          for (final story in catalog.eventStories)
            for (final chapter in story.chapters)
              chapter.displayName:
                  '#${story.eventNumber} ${story.displayTitle}',
        };
        _refreshLegacyLabels();
        _resetCatalogSelection();
      });
    } catch (error) {
      if (mounted && revision == _catalogRevision) {
        _update(() => _catalogError = error);
      }
    } finally {
      if (mounted && revision == _catalogRevision) {
        _update(() => _catalogLoading = false);
      }
    }
  }

  void _selectCategory(StoryCategory category) {
    _update(() {
      _category = category;
      _catalogSearch = '';
      _catalogSearchController.clear();
      _catalogCharacterFilter = 0;
      _catalogEventTypeFilter = '';
      _catalogAreaFilter = 0;
      _catalogRarityFilter = '';
      _catalogActionMode = AreaDialogueFilter.type;
      _catalogActionFilter = '';
      _areaRange = const AreaDialogueRange();
      _catalogGreetByTime = false;
      _selectCollection(_collections.firstOrNull, reset: true);
    });
  }
}
