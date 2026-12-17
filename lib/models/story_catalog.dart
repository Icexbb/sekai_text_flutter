part of '../models.dart';

class StoryOrigin {
  const StoryOrigin(this.fileName, this.label, this.eventTitle);

  final String fileName;
  final String label;
  final String? eventTitle;
  static final _legacy = RegExp(
    r'^([^-]+-.+?-(?:(?:第\d+章)?第\d+话|对话\d+|语音\d+|前篇|后篇))-(.+\.json)$',
  );

  factory StoryOrigin.resolve(
    String name, {
    String label = '',
    String? eventTitle,
  }) {
    final match = label.isEmpty ? _legacy.firstMatch(name) : null;
    if (match != null &&
        StoryCategory.values.any((c) => match[1]!.startsWith('${c.label}-'))) {
      return StoryOrigin(match[2]!, match[1]!, eventTitle);
    }
    return StoryOrigin(name, label, eventTitle);
  }

  String get category =>
      label.isEmpty ? SourceText.storyCatalog1 : label.split('-').first;
  String get displayCategory => localizeLabel(category);
  String get headline {
    final first = label.indexOf('-');
    final last = label.lastIndexOf('-');
    if (first < 1 || last <= first) return '';
    final collection = label.substring(first + 1, last);
    var episode = label.substring(last + 1);
    if (category == StoryCategory.character.label) {
      episode = switch (episode) {
        '第01话' || '第1话' => UiText.storyCatalog2,
        '第02话' || '第2话' => UiText.storyCatalog3,
        _ => episode,
      };
    }
    episode = episode.replaceFirstMapped(
      RegExp(r'第0*(\d+)话'),
      (m) => uiMessages.storyCatalog4('${m[1]}'),
    );
    if (uiMessages.localeName != 'zh') {
      episode = episode
          .replaceFirstMapped(
            RegExp(r'^第(\d+)章'),
            (m) => '${uiMessages.chapterChecklist1(m[1]!)} · ',
          )
          .replaceFirstMapped(
            RegExp(r'^对话(\d+)'),
            (m) => uiMessages.storyCatalog11(m[1]!),
          )
          .replaceFirstMapped(
            RegExp(r'^语音(\d+)'),
            (m) => uiMessages.storyCatalog12(m[1]!),
          );
    }
    return '${eventTitle ?? localizeLabel(collection)} $episode';
  }
}

class StoryChapter {
  const StoryChapter({
    required this.id,
    required this.title,
    required this.assetName,
    required this.url,
    required this.fileName,
    this.storyLabel = '',
    this.scenarioId = '',
    this.characterIds = const [],
    this.areaId = 0,
    this.areaName = '',
    this.rarity = '',
    this.scriptId = '',
    this.actionSetType = '',
    this.isNextGrade = false,
    this.isBaseArea = false,
    this.archivePublishedAt = 0,
    this.releaseConditionId = 0,
    this.areaDialogue,
    this.mainChapterNumber,
    this.mainEpisodeNumber,
    this.generatedContent,
    this.voiceId = '',
  });

  final String id;
  final String title;
  String get displayTitle {
    final prefix = RegExp(r'^第 (\d+) 话 · (.*)$').firstMatch(title);
    return prefix == null
        ? localizeLabel(title)
        : uiMessages.storyCatalog32(prefix[1]!, localizeLabel(prefix[2]!));
  }

  final String assetName;
  final String url;
  final String fileName;
  final String storyLabel;
  String get displayName =>
      storyLabel.isEmpty ? fileName : '$storyLabel-$fileName';
  final String scenarioId;
  final List<int> characterIds;
  final int areaId;
  final String areaName;
  final String rarity;
  final String scriptId;
  final String actionSetType;
  final bool isNextGrade;
  final bool isBaseArea;
  final int archivePublishedAt;
  final int releaseConditionId;
  final AreaDialogue? areaDialogue;
  final int? mainChapterNumber;
  final int? mainEpisodeNumber;
  final String? generatedContent;
  final String voiceId;
}

class StoryCollection {
  const StoryCollection({
    required this.id,
    required this.title,
    required this.category,
    required this.chapters,
    this.characterIds = const [],
    this.eventType = '',
    this.eventNumber,
    this.artworkBundle = '',
    this.hasTrainedArtwork = false,
    this.startAt,
    this.releaseAt,
    this.endAt,
    this.cardTitle = '',
  });

  final String id;
  final String title;
  final StoryCategory category;
  final List<StoryChapter> chapters;
  final List<int> characterIds;
  final String eventType;
  final int? eventNumber;
  static const eventGroupSize = 50;

  int? get eventId =>
      category == StoryCategory.event ? int.tryParse(id.split(':').last) : null;

