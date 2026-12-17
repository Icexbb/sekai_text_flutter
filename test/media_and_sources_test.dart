import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/media_cache.dart';
import 'package:sekai_text_flutter/models.dart';
import 'package:sekai_text_flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('prefetches each distinct voice and reuses it when reopening', () async {
    final root = await Directory.systemTemp.createTemp('sekai-prefetch-test-');
    addTearDown(() => root.delete(recursive: true));
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => root.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await SettingsService.saveDataSourceName(StoryDataSource.sekaiBest.name);
    await SettingsService.saveVoiceWifiOnly(true);
    const connectivity = MethodChannel(
      'dev.fluttercommunity.plus/connectivity',
    );
    const events = MethodChannel(
      'dev.fluttercommunity.plus/connectivity_status',
    );
    var connection = 'mobile';
    messenger.setMockMethodCallHandler(connectivity, (_) async => [connection]);
    messenger.setMockMethodCallHandler(events, (_) async => null);
    addTearDown(() async {
      await VoicePlaybackService.cancelPrefetch();
      messenger.setMockMethodCallHandler(connectivity, null);
      messenger.setMockMethodCallHandler(events, null);
    });

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final requests = <String>[];
    server.listen((request) {
      requests.add(request.uri.pathSegments.last);
      request.response.add([0x49, 0x44, 0x33]);
      unawaited(request.response.close());
    });
    final script = ScriptDocument(
      name: 'story.json',
      scenarioId: 'story',
      lines: [
        for (final (index, id) in ['first', 'first', 'second'].indexed)
          StoryLine(
            sourceIndex: index,
            kind: StoryLineKind.dialogue,
            speaker: '一歌',
            sourceText: id,
            voiceIds: [id],
          ),
      ],
    );

    await HttpOverrides.runWithHttpOverrides(() async {
      await VoicePlaybackService.prefetchScript(script, startAt: 2);
      expect(requests, isEmpty);
      expect(
        VoicePlaybackService.prefetchState.value?.phase,
        VoicePrefetchPhase.waitingForWifi,
      );
      await VoicePlaybackService.pausePrefetch();
      expect(
        VoicePlaybackService.prefetchState.value?.phase,
        VoicePrefetchPhase.paused,
      );
      connection = 'wifi';
      await VoicePlaybackService.prefetchScript(script, startAt: 2);
      expect(VoicePlaybackService.prefetchState.value?.cached, 2);
      expect(
        VoicePlaybackService.prefetchState.value?.phase,
        VoicePrefetchPhase.complete,
      );
      await VoicePlaybackService.prefetchScript(script);
    }, _LoopbackHttpOverrides(server.port));
    expect(requests, ['second.mp3', 'first.mp3']);
    expect(await MediaStore.cache.sizeBytes(), 6);
  });

  test('expires voices by download date and protects files in use', () async {
    final root = await Directory.systemTemp.createTemp('sekai-voice-age-test-');
    addTearDown(() => root.delete(recursive: true));
    final cache = MediaCache(
      directory: () async => root,
      limitBytes: () async => 1024,
    );
    final voice = Uri.parse('https://assets.example/voice');
    final artwork = Uri.parse('https://assets.example/artwork');
    var voiceDownloads = 0;
    Future<MediaLease> openVoice() => cache.acquire(
      voice,
      extension: 'mp3',
      fetch: () async {
        voiceDownloads++;
        return [1];
      },
    );
    final first = await openVoice();
    await first.close();
    // Simulate a legacy entry downloaded 29 days ago.
    final now = DateTime.now();
    await first.file.setLastModified(now.subtract(const Duration(days: 29)));
    final active = await openVoice();
    expect(voiceDownloads, 1);
    expect(
      (await active.file.stat()).modified.isAfter(
        now.subtract(const Duration(minutes: 1)),
      ),
      isTrue,
    );

    final marker = File('${active.file.path}.downloaded');
    await marker.writeAsString(
      '${now.subtract(const Duration(days: 31)).millisecondsSinceEpoch}',
    );
    final image = await cache.acquire(
      artwork,
      extension: 'img',
      fetch: () async => [2],
    );
    await image.file.setLastModified(now.subtract(const Duration(days: 31)));
    await image.close();
    await cache.trim();
    expect(await active.file.exists(), isTrue);
    await active.close();
    expect(await active.file.exists(), isFalse);
    expect(await marker.exists(), isFalse);
    expect(await image.file.exists(), isTrue);
    final downloadedAgain = await openVoice();
    expect(voiceDownloads, 2);
    await downloadedAgain.close();
  });

  test(
    'discovers validated sources and ranks reachable sources first',
    () async {
      Map<String, Object> source(String name, String root, int weight) => {
        'SourceName': name,
        'SourceTemplate': 'https://catalog.example/{type}.json',
        'StorageBaseUrl': root,
        'UsageWeight': weight,
        'ActionSetTemplate': 'action/{abName}/{scenarioId}.json',
        'MemberStoryTemplate': 'member/{abName}/{scenarioId}.json',
        'EventStoryTemplate': 'event/{abName}/event_{scenarioId}.asset',
        'SpecialStoryTemplate': 'special/{abName}/{scenarioId}.json',
        'UnitStoryTemplate': 'unit/{abName}/{scenarioId}.json',
        'EventBannerUrl': 'event/{abName}/banner.png',
      };
      final sources = DownloadSourceService.parseManifest(
        jsonEncode([
          source('推荐', 'https://one.example/jp', 2),
          source('备用', 'https://two.example/jp/', 1),
          source('无效', 'file:///tmp/', 9),
        ]),
      );
      expect(
        sources.map((item) => item.name),
        containsAll(['推荐', '备用', 'Sekai Best']),
      );
      expect(sources.map((item) => item.name), isNot(contains('无效')));
      final ranked = await DownloadSourceService.rank(
        sources.where((item) => ['推荐', '备用'].contains(item.name)).toList(),
        probe: (item) async => (reachable: item.name == '备用', latency: 10),
      );
      expect(ranked.map((item) => item.name), ['备用', '推荐']);
      expect(ranked.last.storageBaseUrl, 'https://one.example/jp/');
      final catalog = StoryCatalog.fromJson(
        source: ranked.last,
        events: const [
          {'id': 1, 'name': '夏日星空', 'assetbundleName': 'summer'},
        ],
        eventStories: const [
          {
            'id': 1,
            'eventStoryEpisodes': [
              {'scenarioId': 'story_03', 'episodeNo': 3},
            ],
          },
        ],
        unitStories: const [],
        specialStories: const [],
      );
      final chapter = catalog.eventStories.single.chapters.single;
      expect(chapter.fileName, 'event_story_03.json');
      expect(chapter.storyLabel, '活动剧情-夏日星空-第03话');
    },
  );

  test('locates scenario voices, part voices and card artwork', () {
    expect(
      VoiceAssetService.urlFor('hello', scenarioId: 'main_01'),
      endsWith('/sound/scenario/voice/main_01/hello.mp3'),
    );
    expect(
      VoiceAssetService.urlFor('partvoice_001_021_night'),
      endsWith(
        '/sound/scenario/part_voice/21miku_school_refusal/partvoice_001_021_night.mp3',
      ),
    );
    const story = StoryCollection(
      id: 'character:1',
      title: '卡面',
      category: StoryCategory.character,
      chapters: [],
      artworkBundle: 'sample_card',
      hasTrainedArtwork: true,
    );
    expect(
      StoryDataSource.harukiNeo.artworkUri(story, trained: true).toString(),
      endsWith(
        '/startapp/character/member/sample_card/card_after_training.png',
      ),
    );
  });

  test(
    'cache deduplicates reads, evicts LRU and protects active voices',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'sekai-media-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      var limit = 12;
      var networkReads = 0;
      final cache = MediaCache(
        directory: () async => directory,
        limitBytes: () async => limit,
      );
      Future<MediaLease> open(String id) => cache.acquire(
        Uri.parse('https://assets.example/$id'),
        extension: 'mp3',
        fetch: () async {
          networkReads++;
          return List.filled(4, 1);
        },
      );

      final same = await Future.wait([open('voice-a'), open('voice-a')]);
      expect(same.first.file.path, same.last.file.path);
      expect(networkReads, 1);
      await same.last.close();
      final old = await open('voice-b');
      await old.close();
      await old.file.setLastModified(DateTime.utc(2020));
      final newer = await open('voice-c');
      await newer.close();
      final incoming = await open('voice-d');
      expect(await old.file.exists(), isFalse);
      expect(await same.first.file.exists(), isTrue);
      expect(await newer.file.exists(), isTrue);

      limit = 4;
      await cache.trim();
      expect(
        await cache.sizeBytes(),
        8,
      ); // Two active leases temporarily exceed the limit.
      await incoming.close();
      expect(await cache.sizeBytes(), 4);
      await same.first.close();
      await cache.trim(clear: true);
      expect(await cache.sizeBytes(), 0);
    },
  );
}

class _LoopbackHttpOverrides extends HttpOverrides {
  _LoopbackHttpOverrides(this.port);

  final int port;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _LoopbackHttpClient(super.createHttpClient(context), port);
}

class _LoopbackHttpClient implements HttpClient {
  _LoopbackHttpClient(this._client, this._port);

  final HttpClient _client;
  final int _port;

  @override
  set connectionTimeout(Duration? timeout) =>
      _client.connectionTimeout = timeout;

  @override
  Future<HttpClientRequest> getUrl(Uri url) => _client.getUrl(
    url.replace(scheme: 'http', host: '127.0.0.1', port: _port),
  );

  @override
  void close({bool force = false}) => _client.close(force: force);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
