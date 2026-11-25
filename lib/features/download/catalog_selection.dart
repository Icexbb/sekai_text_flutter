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
    _update(() {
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

  void _sourceChanged() => unawaited(_loadCatalog());

  Future<void> _loadCatalog({bool refresh = false}) async {
    final revision = ++_catalogRevision;
    _update(() {
      _catalogLoading = true;
      _message = refresh ? '正在刷新故事目录…' : '正在加载故事目录…';
    });
    try {
      final catalog = await CatalogService.load(refresh: refresh);
      if (!mounted || revision != _catalogRevision) return;
      _update(() {
        final previousStory = _collectionId;
        final previousChapter = _chapterId;
        _catalog = catalog;
        final collections = _collections;
        final story =
            collections.where((item) => item.id == previousStory).firstOrNull ??
            collections.firstOrNull;
        final chapters = story == null
            ? const <StoryChapter>[]
            : _chaptersFor(story);
        _collectionId = story?.id;
        _chapterId =
            (chapters.where((item) => item.id == previousChapter).firstOrNull ??
                    chapters.firstOrNull)
                ?.id;
        _message = null;
      });
    } catch (error) {
      if (mounted && revision == _catalogRevision) {
        _update(() => _message = '故事目录加载失败：$error');
      }
    } finally {
      if (mounted && revision == _catalogRevision) {
        _update(() => _catalogLoading = false);
      }
    }
  }

  void _selectCategory(StoryCategory category) {
    final collections =
        _catalog?.forCategory(category) ?? const <StoryCollection>[];
    _update(() {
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
}
