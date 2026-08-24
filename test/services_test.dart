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
    );

    final restored = DownloadTaskRecord.fromJson(task.toJson());
    expect(restored.id, task.id);
    expect(restored.url, task.url);
    expect(restored.status, DownloadTaskStatus.paused);
    expect(restored.error, task.error);
  });

  test('builds a voice asset URL from a VoiceId', () {
    expect(
      VoiceAssetService.urlFor('wl_piapro_02_06_001'),
      'https://storage.sekai.best/sekai-jp-assets/sound/scenario/voice/wl_piapro_02_06_001.mp3',
    );
  });
}
