import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/editor/editor_page.dart'
    show EditorPage, ProjectSaveState;
import 'package:sekai_text_flutter/features/projects/home_page.dart';
import 'package:sekai_text_flutter/main.dart' show SekaiTextApp;
import 'package:sekai_text_flutter/models.dart';
import 'package:sekai_text_flutter/services.dart';

void main() {
  testWidgets('empty projects show entry actions without list controls', (
    tester,
  ) async {
    _mockProjectStorage(tester);
    await tester.runAsync(() => tester.pumpWidget(const SekaiTextApp()));
    await _waitForProjectUi(tester, find.text('暂无已保存项目'));
    expect(find.text('打开剧本').hitTestable(), findsOneWidget);
    expect(find.text('下载剧本').hitTestable(), findsOneWidget);
    expect(find.text('导入项目快照').hitTestable(), findsOneWidget);
    expect(find.text('搜索文件名'), findsNothing);
    expect(find.byTooltip('筛选项目'), findsNothing);
    expect(find.byTooltip('排序项目'), findsNothing);
  });

  for (final cardLayout in [true, false]) {
    testWidgets('opens the first pending review with cardLayout=$cardLayout', (
      tester,
    ) async {
      _mockProjectStorage(tester);
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final script = ScriptDocument(
        name: '待校对剧情.json',
        lines: [
          for (var i = 1; i <= 24; i++)
            StoryLine(
              sourceIndex: i - 1,
              kind: StoryLineKind.dialogue,
              speaker: '一歌',
              sourceText: '第 $i 条原文',
              translation: i == 24 ? '' : '已翻译。',
              reference: i == 20
                  ? '待确认的参考正文。'
                  : i < 20
                  ? '已翻译。'
                  : '',
            ),
        ],
        referenceExtras: ['超出剧本的参考条目'],
      );
      final project = ProjectSnapshot.create(script).withScript(
        script,
        translationWorkspace: TranslationWorkspaceState(
          cardLayout: cardLayout,
          lineKey: script.lines.first.editorWorkspaceKey,
          showReference: false,
        ),
      );
      await tester.runAsync(() async {
        await ProjectService.save(project);
        await tester.pumpWidget(const SekaiTextApp());
      });
      final action = find.text('跳到待确认 · 1 条');
      await _waitForProjectUi(tester, action);
      expect(find.text('翻译 · 已处理 23 / 24'), findsOneWidget);
      expect(find.text('校对 · 19 / 20'), findsOneWidget);
      expect(find.text('参考稿多出 1 条'), findsOneWidget);

      Future<void> openReview() async {
        await tester.ensureVisible(action);
        await tester.runAsync(() => tester.tap(action));
        await _waitForProjectUi(tester, find.text('第 20 条原文').hitTestable());
        expect(find.text('待确认的参考正文。'), findsOneWidget);
        expect(find.text(cardLayout ? '卡片模式' : '列表模式'), findsOneWidget);
      }

      await openReview();
      final search = find.widgetWithText(TextField, '搜索角色或文本');
      await tester.enterText(search, '#1');
      await tester.pumpAndSettle();
      expect(find.text('第 20 条原文').hitTestable(), findsNothing);
      await tester.runAsync(() async {
        await tester.tap(find.text('项目'));
        await tester.pump();
      });
      await _waitForProjectUi(tester, action);
      await openReview();
      await tester.runAsync(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
    });
  }

  testWidgets('keeps the previous project snapshot after interrupted writes', (
    tester,
  ) async {
    final root = _mockProjectStorage(tester);
    await tester.runAsync(() async {
      final project = ProjectSnapshot.create(_sampleScript());
      await ProjectService.save(project);
      final file = File(
        '${root.path}/projects/${project.id}.sekai-project.json',
      );
      final temporary = Directory('${file.path}.tmp')..createSync();
      project.script.lines.single.translation = '第二版译文。';
      await expectLater(
        ProjectService.save(project),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        (await ProjectService.listProjects())
            .single
            .script
            .lines
            .single
            .translation,
        isEmpty,
      );
      temporary.deleteSync();
      await ProjectService.save(project);
      expect(
        (await ProjectService.listProjects())
            .single
            .script
            .lines
            .single
            .translation,
        '第二版译文。',
      );
      await file.writeAsString('{');
      expect(
        (await ProjectService.listProjects())
            .single
            .script
            .lines
            .single
            .translation,
        isEmpty,
      );
      await file.delete();
      expect(await ProjectService.exists(project), isTrue);
      await ProjectService.delete(project);
      expect(await ProjectService.listProjects(), isEmpty);
    });
  });

  testWidgets('opens the file picker directly and retries a blocked switch', (
    tester,
  ) async {
    final root = _mockProjectStorage(tester);
    FilePicker.platform = _ProjectScriptPicker();
    tester.view
      ..physicalSize = const Size(390, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final target = ProjectSnapshot.create(_sampleScript(name: 'target.json'));
    await tester.runAsync(() async {
      await ProjectService.save(target);
      await tester.pumpWidget(const SekaiTextApp());
    });

    Future<void> waitFor(Finder finder) async {
      await tester.runAsync(() async {
        for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
      });
      expect(finder, findsWidgets);
    }

    await tester.runAsync(() => tester.tap(find.text('打开剧本')));
    await waitFor(find.text('picked.json'));
    await waitFor(find.text('已保存到项目'));
    final active = (await tester.runAsync(ProjectService.listProjects))!
        .singleWhere((project) => project.script.name == 'picked.json');
    final obstruction = Directory(
      '${root.path}/projects/${active.id}.sekai-project.json.tmp',
    )..createSync();
    await tester.runAsync(() async {
      await tester.tap(find.text('项目'));
      await tester.pump();
    });
    await tester.pumpAndSettle();
    final targetTile = find.text('target.json');
    await waitFor(targetTile);
    await tester.runAsync(() => tester.tap(targetTile));
    await waitFor(find.text('当前项目保存失败'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('留在当前项目'));
    await tester.pumpAndSettle();
    await waitFor(find.text(ProjectSaveState.failed.label).hitTestable());
    expect(
      find
          .descendant(
            of: find.byType(EditorPage),
            matching: find.text('picked.json'),
          )
          .hitTestable(),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      await tester.tap(find.text('项目'));
      await tester.pump();
    });
    await tester.pumpAndSettle();
    await tester.runAsync(() => tester.tap(targetTile));
    await waitFor(find.text('重试保存'));
    await tester.pumpAndSettle();
    obstruction.deleteSync();
    await tester.runAsync(() => tester.tap(find.text('重试保存')));
    await waitFor(
      find
          .descendant(
            of: find.byType(EditorPage),
            matching: find.text('target.json'),
          )
          .hitTestable(),
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
  });

  testWidgets(
    'combines project filename search, progress filters and sorting',
    (tester) async {
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger = tester.binding.defaultBinaryMessenger;
      final root = Directory.systemTemp.createTempSync('sekai-projects-test-');
      messenger.setMockMethodCallHandler(channel, (_) async => root.path);
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        root.deleteSync(recursive: true);
      });
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      ProjectSnapshot project(
        String id,
        String filename,
        int day,
        bool complete,
      ) {
        final line = StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '',
          sourceText: 'source',
        );
        if (complete) {
          line.setBodyState(TranslationBodyState.intentionallyEmpty);
        }
        return ProjectSnapshot(
          id: id,
          name: id,
          script: ScriptDocument(name: filename, lines: [line]),
          updatedAt: DateTime(2026, 1, day),
        );
      }

      var revision = 0;
      late StateSetter rebuild;
      Future<void> pumpProjects() async {
        await tester.runAsync(() async {
          for (var i = 0; i < 100; i++) {
            await tester.pump();
            if (find.byType(LinearProgressIndicator).evaluate().isEmpty) return;
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
        });
        await tester.pumpAndSettle();
      }

      ProjectSnapshot? opened;
      await tester.runAsync(() async {
        await ProjectService.save(project('z', 'zeta.json', 3, true));
        await ProjectService.save(project('a', 'alpha.json', 2, false));
        await ProjectService.save(project('b', 'beta.json', 1, true));
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return HomePage(
                    script: null,
                    refreshToken: revision,
                    onOpenEditor: () {},
                    onOpenDownloads: () {},
                    onOpenProject: (value) async => opened = value,
                    onOpenProjectReview: (_) async {},
                    onDeleteProject: (_) async {},
                    onImportProject: () async {},
                    onExportProject: (_) async {},
                    onShareProject: (_) async {},
                  );
                },
              ),
            ),
          ),
        );
      });
      await pumpProjects();

      Finder menuOption(String label) => find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (widget) => widget is CheckedPopupMenuItem,
        ),
      );

      final zeta = find.text('zeta.json');
      final beta = find.text('beta.json');
      expect(tester.getTopLeft(zeta).dy, lessThan(tester.getTopLeft(beta).dy));

      await tester.tap(find.byTooltip('排序项目'));
      await tester.pumpAndSettle();
      await tester.tap(menuOption('文件名升序'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(beta).dy, lessThan(tester.getTopLeft(zeta).dy));

      await tester.enterText(find.byType(TextField), '  .JSON ');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('筛选项目'));
      await tester.pumpAndSettle();
      await tester.tap(menuOption('正文已处理'));
      await tester.pumpAndSettle();
      expect(find.text('alpha.json'), findsNothing);
      expect(find.text('显示 2 / 3 个项目'), findsOneWidget);

      await tester.runAsync(() async {
        rebuild(() => revision++);
        await tester.pump();
      });
      await pumpProjects();
      expect(find.text('显示 2 / 3 个项目'), findsOneWidget);
      expect(tester.getTopLeft(beta).dy, lessThan(tester.getTopLeft(zeta).dy));
      await tester.ensureVisible(beta);
      await tester.pumpAndSettle();
      await tester.tap(beta);
      expect(opened?.id, 'b');

      await tester.enterText(find.byType(TextField), 'missing');
      await tester.pumpAndSettle();
      expect(find.text('没有符合条件的项目'), findsOneWidget);
      final reset = find.text('清除搜索和筛选');
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(find.text('显示 3 / 3 个项目'), findsOneWidget);
      expect(find.text('alpha.json'), findsOneWidget);
      expect(tester.getTopLeft(beta).dy, lessThan(tester.getTopLeft(zeta).dy));
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _waitForProjectUi(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await tester.pump();
    }
  });
  expect(finder, findsWidgets);
}

Directory _mockProjectStorage(WidgetTester tester) {
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger = tester.binding.defaultBinaryMessenger;
  final root = Directory.systemTemp.createTempSync('sekai-project-tests-');
  messenger.setMockMethodCallHandler(channel, (_) async => root.path);
  addTearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    root.deleteSync(recursive: true);
  });
  return root;
}

const _scriptJson = '''
{"TalkData":[{"WindowDisplayName":"一歌","Body":"原文"}],"Snippets":[{"Action":1}]}
''';

ScriptDocument _sampleScript({String name = 'sample.json'}) =>
    ScriptDocument.fromJsonText(name, _scriptJson);

class _ProjectScriptPicker extends FilePicker {
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(_scriptJson));
    return FilePickerResult([
      PlatformFile(name: 'picked.json', size: bytes.length, bytes: bytes),
    ]);
  }
}