  String get displayTitle {
    final number = eventNumber;
    final id = eventId;
    if (number == null || id == null) return localizeLabel(title);
    final prefix = RegExp(
      r'^\s*(?:(?:#\s*'
      '$number'
      r'|活动\s*ID\s*'
      '$id'
      r')\s*[·・]\s*)+',
    );
    final name = title.replaceFirst(prefix, '');
    return name.isEmpty ? title : name;
  }

  String get catalogLabel {
    final number = eventNumber;
    if (number == null) return title;
    final id = eventId;
    return [
      '# $number',
      if (id != null && id > 0 && id != number)
        sourceMessages.storyCatalog5('$id'),
      displayTitle,
    ].join(' · ');
  }

  int? get eventGroupStart {
    final number = eventNumber;
    return number == null
        ? null
        : ((number - 1) ~/ eventGroupSize) * eventGroupSize + 1;
  }

  final String artworkBundle;
  final bool hasTrainedArtwork;
  final DateTime? startAt;
  final DateTime? releaseAt;
  final DateTime? endAt;
  final String cardTitle;

  String? get cardNumber =>
      category == StoryCategory.character ? id.split(':').last : null;

  String get cardRarity => chapters.firstOrNull?.rarity ?? '';
}

class _GreetBucket {
  _GreetBucket({required this.key, required this.title, required this.sortKey});

  final String key;
  final String title;
  int sortKey;
  final List<StoryChapter> chapters = [];
}

class _GreetGroupInfo {
  const _GreetGroupInfo({required this.key, required this.title});

  final String key;
  final String title;
}

class StoryCatalog {
  const StoryCatalog({
    required this.mainStories,
    required this.eventStories,
    required this.specialStories,
    this.characterStories = const [],
    this.areaStories = const [],
    this.greetStories = const [],
    this.greetTimeStories = const [],
    this.source = StoryDataSource.sekaiBest,
    required this.updatedAt,
  });

  final List<StoryCollection> mainStories;
  final List<StoryCollection> eventStories;
  Map<String, String> get eventTitles => {
    for (final story in eventStories)
      for (final chapter in story.chapters)
        chapter.displayName: '#${story.eventNumber} ${story.displayTitle}',
  };
  final List<StoryCollection> specialStories;
  final List<StoryCollection> characterStories;
  final List<StoryCollection> areaStories;
  final List<StoryCollection> greetStories;
  final List<StoryCollection> greetTimeStories;
  final StoryDataSource source;
  final DateTime updatedAt;

  List<StoryCollection> forCategory(StoryCategory category) =>
      switch (category) {
        StoryCategory.main => mainStories,
        StoryCategory.event => eventStories,
        StoryCategory.special => specialStories,
        StoryCategory.character => characterStories,
        StoryCategory.area => areaStories,
        StoryCategory.greet => greetStories,
      };

  List<StoryCollection> forGreetSort({bool byTime = false}) =>
      byTime ? greetTimeStories : greetStories;

  // Resolve old download names without changing paths held by background tasks.
  Map<String, String> legacyDownloadLabels(Iterable<String> names) {
    final pattern = RegExp(
      r'^(mainStory|eventStory|specialStory|card|area_\d+|greet)_(?:source_[a-f0-9]+|sekai_best|haruki_neo)_(.+)\.json$',
    );
    final pending = <String, List<String>>{};
    final prefixes = <String>{};
    for (final name in names) {
      final match = pattern.firstMatch(name);
      if (match != null) {
        prefixes.add(match[1]!.split('_').first);
        (pending['${match[1]}_${match[2]}'] ??= []).add(name);
      }
    }
    final labels = <String, String>{};
    if (pending.isEmpty) return labels;
    final unsafe = RegExp(r'[^A-Za-z0-9.-]+');
    for (final category in StoryCategory.values) {
      final prefix = switch (category) {
        StoryCategory.main => 'mainStory',
        StoryCategory.event => 'eventStory',
        StoryCategory.special => 'specialStory',
        StoryCategory.character => 'card',
        StoryCategory.area => 'area',
        StoryCategory.greet => 'greet',
      };
      if (!prefixes.contains(prefix)) continue;
      for (final story in forCategory(category)) {
        for (final chapter in story.chapters) {
          final asset = chapter.assetName;
          final scenario = chapter.scenarioId;
          final key = switch (category) {
            StoryCategory.main ||
            StoryCategory.event ||
            StoryCategory.special => '${prefix}_${asset}_$scenario',
            StoryCategory.character =>
              'card_${story.artworkBundle}-${story.id.split(':').last}-${asset}_$scenario',
            StoryCategory.area =>
              'area_${chapter.id.split(':')[1]}_${asset}_$scenario',
            StoryCategory.greet =>
              'greet_${chapter.characterIds.first}-${asset}_${chapter.id.split(':').last}-$scenario',
          };
          final matches = pending.remove(key.replaceAll(unsafe, '_'));
          if (matches == null) continue;
          for (final name in matches) {
            labels[name] = chapter.displayName;
          }
          if (pending.isEmpty) return labels;
        }
      }
    }
    return labels;
  }

