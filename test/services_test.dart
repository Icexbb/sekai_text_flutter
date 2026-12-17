import 'dart:io';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sekai_text_flutter/models.dart';
import 'package:sekai_text_flutter/services.dart';

void main() {
  test('round-trips a persistent download task', () {
    final task = DownloadTaskRecord(
      id: 'task-1',
      url: 'https://example.com/story.json',
      fileName: 'story.json',
      storyLabel: '活动剧情-夜空-第02话',
      title: '测试章节',
      status: DownloadTaskStatus.paused,
      updatedAt: DateTime.utc(2026, 1, 2),
      error: '下载已取消',
      progress: 0.42,
    );

    final restored = DownloadTaskRecord.fromJson(task.toJson());
    expect(restored.id, task.id);
    expect(restored.displayName, '活动剧情-夜空-第02话-story.json');
    expect(restored.url, task.url);
    expect(restored.status, DownloadTaskStatus.paused);
    expect(restored.error, task.error);
    expect(restored.progress, task.progress);
  });

  test(
    'serializes project saves and keeps the queue usable after a failure',
    () async {
      final events = <String>[];
      final queue = ProjectSaveQueue((project) async {
        events.add('start:${project.id}');
        await Future<void>.delayed(Duration.zero);
        if (project.id == 'failed') throw StateError('simulated save failure');
        events.add('end:${project.id}');
      });
      final script = ScriptDocument(name: 'queue.json', lines: const []);
      final first = ProjectSnapshot(
        id: 'first',
        name: '第一份',
        script: script,
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      final failed = ProjectSnapshot(
        id: 'failed',
        name: '失败的一份',
        script: script,
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      final last = ProjectSnapshot(
        id: 'last',
        name: '最后一份',
        script: script,
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      final firstSave = queue.enqueue(first);
      final failedSave = queue.enqueue(failed);
      final lastSave = queue.enqueue(last);
      await firstSave;
      await expectLater(failedSave, throwsStateError);
      await lastSave;

      expect(events, [
        'start:first',
        'end:first',
        'start:failed',
        'start:last',
        'end:last',
      ]);
    },
  );

  test('builds a voice asset URL from a VoiceId', () {
    expect(
      VoiceAssetService.urlFor('wl_piapro_02_06_001'),
      'https://storage.sekai.best/sekai-jp-assets/sound/scenario/voice/wl_piapro_02_06_001.mp3',
    );
  });

  test('builds a system voice asset URL from a generated VoiceId', () {
    expect(
      VoiceAssetService.urlFor('systemvoice:sekai_best:01ichika:home_001'),
      'https://storage.sekai.best/sekai-jp-assets/sound/systemvoice/01ichika/home_001.mp3',
    );
    expect(
      VoiceAssetService.urlFor('systemvoice:haruki_neo:01ichika:home_001'),
      'https://production-sekai-assets.neo.bot.haruki.seiunx.com/jp-assets/startapp/sound/systemvoice/01ichika/home_001.mp3',
    );
  });

  test('builds an optional character avatar URL from the canonical ID', () {
    const profile = CharacterProfile(
      id: 1,
      firstName: '星乃',
      givenName: '一歌',
      modelName: '01ichika',
      unit: 'light_sound',
      assetName: 'ichika',
    );

    expect(
      CharacterImageService.avatarUri(profile).toString(),
      'https://raw.githubusercontent.com/Sekai-World/sekai-viewer/dev/src/assets/chara_icons/chr_ts_1.png',
    );
    expect(
      CharacterImageService.avatarUri(
        const CharacterProfile(
          id: 90,
          firstName: '',
          givenName: '特殊角色',
          modelName: '',
          unit: '',
          assetName: '',
        ),
      ),
      isNull,
    );
  });

  test('keeps queued task metadata available for batch downloads', () {
    final task = DownloadTaskRecord(
      id: 'batch-1',
      url: 'https://example.com/one.json',
      fileName: 'one.json',
      title: '第一章',
      status: DownloadTaskStatus.queued,
      updatedAt: DateTime(2026, 1, 1),
    );
    final restored = DownloadTaskRecord.fromJson(task.toJson());
    expect(restored.status, DownloadTaskStatus.queued);
    expect(restored.title, '第一章');
    expect(restored.fileName, 'one.json');
  });

  test(
    'recovers the event number for a legacy project from cached data',
    () async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      final directory = await Directory.systemTemp.createTemp('sekai-origin-');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => directory.path,
      );
      addTearDown(() async {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
        await directory.delete(recursive: true);
      });
      await Directory('${directory.path}/catalog').create();
      final base = '${directory.path}/catalog/sekai_best';
      await File('${base}_events.json').writeAsString(
        '[{"id":227,"name":"Leo/need Memories","assetbundleName":"memories"}]',
      );
      await File('${base}_eventStories.json').writeAsString(
        '[{"id":227,"eventStoryEpisodes":[{"scenarioId":"event_227_01","episodeNo":1}]}]',
      );
      const key = '活动剧情-Leo_need Memories-第01话-event_227_01.json';
      expect(await CatalogService.cachedEventTitles({key}), {
        key: '#1 Leo/need Memories',
      });
    },
  );

  test('uses the stored conflict policy and preserves generated files when skipping', () async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    final directory = await Directory.systemTemp.createTemp('sekai-conflict-');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => directory.path,
    );
    addTearDown(() async {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      await directory.delete(recursive: true);
    });
    await SettingsService.saveDownloadConflictPolicy(
      DownloadConflictPolicy.replace,
    );
    expect(
      await SettingsService.loadDownloadConflictPolicy(),
      DownloadConflictPolicy.replace,
    );
    for (final label in ['活动剧情-甲-第01话', '活动剧情-乙-第01话']) {
      final saved = await FileService.saveGeneratedJson(
        fileName: 'original.json',
        storyLabel: label,
        content: jsonEncode(label),
      );
      expect(File(saved.path).uri.pathSegments.last, 'original.json');
      expect(
        (await FileService.existingDownload(
          'original.json',
          storyLabel: label,
        ))?.path,
        saved.path,
      );
    }
    final listed = await FileService.listDownloads();
    expect(
      listed.map((file) => file.displayName),
      unorderedEquals([
        '活动剧情-甲-第01话-original.json',
        '活动剧情-乙-第01话-original.json',
      ]),
    );
    for (final file in listed) {
      expect(jsonDecode(await File(file.path).readAsString()), file.storyLabel);
      await FileService.deleteDownload(file);
    }
    expect(await FileService.listDownloads(), isEmpty);
    final first = await FileService.saveGeneratedJson(
      fileName: 'same.json',
      content: '{"old":true}',
    );
    final skipped = await FileService.saveGeneratedJson(
      fileName: 'same.json',
      content: '{"new":true}',
    );
    expect(skipped.path, first.path);
    expect(await File(first.path).readAsString(), '{"old":true}');
    final task = await DownloadTaskService.enqueue(
      url: 'https://example.invalid/same.json',
      fileName: 'same.json',
      title: '同名文件',
    );
    final reused = await DownloadTaskService.run(task);
    expect(reused.path, first.path);
    expect(task.status, DownloadTaskStatus.completed);
    await expectLater(
      DownloadTaskService.run(
        task,
        validate: (_) async => throw const FormatException('不是剧本'),
      ),
      throwsFormatException,
    );
    expect(await File(first.path).readAsString(), '{"old":true}');
    await FileService.saveGeneratedJson(
      fileName: 'same.json',
      content: '{"new":true}',
      conflictPolicy: DownloadConflictPolicy.replace,
    );
    expect(await File(first.path).readAsString(), '{"new":true}');
  });

  test('sanitizes filenames before handing them to a downloader', () {
    expect(
      FileService.sanitizeFileName(r'chapter/01:story.json'),
      'chapter_01_story.json',
    );
    expect(FileService.sanitizeFileName('CON.txt'), '_CON.txt');
    expect(FileService.sanitizeFileName('chapter\u0001.txt'), 'chapter_.txt');
    expect(FileService.sanitizeFileName('..'), 'script.json');
  });

  test(
    'accepts only direct children of the application download directory',
    () {
      expect(
        FileService.isSafeDownloadPath(
          downloadsPath: r'C:\app\downloads',
          filePath: r'C:\app\downloads\story.json',
        ),
        isTrue,
      );
      expect(
        FileService.isSafeDownloadPath(
          downloadsPath: r'C:\app\downloads',
          filePath: r'C:\app\projects\story.json',
        ),
        isFalse,
      );
      expect(
        FileService.isSafeDownloadPath(
          downloadsPath: r'C:\app\downloads',
          filePath: r'C:\app\downloads\..\projects\story.json',
        ),
        isFalse,
      );
    },
  );

  test('reads an incoming platform file and strips its UTF-8 BOM', () async {
    final directory = await Directory.systemTemp.createTemp('sekai_text_test');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}${Platform.pathSeparator}chapter.txt';
    await File(path).writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode('一歌：你好。')]);

    final picked = await FileService.readTextFilePath(path);

    expect(picked?.name, 'chapter.txt');
    expect(picked?.content, '一歌：你好。');
  });

  test('ignores an incoming file that is not valid UTF-8', () async {
    final directory = await Directory.systemTemp.createTemp('sekai_text_test');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}${Platform.pathSeparator}binary.asset';
    await File(path).writeAsBytes([0xC3, 0x28]);

    expect(await FileService.readTextFilePath(path), isNull);
  });

  test('accepts web download URLs and rejects unsupported schemes', () {
    expect(
      FileService.validateUrl('https://example.com/story.asset').scheme,
      'https',
    );
    expect(
      () => FileService.validateUrl('file:///tmp/story.asset'),
      throwsA(isA<FormatException>()),
    );
  });

  test('recognizes valid and damaged catalog JSON documents', () {
    expect(CatalogService.isJsonDocument('\uFEFF[]'), isTrue);
    expect(CatalogService.isJsonDocument('{"events":[]}'), isTrue);
    expect(CatalogService.isJsonDocument('<html>not json</html>'), isFalse);
  });
}
