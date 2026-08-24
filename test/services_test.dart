import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:sekai_text_flutter/services.dart';

void main() {
  test('round-trips a persistent download task', () {
    final task = DownloadTaskRecord(
      id: 'task-1',
      url: 'https://example.com/story.json',
      fileName: 'story.json',
      title: '测试章节',
      status: DownloadTaskStatus.paused,
      updatedAt: DateTime.utc(2026, 1, 2),
      error: '下载已取消',
      progress: 0.42,
    );

    final restored = DownloadTaskRecord.fromJson(task.toJson());
    expect(restored.id, task.id);
    expect(restored.url, task.url);
    expect(restored.status, DownloadTaskStatus.paused);
    expect(restored.error, task.error);
    expect(restored.progress, task.progress);
  });

  test('builds a voice asset URL from a VoiceId', () {
    expect(
      VoiceAssetService.urlFor('wl_piapro_02_06_001'),
      'https://storage.sekai.best/sekai-jp-assets/sound/scenario/voice/wl_piapro_02_06_001.mp3',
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

  test('sanitizes filenames before handing them to a downloader', () {
    expect(
      FileService.sanitizeFileName(r'chapter/01:story.json'),
      'chapter_01_story.json',
    );
    expect(FileService.sanitizeFileName('CON.txt'), '_CON.txt');
    expect(FileService.sanitizeFileName('chapter\u0001.txt'), 'chapter_.txt');
    expect(FileService.sanitizeFileName('..'), 'script.json');
  });

  test('reads an incoming platform file and strips its UTF-8 BOM', () async {
    final directory = await Directory.systemTemp.createTemp('sekai_text_test');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}${Platform.pathSeparator}chapter.txt';
    await File(path).writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode('一歌：你好。')]);

    final picked = await FileService.readTextFilePath(path);

    expect(picked?.name, 'chapter.txt');
    expect(picked?.content, '一歌：你好。');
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