  factory StoryCatalog.fromJson({
    required List<dynamic> events,
    required List<dynamic> eventStories,
    required List<dynamic> unitStories,
    required List<dynamic> specialStories,
    List<dynamic> cards = const [],
    List<dynamic> actionSets = const [],
    List<dynamic> releaseConditions = const [],
    List<dynamic> areas = const [],
    List<dynamic> character2ds = const [],
    List<dynamic> cardEpisodes = const [],
    List<dynamic> worldBlooms = const [],
    List<dynamic> systemLive2ds = const [],
    StoryDataSource source = StoryDataSource.sekaiBest,
  }) {
    final main = <StoryCollection>[];
    final sortedUnits = _mapList(unitStories)
      ..sort((a, b) => _intValue(a['seq']).compareTo(_intValue(b['seq'])));
    for (final unit in sortedUnits) {
      final unitName =
          _unitNames['${unit['unit']}'] ??
          sourceMessages.projectSnapshot2(
            '${unit['unit'] ?? SourceText.storyCatalog6}',
          );
      final assetName = '${unit['assetbundleName'] ?? unit['unit'] ?? ''}';
      final chapters = <StoryChapter>[];
      final chapterGroups = _mapList(unit['chapters']);
      for (final (chapterIndex, group) in chapterGroups.indexed) {
        final chapterAssetName = '${group['assetbundleName'] ?? assetName}'
            .trim();
        var episodeNumber = 0;
        for (final episode in _mapList(group['episodes'])) {
          final scenarioId = '${episode['scenarioId'] ?? ''}';
          if (scenarioId.isEmpty) continue;
          episodeNumber++;
          chapters.add(
            _chapter(
              id: 'main:$assetName:$scenarioId',
              title: '${episode['title'] ?? scenarioId}',
              assetName: chapterAssetName,
              scenarioId: scenarioId,
              url: source.unitStoryUrl(chapterAssetName, scenarioId),
              category: StoryCategory.main,
              collection: unitName,
              episode: sourceMessages.storyCatalog7(
                '${chapterIndex + 1}',
                _episodeLabel(episodeNumber),
              ),
              mainChapterNumber: chapterIndex + 1,
              mainEpisodeNumber: episodeNumber,
            ),
          );
        }
      }
      if (chapters.isNotEmpty) {
        main.add(
          StoryCollection(
            id: 'main:$assetName',
            title: unitName,
            category: StoryCategory.main,
            chapters: chapters,
          ),
        );
      }
    }

    final eventMetadata = <String, Map<String, dynamic>>{
      for (final event in _mapList(events)) '${event['id']}': event,
    };
    final eventStoriesByEventId = <String, Map<String, dynamic>>{
      for (final story in _mapList(eventStories))
        '${story['eventId'] ?? story['id']}': story,
    };
    final eventStoryIdsByEventId = <String, int>{
      for (final story in _mapList(eventStories))
        '${story['eventId'] ?? story['id']}': _intValue(story['id']),
    };
    final worldBloomCharactersByEvent = <String, List<int>>{};
    for (final chapter in _mapList(worldBlooms)) {
      if ('${chapter['worldBloomChapterType'] ?? ''}' != 'game_character') {
        continue;
      }
      final eventId = '${chapter['eventId'] ?? ''}';
      final characterId = _canonicalCharacterId(
        _intValue(chapter['gameCharacterId']),
      );
      if (eventId.isEmpty || characterId <= 0) continue;
      final characters = worldBloomCharactersByEvent.putIfAbsent(
        eventId,
        () => [],
      );
      if (!characters.contains(characterId)) characters.add(characterId);
    }
    final activity = <StoryCollection>[];
    for (final entry in eventMetadata.entries) {
      final metadata = entry.value;
      final eventName = '${metadata['name'] ?? ''}'.trim();
      final eventTitle = eventName.isEmpty
          ? sourceMessages.storyCatalog8(entry.key)
          : eventName;
      final story = eventStoriesByEventId[entry.key];
      final assetName =
          '${story?['assetbundleName'] ?? story?['assetBundleName'] ?? metadata['assetbundleName'] ?? metadata['assetBundleName'] ?? ''}';
      final eventType = '${metadata['eventType'] ?? ''}'.trim();
      final bannerCharacterId = _canonicalCharacterId(
        _intValue(story?['bannerGameCharacterUnitId']),
      );
      final eventCharacterIds = eventType == 'world_bloom'
          ? worldBloomCharactersByEvent[entry.key] ?? const <int>[]
          : bannerCharacterId > 0
          ? [bannerCharacterId]
          : const <int>[];
      final chapters = <StoryChapter>[];
      for (final episode in _mapList(story?['eventStoryEpisodes'])) {
        final scenarioId = '${episode['scenarioId'] ?? ''}';
        if (scenarioId.isEmpty || assetName.isEmpty) continue;
        chapters.add(
          _chapter(
            id: 'event:$assetName:$scenarioId',
            title: _episodeTitle(episode, scenarioId),
            assetName: assetName,
            scenarioId: scenarioId,
            url: source.eventStoryUrl(assetName, scenarioId),
            category: StoryCategory.event,
            collection: eventTitle,
            episode: _episodeLabel(chapters.length + 1, episode['episodeNo']),
            characterIds: eventCharacterIds,
          ),
        );
      }
      if (chapters.isNotEmpty) {
        activity.add(
          StoryCollection(
            id: 'event:${entry.key}',
            title: eventTitle,
            category: StoryCategory.event,
            chapters: chapters,
            characterIds: eventCharacterIds,
            eventType: eventType,
            artworkBundle:
                '${metadata['assetbundleName'] ?? metadata['assetBundleName'] ?? ''}',
          ),
        );
      }
    }
    int activitySortKey(StoryCollection collection) {
      final eventId = _numericId(collection.id);
      return eventStoryIdsByEventId['$eventId'] ?? eventId;
    }

    activity.sort((a, b) => activitySortKey(a).compareTo(activitySortKey(b)));
    for (var index = 0; index < activity.length; index++) {
      final collection = activity[index];
      activity[index] = StoryCollection(
        id: collection.id,
        title: collection.title,
        category: collection.category,
        chapters: collection.chapters,
        characterIds: collection.characterIds,
        eventType: collection.eventType,
        eventNumber: index + 1,
        artworkBundle: collection.artworkBundle,
      );
    }
    activity.sort((a, b) => activitySortKey(b).compareTo(activitySortKey(a)));

    final specialCollections = <StoryCollection>[];
    for (final story in _mapList(specialStories)) {
      final parentAssetName = '${story['assetbundleName'] ?? ''}';
      final title = '${story['title'] ?? parentAssetName}'.trim();
      final chapters = <StoryChapter>[];
      for (final episode in _mapList(story['episodes'])) {
        final scenarioId = '${episode['scenarioId'] ?? ''}';
        final episodeAssetName = '${episode['assetbundleName'] ?? ''}'.trim();
        final assetName = source.name == StoryDataSource.sekaiBest.name
            ? parentAssetName
            : (episodeAssetName.isEmpty ? parentAssetName : episodeAssetName);
        if (scenarioId.isEmpty || assetName.isEmpty) continue;
        chapters.add(
          _chapter(
            id: 'special:$assetName:$scenarioId',
            title: '${episode['title'] ?? scenarioId}',
            assetName: assetName,
            scenarioId: scenarioId,
            url: source.specialStoryUrl(assetName, scenarioId),
            category: StoryCategory.special,
            collection: title.isEmpty ? assetName : title,
            episode: _episodeLabel(
              chapters.length + 1,
              episode['episodeNo'] ?? episode['seq'],
            ),
          ),
        );
      }
      if (chapters.isNotEmpty) {
        final storyId = '${story['id'] ?? parentAssetName}'.trim();
        specialCollections.add(
          StoryCollection(
            id: 'special:$storyId',
            title: title.isEmpty ? storyId : title,
            category: StoryCategory.special,
            chapters: chapters,
            startAt: _catalogTime(story['startAt']),
            endAt: _catalogTime(story['endAt']),
          ),
        );
      }
    }
    specialCollections.sort(
      (a, b) => _numericId(a.id).compareTo(_numericId(b.id)),
    );

    final episodesByCardId = <String, List<Map<String, dynamic>>>{};
    for (final episode in _mapList(cardEpisodes)) {
      final cardId = '${episode['cardId'] ?? ''}';
      if (cardId.isNotEmpty) {
        episodesByCardId.putIfAbsent(cardId, () => []).add(episode);
      }
    }
    final cardRows = _mapList(cards);
    cardRows.sort((a, b) => _intValue(a['id']).compareTo(_intValue(b['id'])));
    final characterStories = <StoryCollection>[];
    for (final card in cardRows) {
      if ('${card['assetbundleName'] ?? ''}'.isEmpty) continue;
      final characterId = _canonicalCharacterId(_intValue(card['characterId']));
      final chapters = _cardChapters(
        card: card,
        prefix: 'card',
        episodes: episodesByCardId['${card['id']}'],
        source: source,
      );
      if (characterId > 0 && chapters.isNotEmpty) {
        final cardId = '${card['id'] ?? ''}'.trim();
        characterStories.add(
          StoryCollection(
            id: 'character:$cardId',
            title: _cardStoryTitle(card, characterId),
            releaseAt: _catalogTime(card['releaseAt']),
            cardTitle: '${card['prefix'] ?? ''}'.trim(),
            category: StoryCategory.character,
            characterIds: [characterId],
            chapters: chapters,
            artworkBundle:
                '${card['assetbundleName'] ?? card['assetBundleName'] ?? ''}',
            hasTrainedArtwork: const [
              'rarity_3',
              'rarity_4',
            ].contains(card['cardRarityType']),
          ),
        );
      }
    }

    final areaNames = <int, String>{};
    final baseAreaIds = <int>{};
    for (final area in _mapList(areas)) {
      final id = _intValue(area['id']);
      final name = '${area['name'] ?? ''}'.trim();
      final subName = '${area['subName'] ?? ''}'.trim();
      if (id > 0 && name.isNotEmpty) {
        areaNames[id] = subName.isEmpty ? name : '$name $subName';
      }
      if (id > 0 && _boolValue(area['isBaseArea'])) {
        baseAreaIds.add(id);
      }
    }
    final character2dToCharacter = <int, int>{
      for (final character2d in _mapList(character2ds))
        if (_intValue(character2d['id']) > 0 &&
            _intValue(character2d['characterId']) > 0)
          _intValue(character2d['id']): _intValue(character2d['characterId']),
    };
    final actions = _mapList(actionSets);
    final areaMetadata = AreaDialogue._read(
      actions,
      releaseConditions,
      eventStories,
      events,
    );
    final areaChapters = <StoryChapter>[];
    for (final action in actions) {
      final scenarioId = '${action['scenarioId'] ?? ''}';
      final actionId = _intValue(action['id']);
      if (scenarioId.isEmpty || scenarioId == 'none' || actionId <= 0) continue;
      final areaId = _intValue(action['areaId']);
      if (areas.isNotEmpty && !areaNames.containsKey(areaId)) continue;
      final group = actionId ~/ 100;
      final characters = action['characterIds'] is List
          ? (action['characterIds'] as List)
                .map(_intValue)
                .map((id) => character2dToCharacter[id] ?? id)
                .map(_canonicalCharacterId)
                .toSet()
                .map(
                  (id) =>
                      _characterNames[id] ??
                      sourceMessages.storyCatalog9('$id'),
                )
                .join('·')
          : '';
      final characterIds = action['characterIds'] is List
          ? (action['characterIds'] as List)
                .map(_intValue)
                .map((id) => character2dToCharacter[id] ?? id)
                .map(_canonicalCharacterId)
                .where((id) => id > 0)
                .toSet()
                .toList()
          : const <int>[];
      final areaLabel =
          areaNames[areaId] ?? sourceMessages.storyCatalog10('$areaId');
      final url = source.actionSetUrl('group$group', scenarioId);
      areaChapters.add(
        StoryChapter(
          id: 'area:$actionId:$scenarioId',
          title: '$areaLabel · $characters',
          assetName: 'group$group',
          url: url,
          fileName: _sourceName(url),
          storyLabel: _storyLabel(
            category: StoryCategory.area,
            collection: areaLabel,
            episode: sourceMessages.storyCatalog11('$actionId'),
            scenarioId: scenarioId,
          ),
          scenarioId: scenarioId,
          characterIds: characterIds,
          areaId: areaId,
          areaName: areaLabel,
          scriptId: '${action['scriptId'] ?? ''}'.trim(),
          actionSetType: '${action['actionSetType'] ?? ''}'.trim(),
          isNextGrade: _boolValue(action['isNextGrade']),
          isBaseArea: baseAreaIds.contains(areaId),
          archivePublishedAt: _intValue(action['archivePublishedAt']),
          releaseConditionId: _intValue(action['releaseConditionId']),
          areaDialogue: areaMetadata[actionId],
        ),
      );
    }
    areaChapters.sort((a, b) => _numericId(a.id).compareTo(_numericId(b.id)));

    final areaGroups = <int, List<StoryChapter>>{};
    for (final chapter in areaChapters) {
      (areaGroups[chapter.areaId] ??= []).add(chapter);
    }

    final greetingsByCharacter = <int, List<StoryChapter>>{};
    final greetingsByTime = <String, _GreetBucket>{};
    for (var index = 0; index < systemLive2ds.length; index++) {
      final item = systemLive2ds[index];
      if (item is! Map) continue;
      final row = Map<String, dynamic>.from(item);
      final characterId = _canonicalCharacterId(_intValue(row['characterId']));
      final serif = '${row['serif'] ?? ''}'.trim();
      final voice = '${row['voice'] ?? ''}'.trim();
      final assetName = '${row['assetbundleName'] ?? ''}'.trim();
      if (characterId <= 0 || serif.isEmpty || voice.isEmpty) continue;
      final rowId = _intValue(row['id']) > 0 ? _intValue(row['id']) : index + 1;
      final encodedVoiceId = 'systemvoice:${source.cacheKey}:$assetName:$voice';
      final content = jsonEncode({
        'Snippets': [
          {'Action': 1, 'ReferenceIndex': 0},
        ],
        'TalkData': [
          {
            'WindowDisplayName': characterLabel(characterId),
            'Body': serif,
            'Voices': [
              {'VoiceId': encodedVoiceId},
            ],
            'WhenFinishCloseWindow': 0,
          },
        ],
      });
      final preview = serif.replaceAll(RegExp(r'\s+'), ' ');
      final shortPreview = preview.length > 32
          ? '${preview.substring(0, 32)}…'
          : preview;
      final publishedAt = _intValue(row['publishedAt']);
      final chapter = StoryChapter(
        id: 'greet:$characterId:$rowId',
        title: '$voice · $shortPreview',
        assetName: assetName,
        scenarioId: voice,
        url: '',
        fileName: _sourceName(voice),
        storyLabel: _storyLabel(
          category: StoryCategory.greet,
          collection: characterLabel(characterId),
          episode: sourceMessages.storyCatalog12('$rowId'),
          scenarioId: voice,
        ),
        characterIds: [characterId],
        archivePublishedAt: publishedAt,
        generatedContent: content,
        voiceId: voice,
      );
      greetingsByCharacter.putIfAbsent(characterId, () => []).add(chapter);
      final group = _greetGroupInfo(
        characterId: characterId,
        voice: voice,
        year: _greetYear(row, voice),
      );
      final bucket = greetingsByTime.putIfAbsent(
        group.key,
        () => _GreetBucket(
          key: group.key,
          title: group.title,
          sortKey: publishedAt > 0 ? publishedAt : index,
        ),
      );
      final sortKey = publishedAt > 0 ? publishedAt : index;
      if (sortKey > bucket.sortKey) bucket.sortKey = sortKey;
      bucket.chapters.add(chapter);
    }
    final greetStories = [
      for (final entry in greetingsByCharacter.entries)
        StoryCollection(
          id: 'greet:${entry.key}',
          title: characterLabel(entry.key),
          category: StoryCategory.greet,
          characterIds: [entry.key],
          chapters: entry.value
            ..sort(
              (a, b) => b.archivePublishedAt.compareTo(a.archivePublishedAt),
            ),
        ),
    ]..sort((a, b) => _numericId(a.id).compareTo(_numericId(b.id)));
    final greetTimeStories = greetingsByTime.values.toList()
      ..sort((a, b) => b.sortKey.compareTo(a.sortKey));
    final greetTimeCollections = [
      for (final bucket in greetTimeStories)
        StoryCollection(
          id: 'greet:time:${bucket.key}',
          title: bucket.title,
          category: StoryCategory.greet,
          chapters: bucket.chapters
            ..sort(
              (a, b) => b.archivePublishedAt.compareTo(a.archivePublishedAt),
            ),
        ),
    ];

    return StoryCatalog(
      mainStories: main,
      eventStories: activity,
      characterStories: characterStories,
      areaStories: [
        for (final id in areaGroups.keys.toList()..sort())
          StoryCollection(
            id: 'area:$id',
            title: areaGroups[id]!.first.areaName,
            category: StoryCategory.area,
            chapters: areaGroups[id]!,
          ),
      ],
      greetStories: greetStories,
      greetTimeStories: greetTimeCollections,
      specialStories: specialCollections,
      source: source,
      updatedAt: DateTime.now(),
    );
  }

