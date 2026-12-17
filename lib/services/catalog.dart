part of '../services.dart';

class CatalogService {
  // Older snapshots stored the collection and episode but no event number.
  static Future<Map<String, String>> cachedEventTitles(
    Set<String> missing,
  ) async {
    final titles = <String, String>{};
    if (missing.isEmpty) return titles;
    try {
      final directory = await StorageRoot.directory();
      for (final source in await DownloadSourceService.cached()) {
        final base = '${directory.path}/catalog/${source.cacheKey}';
        final events = await _readValidCache(File('${base}_events.json'));
        final stories = await _readValidCache(
          File('${base}_eventStories.json'),
        );
        if (events == null || stories == null) continue;
        final catalog = StoryCatalog.fromJson(
          events: jsonDecode(events.replaceFirst('\uFEFF', '')) as List,
          eventStories: jsonDecode(stories.replaceFirst('\uFEFF', '')) as List,
          unitStories: const [],
          specialStories: const [],
          source: source,
        );
        for (final entry in catalog.eventTitles.entries) {
          if (missing.contains(entry.key)) {
            titles.putIfAbsent(entry.key, () => entry.value);
          }
        }
        if (titles.length == missing.length) break;
      }
    } catch (_) {
      // Project access must not depend on optional catalog data.
    }
    return titles;
  }

  static const _sourceTypes = [
    'events',
    'eventStories',
    'worldBlooms',
    'unitStories',
    'specialStories',
    'cards',
    'cardEpisodes',
    'actionSets',
    'areas',
    'character2ds',
    'systemLive2ds',
  ];

  static Future<StoryCatalog> load({
    bool refresh = false,
    StoryDataSource? source,
  }) async {
    if (source != null) return _loadCatalog(source, refresh: refresh);
    final candidates = await DownloadSourceService.ordered(refresh: refresh);
    Object? lastError;
    for (final candidate in candidates) {
      try {
        return await _loadCatalog(candidate, refresh: refresh);
      } catch (error, stackTrace) {
        unawaited(
          ErrorLogService.record(
            error,
            stackTrace,
            operation: 'catalog.sourceFailed',
          ),
        );
        lastError = Exception('${candidate.name}：$error');
      }
    }
    throw lastError ?? FormatException(UiText.catalog1);
  }

  static Future<StoryCatalog> _loadCatalog(
    StoryDataSource selectedSource, {
    required bool refresh,
  }) async {
    final optionalConditions =
        _loadSource(
              name: 'releaseConditions.json',
              url: selectedSource.indexUrl('releaseConditions'),
              refresh: refresh,
              cacheKey: selectedSource.cacheKey,
            )
            .then((text) {
              final decoded = jsonDecode(text.replaceFirst('\uFEFF', ''));
              return decoded is List ? decoded : const <dynamic>[];
            })
            .catchError((Object _) => const <dynamic>[]);
    final loaded = await Future.wait(
      _sourceTypes.map((type) async {
        final name = '$type.json';
        final text = await _loadSource(
          name: name,
          url: selectedSource.indexUrl(type),
          refresh: refresh,
          cacheKey: selectedSource.cacheKey,
        );
        return MapEntry(name, text);
      }),
    );
    final values = <String, List<dynamic>>{};
    for (final entry in loaded) {
      final decoded = jsonDecode(entry.value.replaceFirst('\uFEFF', ''));
      if (decoded is! List) {
        throw FormatException(uiMessages.catalog2(entry.key));
      }
      values[entry.key] = decoded;
    }

    return StoryCatalog.fromJson(
      events: values['events.json'] ?? const [],
      eventStories: values['eventStories.json'] ?? const [],
      worldBlooms: values['worldBlooms.json'] ?? const [],
      unitStories: values['unitStories.json'] ?? const [],
      specialStories: values['specialStories.json'] ?? const [],
      cards: values['cards.json'] ?? const [],
      releaseConditions: await optionalConditions,
      actionSets: values['actionSets.json'] ?? const [],
      areas: values['areas.json'] ?? const [],
      character2ds: values['character2ds.json'] ?? const [],
      cardEpisodes: values['cardEpisodes.json'] ?? const [],
      systemLive2ds: values['systemLive2ds.json'] ?? const [],
      source: selectedSource,
    );
  }

