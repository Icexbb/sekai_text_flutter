import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/media_cache.dart';
import 'package:sekai_text_flutter/models.dart';
import 'package:sekai_text_flutter/services.dart';

void main() {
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
        'EventStoryTemplate': 'event/{abName}/{scenarioId}.json',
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