  static StoryChapter _chapter({
    required String id,
    required String title,
    required String assetName,
    required String scenarioId,
    required String url,
    required StoryCategory category,
    required String collection,
    required String episode,
    List<int> characterIds = const [],
    int? mainChapterNumber,
    int? mainEpisodeNumber,
  }) {
    final storyLabel = _storyLabel(
      category: category,
      collection: collection,
      episode: episode,
      scenarioId: scenarioId,
    );
    return StoryChapter(
      id: id,
      title: title,
      assetName: assetName,
      url: url,
      fileName: _sourceName(url),
      storyLabel: storyLabel,
      scenarioId: scenarioId,
      characterIds: characterIds,
      mainChapterNumber: mainChapterNumber,
      mainEpisodeNumber: mainEpisodeNumber,
    );
  }

  static int _greetYear(Map<String, dynamic> row, String voice) {
    final raw = row['publishedAt'];
    var value = _intValue(raw);
    if (value >= 100000000000) {
      value = DateTime.fromMillisecondsSinceEpoch(
        value,
        isUtc: true,
      ).add(const Duration(hours: 9)).year;
    } else if (value >= 1000000000) {
      value = DateTime.fromMillisecondsSinceEpoch(
        value * 1000,
        isUtc: true,
      ).add(const Duration(hours: 9)).year;
    } else if (value < 1900 || value > 2100) {
      value = 0;
    }
    if (value > 0) return value;
    final parsed = DateTime.tryParse('${raw ?? ''}');
    if (parsed != null) {
      return parsed.toUtc().add(const Duration(hours: 9)).year;
    }
    final match = RegExp(r'(?:19|20)\d{2}').firstMatch(voice);
    return match == null ? 0 : int.tryParse(match.group(0)!) ?? 0;
  }