  static Future<Map<String, String>> resolveFlashbackSources(
    Set<String> sources, {
    DownloadCancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final remaining = sources
        .where((source) => FlashbackAnalysis.eventSource(source) != null)
        .toSet();
    if (remaining.isEmpty) return {};
    const types = ['events', 'eventStories', 'actionSets', 'releaseConditions'];
    final resolved = <String, String>{};
    final directory = await StorageRoot.directory();

    Future<void> resolve(
      StoryDataSource source, {
      required bool cachedOnly,
    }) async {
      final tables = await Future.wait(
        types.map((type) async {
          try {
            final text = cachedOnly
                ? await _readValidCache(
                    File(
                      '${directory.path}/catalog/${source.cacheKey}_$type.json',
                    ),
                  )
                : await loadRaw(
                    name: '$type.json',
                    url: source.indexUrl(type),
                    cacheKey: source.cacheKey,
                    refresh: true,
                    cancellationToken: cancellationToken,
                  );
            final data = text == null
                ? null
                : jsonDecode(text.replaceFirst('\uFEFF', ''));
            return data is List ? data : const <dynamic>[];
          } on DownloadCancelledException {
            rethrow;
          } catch (_) {
            return const <dynamic>[];
          }
        }),
      );
      cancellationToken?.throwIfCancelled();
      final found = resolveFlashbackEvents(
        remaining,
        events: tables[0],
        eventStories: tables[1],
        actionSets: tables[2],
        releaseConditions: tables[3],
      );
      resolved.addAll(found);
      remaining.removeAll(found.keys);
    }

    for (final source in DownloadSourceService.known) {
      cancellationToken?.throwIfCancelled();
      await resolve(source, cachedOnly: true);
      if (remaining.isEmpty) return resolved;
    }
    for (final source in await DownloadSourceService.ordered()) {
      cancellationToken?.throwIfCancelled();
      await resolve(source, cachedOnly: false);
      if (remaining.isEmpty) break;
    }
    return resolved;
  }

  static Future<String> loadRaw({
    required String name,
    required String url,
    bool refresh = false,
    String? cacheKey,
    DownloadCancellationToken? cancellationToken,
  }) => _loadSource(
    name: name,
    url: url,
    refresh: refresh,
    cacheKey: cacheKey,
    cancellationToken: cancellationToken,
  );

  static bool isJsonDocument(String content) {
    try {
      jsonDecode(content.replaceFirst('\uFEFF', ''));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<String> _loadSource({
    required String name,
    required String url,
    required bool refresh,
    String? cacheKey,
    DownloadCancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final directory = await StorageRoot.directory();
    final cacheDirectory = Directory('${directory.path}/catalog');
    await cacheDirectory.create(recursive: true);
    final prefix = cacheKey == null || cacheKey.isEmpty ? '' : '${cacheKey}_';
    final file = File('${cacheDirectory.path}/$prefix$name');

    if (!refresh) {
      final cached = await _readValidCache(file);
      if (cached != null) return cached;
    }

    try {
      final content = await FileService.fetchText(
        url,
        cancellationToken: cancellationToken,
      );
      cancellationToken?.throwIfCancelled();
      if (!isJsonDocument(content)) {
        throw FormatException(UiText.catalog3);
      }
      await file.writeAsString(content, flush: true);
      return content;
    } on DownloadCancelledException {
      rethrow;
    } catch (error) {
      final cached = await _readValidCache(file);
      if (cached != null) return cached;
      throw Exception(uiMessages.catalog4(name, '$error'));
    }
  }

  static Future<String?> _readValidCache(File file) async {
    if (!await file.exists()) return null;
    try {
      final content = await file.readAsString();
      if (isJsonDocument(content)) return content;
    } catch (_) {
      // A damaged cache should be discarded and fetched again.
    }
    try {
      await file.delete();
    } catch (_) {
      // A read-only cache must not prevent a network refresh attempt.
    }
    return null;
  }
}
