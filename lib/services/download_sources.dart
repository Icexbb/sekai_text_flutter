part of '../services.dart';

class DownloadSourceService {
  static const _manifest = 'https://v.xbb.moe/files/sekai-tools/source.json';
  static Future<List<StoryDataSource>>? _discovery;
  static Future<List<StoryDataSource>>? _ranking;
  static DateTime? _rankedAt;
  static List<StoryDataSource>? _known;
  static List<StoryDataSource> get known => _known ?? StoryDataSource.presets;

  static Future<File> _manifestFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/catalog/sources.json');
  }

  static Future<List<StoryDataSource>> cached() async {
    if (_known case final sources?) return sources;
    try {
      return parseManifest(await (await _manifestFile()).readAsString());
    } on Exception {
      return StoryDataSource.presets;
    }
  }

  static final setting = ValueNotifier<String>(StoryDataSource.automatic);

  static Future<List<StoryDataSource>> available({bool refresh = false}) {
    if (refresh) _discovery = null;
    return _discovery ??= _discover().then((sources) => _known = sources);
  }

  static Future<List<StoryDataSource>> _discover() async {
    File? saved;
    try {
      saved = await _manifestFile();
    } on Exception {
      // Discovery still works when the persistent catalog is unavailable.
    }
    try {
      final bytes = await FileService._fetchBytes(
        _manifest,
        maxBytes: 256 * 1024,
        timeout: const Duration(seconds: 4),
      );
      final manifest = utf8.decode(bytes);
      final sources = parseManifest(manifest);
      try {
        await saved?.parent.create(recursive: true);
        await saved?.writeAsString(manifest, flush: true);
      } on FileSystemException {
        // Keep the live sources available for the current session.
      }
      return sources;
    } catch (_) {
      if (saved != null) {
        try {
          return parseManifest(await saved.readAsString());
        } on Exception {
          // Start with the built-in sources when no usable copy is available.
        }
      }
      return StoryDataSource.presets;
    }
  }

  static List<StoryDataSource> parseManifest(String content) {
    final decoded = jsonDecode(content.replaceFirst('\uFEFF', ''));
    final sources = <String, StoryDataSource>{
      for (final source in StoryDataSource.presets) source.name: source,
    };
    if (decoded is! List) return sources.values.toList();
    for (final data in decoded.whereType<Map>().take(16)) {
      String read(String key) =>
          data[key] is String ? (data[key] as String).trim() : '';
      bool isHttps(String value) {
        final uri = Uri.tryParse(value);
        return uri != null &&
            uri.scheme == 'https' &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty;
      }

      bool path(String value, List<String> placeholders) =>
          !value.startsWith('/') &&
          !value.contains('..') &&
          RegExp(r'^[A-Za-z0-9_./{}-]+$').hasMatch(value) &&
          placeholders.every(value.contains);

      final name = read('SourceName');
      final index = read('SourceTemplate');
      final root = read('StorageBaseUrl');
      final action = read('ActionSetTemplate');
      final member = read('MemberStoryTemplate');
      final event = read('EventStoryTemplate');
      final special = read('SpecialStoryTemplate');
      final unit = read('UnitStoryTemplate');
      final banner = read('EventBannerUrl');
      if (name.isEmpty ||
          name.length > 80 ||
          name == StoryDataSource.automatic ||
          !isHttps(index.replaceAll('{type}', 'events')) ||
          !index.contains('{type}') ||
          !isHttps(root) ||
          ![
            action,
            member,
            event,
            special,
            unit,
          ].every((value) => path(value, ['{abName}', '{scenarioId}']))) {
        continue;
      }
      final storage = root.endsWith('/') ? root : '$root/';
      final preset = sources[name];
      final fingerprint = sha256.convert(
        utf8.encode('$name\n$index\n$storage'),
      );
      sources[name] = StoryDataSource(
        name: name,
        cacheKey:
            preset?.storageBaseUrl == storage && preset?.sourceTemplate == index
            ? preset!.cacheKey
            : 'source_${fingerprint.toString().substring(0, 16)}',
        sourceTemplate: index,
        storageBaseUrl: storage,
        actionSetTemplate: action,
        memberStoryTemplate: member,
        eventStoryTemplate: event,
        specialStoryTemplate: special,
        unitStoryTemplate: unit,
        systemVoiceTemplate:
            preset?.systemVoiceTemplate ??
            '${action.startsWith('startapp/') ? 'startapp/' : ''}sound/systemvoice/{abName}/{voiceId}.mp3',
        eventBannerTemplate: path(banner, const [])
            ? banner
            : preset?.eventBannerTemplate,
        usageWeight: data['UsageWeight'] is int
            ? data['UsageWeight'] as int
            : 1,
      );
    }
    return sources.values.toList();
  }

  static Future<List<StoryDataSource>> ordered({bool refresh = false}) async {
    final name =
        await SettingsService.loadDataSourceName() ?? StoryDataSource.automatic;
    if (name != StoryDataSource.automatic && !refresh) {
      final builtIn = StoryDataSource.presets
          .where((source) => source.name == name)
          .firstOrNull;
      if (builtIn != null) return [builtIn];
    }
    final sources = await available(refresh: refresh);
    if (name != StoryDataSource.automatic) {
      final selected = sources
          .where((source) => source.name == name)
          .firstOrNull;
      if (selected != null) return [selected];
    }
    final now = DateTime.now();
    if (refresh ||
        _ranking == null ||
        _rankedAt == null ||
        now.difference(_rankedAt!) > const Duration(minutes: 10)) {
      _rankedAt = now;
      _ranking = rank(sources, probe: _rankProbe);
    }
    return _ranking!;
  }

  static Future<List<StoryDataSource>> rank(
    List<StoryDataSource> sources, {
    required Future<({bool reachable, int latency})> Function(StoryDataSource)
    probe,
  }) async {
    final measured = await Future.wait(
      sources.indexed.map((item) async {
        final score = await probe(item.$2);
        return (index: item.$1, source: item.$2, score: score);
      }),
    );
    measured.sort((a, b) {
      if (a.score.reachable != b.score.reachable) {
        return a.score.reachable ? -1 : 1;
      }
      final weight = b.source.usageWeight.compareTo(a.source.usageWeight);
      if (weight != 0) return weight;
      final latency = a.score.latency.compareTo(b.score.latency);
      return latency == 0 ? a.index.compareTo(b.index) : latency;
    });
    return measured.map((item) => item.source).toList();
  }

  static Future<({bool reachable, int latency})> _rankProbe(
    StoryDataSource source,
  ) async {
    Future<({bool reachable, int latency})> probe(
      String url, {
      bool catalog = false,
    }) async {
      final timer = Stopwatch()..start();
      const timeout = Duration(seconds: 2);
      final client = HttpClient()..connectionTimeout = timeout;
      try {
        final request = await client.headUrl(Uri.parse(url)).timeout(timeout);
        final response = await request.close().timeout(timeout);
        final code = response.statusCode;
        final reachable = catalog
            ? (code >= 200 && code < 300) || code == HttpStatus.methodNotAllowed
            : code < 500 &&
                  code != HttpStatus.tooManyRequests &&
                  code != HttpStatus.requestTimeout;
        return (reachable: reachable, latency: timer.elapsedMilliseconds);
      } catch (_) {
        return (reachable: false, latency: 2000);
      } finally {
        client.close(force: true);
      }
    }

    final scores = await Future.wait([
      probe(source.indexUrl('cards'), catalog: true),
      probe(source.storageBaseUrl),
    ]);
    return (
      reachable: scores.every((score) => score.reachable),
      latency: scores.fold(0, (sum, score) => sum + score.latency),
    );
  }
}