  static _GreetGroupInfo _greetGroupInfo({
    required int characterId,
    required String voice,
    required int year,
  }) {
    final lower = voice.toLowerCase();
    final suffix = year > 0 ? ' $year' : '';
    const seasons = {
      'spring': SourceText.storyCatalog13,
      'summer': SourceText.storyCatalog14,
      'autumn': SourceText.storyCatalog15,
      'winter': SourceText.storyCatalog16,
    };
    for (final entry in seasons.entries) {
      if (lower.contains(entry.key)) {
        return _GreetGroupInfo(
          key: 'season:${entry.key}:$year',
          title: '${entry.value}$suffix',
        );
      }
    }
    const holidays = {
      'newyear': SourceText.storyCatalog17,
      'setsubun': SourceText.storyCatalog18,
      'valentine': SourceText.storyCatalog19,
      'hinamatsuri': SourceText.storyCatalog20,
      'whiteday': SourceText.storyCatalog21,
      'aprilfool': SourceText.storyCatalog22,
      'tanabata': SourceText.storyCatalog23,
      'halloween': SourceText.storyCatalog24,
      'christmas': SourceText.storyCatalog25,
      'endofyear': SourceText.storyCatalog26,
    };
    for (final entry in holidays.entries) {
      if (lower.contains(entry.key)) {
        return _GreetGroupInfo(
          key: 'holiday:${entry.key}:$year',
          title: '${entry.value}$suffix',
        );
      }
    }
    if (lower.contains('birthday') || lower.contains('anniversary')) {
      final type = lower.contains('birthday') ? 'birthday' : 'anniversary';
      final title = lower.contains('birthday')
          ? SourceText.storyCatalog27
          : SourceText.storyCatalog28;
      return _GreetGroupInfo(
        key: 'celebrate:$type:$characterId:$year',
        title: '${characterLabel(characterId)}·$title$suffix',
      );
    }
    final token = lower
        .split(RegExp(r'[_\-\s]+'))
        .firstWhere((item) => item.isNotEmpty, orElse: () => 'system');
    return _GreetGroupInfo(
      key: 'other:$token:$year',
      title: year > 0
          ? sourceMessages.storyCatalog29(suffix)
          : SourceText.storyCatalog30,
    );
  }

