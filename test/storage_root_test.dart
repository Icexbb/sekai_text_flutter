import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/settings/widgets/storage_root_setting.dart';
import 'package:sekai_text_flutter/models.dart';
import 'package:sekai_text_flutter/services.dart';

void main() {
  late Directory temporary;
  late Directory documents;
  late Directory support;
  late File executable;
  Future<StorageRoot> open({bool mobile = false}) => StorageRoot.open(
    documents: documents,
    support: support,
    executable: executable,
    mobile: mobile,
  );

  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('sekai-root-');
    documents = await Directory('${temporary.path}/documents').create();
    support = await Directory('${temporary.path}/support').create();
    executable = File('${temporary.path}/bin/sekai.exe');
  });
  tearDown(() async {
    StorageRoot.current = null;
    await temporary.delete(recursive: true);
  });

  test(
    'desktop root follows the executable and imports only known old files once',
    () async {
      final old = await open(mobile: true);
      StorageRoot.current = old;
      expect(old.active.path, documents.path);
      final project = ProjectSnapshot.create(
        ScriptDocument(name: 'test.json', lines: []),
      );
      await ProjectService.save(project);
      final saved = await FileService.saveGeneratedJson(
        fileName: 'old.json',
        storyLabel: '活动剧情-夏日-第01话',
        content: '{}',
      );
      await FileService.saveGeneratedJson(
        fileName: 'unrelated.json',
        content: '{}',
      );
      final desktop = await open();
      StorageRoot.current = desktop;
      expect(
        await FileSystemEntity.identical(
          desktop.active.path,
          '${executable.parent.path}/data',
        ),
        isTrue,
      );
      expect(await ProjectService.exists(project), isTrue);
      expect((await FileService.listDownloads()).single.name, 'old.json');
      expect(await File(saved.path).exists(), isTrue);
      await FileService.clearCaches();
      StorageRoot.current = await open();
      expect(await FileService.listDownloads(), isEmpty);
    },
  );

  test(
    'one persisted root controls project, settings, logs, tasks and media',
    () async {
      final first = await open();
      final custom = await Directory('${temporary.path}/自定义 data').create();
      await first.select(custom);
      expect(first.active.path, first.defaultDirectory.path);
      final selected = await open();
      StorageRoot.current = selected;
      expect(
        await FileSystemEntity.identical(selected.active.path, custom.path),
        isTrue,
      );
      await SettingsService.saveThemeMode('dark');
      await ErrorLogService.record('test', StackTrace.current);
      await ProjectService.save(
        ProjectSnapshot.create(ScriptDocument(name: 'x.json', lines: [])),
      );
      await DownloadTaskService.enqueue(
        url: 'https://example.org/x.json',
        fileName: 'x.json',
        title: 'x',
      );
      final media = await MediaStore.cache.acquire(
        Uri.parse('https://example.org/a.mp3'),
        extension: 'mp3',
        fetch: () async => [1, 2],
      );
      await media.close();
      for (final item in [
        'settings.json',
        'errors.log',
        'downloads/tasks.json',
        'projects',
        'media-cache',
      ]) {
        expect(
          await FileSystemEntity.type('${custom.path}/$item'),
          isNot(FileSystemEntityType.notFound),
          reason: item,
        );
      }
      await selected.select(null);
      StorageRoot.current = await open();
      expect(await SettingsService.loadThemeMode(), isNull);
      expect(await File('${custom.path}/settings.json').exists(), isTrue);
      await StorageRoot.current!.select(custom);
      StorageRoot.current = await open();
      expect(await SettingsService.loadThemeMode(), 'dark');
    },
  );

  test(
    'refuses unrelated folders and falls back if selected storage disappears',
    () async {
      final first = await open(mobile: true);
      await File('${support.path}/user.txt').writeAsString('keep');
      await expectLater(
        first.select(support),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        first.selectSubfolder('../oops'),
        throwsFormatException,
      );
      await first.selectSubfolder('翻译');
      final next = await open(mobile: true);
      expect(next.active.path, endsWith('SekaiText-翻译'));
      await next.active.rename('${temporary.path}/offline');
      final recovered = await open(mobile: true);
      expect(recovered.active.path, documents.path);
      expect(recovered.warning, isNotNull);
    },
  );

  testWidgets(
    'root settings expose the current location and reset on a phone',
    (tester) async {
      addTearDown(tester.view.reset);
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      final storage = await tester.runAsync(() => open(mobile: true));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StorageRootSetting(storage: storage!)),
        ),
      );
      await tester.tap(find.text('文件根目录'));
      await tester.pumpAndSettle();
      expect(find.text('当前目录'), findsOneWidget);
      expect(find.text('选择文件夹'), findsOneWidget);
      expect(find.text('恢复默认目录'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