  static String _cardStoryTitle(Map<String, dynamic> card, int characterId) {
    final cardId = '${card['id'] ?? ''}'.trim();
    final rarity = switch ('${card['cardRarityType'] ?? ''}') {
      'rarity_1' => '★ 1',
      'rarity_2' => '★ 2',
      'rarity_3' => '★ 3',
      'rarity_4' => '★ 4',
      'rarity_birthday' => SourceText.storyCatalog31,
      final value => value.replaceFirst('rarity_', ''),
    };
    final prefix = '${card['prefix'] ?? ''}'.trim();
    return [
      characterLabel(characterId),
      if (cardId.isNotEmpty) '# $cardId',
      if (rarity.isNotEmpty && prefix.isNotEmpty) '$rarity - $prefix',
      if (rarity.isNotEmpty && prefix.isEmpty) rarity,
      if (rarity.isEmpty && prefix.isNotEmpty) prefix,
    ].join(' · ');
  }

  static String _episodeTitle(Map<String, dynamic> episode, String fallback) {
    final title = '${episode['title'] ?? fallback}'.trim();
    final episodeNo = _intValue(episode['episodeNo']);
    return episodeNo > 0
        ? sourceMessages.storyCatalog32('$episodeNo', title)
        : title;
  }

  static List<StoryChapter> _cardChapters({
    required Map<String, dynamic> card,
    required String prefix,
    required StoryDataSource source,
    List<Map<String, dynamic>>? episodes,
  }) {
    final cardId = '${card['id'] ?? ''}';
    final characterId = _canonicalCharacterId(_intValue(card['characterId']));
    final assetName = '${card['assetbundleName'] ?? ''}';
    if (cardId.isEmpty || characterId <= 0 || assetName.isEmpty) return [];
    final character = _characterNames[characterId] ?? 'character$characterId';
    if (episodes != null && episodes.isNotEmpty) {
      final sortedEpisodes = List<Map<String, dynamic>>.from(episodes)
        ..sort((a, b) => _intValue(a['seq']).compareTo(_intValue(b['seq'])));
      return [
        for (final (index, episode) in sortedEpisodes.indexed)
          () {
            final scenarioId = '${episode['scenarioId'] ?? ''}'.trim();
            final episodeAsset = '${episode['assetbundleName'] ?? assetName}'
                .trim();
            if (scenarioId.isEmpty || episodeAsset.isEmpty) {
              return null;
            }
            final url = source.memberStoryUrl(episodeAsset, scenarioId);
            return StoryChapter(
              id: '$prefix:$cardId:$scenarioId',
              title: '${episode['title'] ?? '$character $scenarioId'}',
              assetName: episodeAsset,
              url: url,
              fileName: _sourceName(url),
              storyLabel: _storyLabel(
                category: StoryCategory.character,
                collection: _cardStoryTitle(card, characterId),
                episode: _episodeLabel(index + 1, episode['seq']),
                scenarioId: scenarioId,
              ),
              scenarioId: scenarioId,
              characterIds: [characterId],
              rarity: '${card['cardRarityType'] ?? ''}',
            );
          }(),
      ].whereType<StoryChapter>().toList();
    }
    return const <StoryChapter>[];
  }

  static String _episodeLabel(int fallback, [Object? number]) {
    final value = _intValue(number);
    return sourceMessages.storyCatalog4(
      (value > 0 ? value : fallback).toString().padLeft(2, '0'),
    );
  }

  static String _sourceName(String source) {
    final name = Uri.tryParse(source)?.pathSegments.lastOrNull ?? source;
    final stem = name
        .trim()
        .replaceAll(RegExp(r'[\x00-\x1f<>:"/\\|?*]'), '_')
        .replaceFirst(RegExp(r'\.[^.]+$'), '');
    return '$stem.json';
  }

  static String _storyLabel({
    required StoryCategory category,
    required String collection,
    required String episode,
    required String scenarioId,
  }) {
    String clean(String value) =>
        value.trim().replaceAll(RegExp(r'[\x00-\x1f<>:"/\\|?*]'), '_');
    final suffix = '-$episode-${_sourceName(scenarioId)}';
    final prefix = '${category.label}-';
    var remaining = 230 - utf8.encode(prefix + suffix).length;
    final name = StringBuffer();
    for (final rune in clean(collection).runes) {
      remaining -= utf8.encode(String.fromCharCode(rune)).length;
      if (remaining < 0) break;
      name.writeCharCode(rune);
    }
    return '$prefix$name-$episode';
  }

  static List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return <Map<String, dynamic>>[];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static DateTime? _catalogTime(dynamic value) {
    final milliseconds = _intValue(value);
    if (milliseconds <= 0 || milliseconds > 8640000000000000) return null;
    return DateTime.fromMillisecondsSinceEpoch(milliseconds);
  }

  static int _intValue(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  static bool _boolValue(dynamic value) =>
      value == true ||
      value == 1 ||
      '$value'.trim().toLowerCase() == 'true' ||
      '$value'.trim() == '1';

  static int _numericId(String value) {
    final match = RegExp(r':(\d+)').firstMatch(value);
    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }

  static int _canonicalCharacterId(int id) => id >= 27 && id <= 31 ? 21 : id;

  static String characterLabel(int id) =>
      _characterDisplayNames[_canonicalCharacterId(id)] ??
      sourceMessages.storyCatalog9('$id');

  static const _unitNames = <String, String>{
    'light_sound': 'Leo/need',
    'idol': 'MORE MORE JUMP！',
    'street': 'Vivid BAD SQUAD',
    'theme_park': 'ワンダーランズ×ショウタイム',
    'school_refusal': SourceText.storyCatalog33,
    'piapro': 'VIRTUAL SINGER',
  };

  static const _characterNames = <int, String>{
    1: 'ichika',
    2: 'saki',
    3: 'honami',
    4: 'shiho',
    5: 'minori',
    6: 'haruka',
    7: 'airi',
    8: 'shizuku',
    9: 'kohane',
    10: 'an',
    11: 'akito',
    12: 'touya',
    13: 'tsukasa',
    14: 'emu',
    15: 'nene',
    16: 'rui',
    17: 'kanade',
    18: 'mafuyu',
    19: 'ena',
    20: 'mizuki',
    21: 'miku',
    22: 'rin',
    23: 'len',
    24: 'luka',
    25: 'meiko',
    26: 'kaito',
  };

  static const _characterDisplayNames = <int, String>{
    1: '星乃一歌',
    2: '天马咲希',
    3: '望月穗波',
    4: '日野森志步',
    5: '花里实乃理',
    6: '桐谷遥',
    7: '桃井爱莉',
    8: '日野森雫',
    9: '小豆泽心羽',
    10: '白石杏',
    11: '东云彰人',
    12: '青柳冬弥',
    13: '天马司',
    14: '凤笑梦',
    15: '草薙宁宁',
    16: '神代类',
    17: '宵崎奏',
    18: '朝比奈真冬',
    19: '东云绘名',
    20: '晓山瑞希',
    21: '初音未来',
    22: '镜音铃',
    23: '镜音连',
    24: '巡音流歌',
    25: 'MEIKO',
    26: 'KAITO',
  };
}
