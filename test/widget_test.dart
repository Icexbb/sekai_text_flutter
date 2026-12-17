import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('shows unnamed dialogue as narration in both editor layouts', (
    tester,
  ) async {
    final script = ScriptDocument.fromJsonText('narration.json', '''
    {
      "TalkData": [
        {"WindowDisplayName": "  ", "Body": "旁白原文"},
        {"WindowDisplayName": "一歌_01", "Body": "角色原文"}
      ],
      "Snippets": [{"Action": 1}, {"Action": 1}]
    }
    ''');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(script: script, onScriptChanged: (_) async {}),
        ),
      ),
    );
    final speakerField = find.widgetWithText(TextFormField, '说话人译名');
    final bodyField = find.widgetWithText(TextFormField, '译文');
    expect(find.text('1 · 旁白'), findsOneWidget);
    expect(speakerField, findsNothing);
    expect(bodyField, findsOneWidget);

    await tester.tap(find.text('卡片模式'));
    await tester.pumpAndSettle();
    expect(find.text('1 · 旁白'), findsOneWidget);
    expect(find.text('2 · 一歌'), findsOneWidget);
    expect(speakerField, findsOneWidget);
    expect(bodyField, findsNWidgets(2));

    await tester.enterText(find.widgetWithText(TextField, '搜索角色或文本'), '旁白');
    await tester.pumpAndSettle();
    expect(find.text('1 · 旁白'), findsOneWidget);
    expect(speakerField, findsNothing);
    expect(bodyField, findsOneWidget);
  });

  testWidgets('shows the mobile workspace', (tester) async {
    await tester.pumpWidget(const SekaiTextApp());

    expect(find.text('Sekai Text'), findsOneWidget);
    expect(find.text('翻译编辑'), findsOneWidget);

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(find.text('导入一个剧本 JSON 开始工作'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '导入剧本'), findsOneWidget);
  });

  testWidgets('opens file import directly from the narrow editor', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    final script = ScriptDocument(name: 'episode.json', lines: []);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(script: script, onScriptChanged: (_) async {}),
        ),
      ),
    );
    await tester.tap(find.widgetWithText(OutlinedButton, '导入'));
    await tester.pumpAndSettle();
    expect(find.text('打开其他剧本'), findsOneWidget);
    expect(find.text('导入译文'), findsOneWidget);
    expect(find.text('导入参考译文'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offers mobile text size choices', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    double? selectedScale;
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsPage(
          themeMode: ThemeMode.system,
          onThemeModeChanged: (_) {},
          textScale: 1.0,
          onTextScaleChanged: (value) => selectedScale = value,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('文字大小'), findsOneWidget);
    expect(find.text('标准 · 与系统字体大小叠加生效'), findsOneWidget);

    final themeSelector = tester.getRect(
      find.byType(DropdownButton<ThemeMode>),
    );
    final textSelector = find.byType(DropdownButton<double>);
    expect(tester.getRect(textSelector).left, themeSelector.left);
    expect(tester.getSize(textSelector).width, themeSelector.width);

    await tester.tap(textSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('较大').last);

    expect(selectedScale, 1.15);
  });

  testWidgets('opens automatic source and media limits on a phone', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    await tester.pumpWidget(const SekaiTextApp());
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('故事数据源'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('发现、测速并按可用性切换来源'), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('图片和语音缓存'));
    await tester.pumpAndSettle();
    expect(find.text('256 MiB'), findsOneWidget);
    expect(find.text('按最近使用自动清理'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows v2 and legacy export choices on a narrow phone', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    final script = ScriptDocument.fromJsonText('episode.json', '''
      {"ScenarioId":"episode","Snippets":[{"Action":1}],
       "TalkData":[{"WindowDisplayName":"一歌","Body":"原文"}]}
    ''');
    script.lines.single.setBodyState(TranslationBodyState.intentionallyEmpty);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(script: script, onScriptChanged: (_) async {}),
        ),
      ),
    );
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('导出译文'));
    await tester.pumpAndSettle();
    expect(find.text('TXT v2（推荐）'), findsOneWidget);
    expect(find.text(r'旧 TXT（保留 \N）'), findsOneWidget);
    expect(find.text('未译回退 0 条 · 有意留空 1 条'), findsOneWidget);
    final legacy = find.text(r'旧 TXT（保留 \N）');
    await tester.ensureVisible(legacy);
    await tester.tap(legacy);
    await tester.pumpAndSettle();
    expect(find.text('旧 TXT 会将有意留空的正文回退为原文。'), findsOneWidget);
    final label = find.widgetWithText(ChoiceChip, '校对');
    await tester.ensureVisible(label);
    await tester.tap(label);
    await tester.pumpAndSettle();
    expect(find.text('【校对】episode_zh.txt'), findsOneWidget);
    final title = find.widgetWithText(TextField, '导出标题');
    await tester.ensureVisible(title);
    await tester.enterText(title, '第1话/出发.TXT');
    await tester.pumpAndSettle();
    expect(find.text('【校对】第1话_出发.txt'), findsOneWidget);
    await tester.enterText(title, '  ');
    await tester.pumpAndSettle();
    expect(find.text('【校对】episode_zh.txt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters untranslated editor lines', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(1200, 2000)
      ..devicePixelRatio = 1;
    final script = ScriptDocument(
      name: 'filter.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '待翻译原文',
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.dialogue,
          speaker: '咲希',
          sourceText: '已翻译原文',
          translation: '已翻译译文',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(script: script, onScriptChanged: (_) async {}),
        ),
      ),
    );
    await tester.tap(find.text('卡片模式'));
    await tester.pumpAndSettle();

    expect(find.text('待翻译原文'), findsOneWidget);
    expect(find.text('已翻译原文'), findsOneWidget);
    expect(find.byType(ReorderableListView), findsNothing);
    expect(find.byIcon(Icons.drag_handle), findsNothing);
    final search = find.widgetWithText(TextField, '搜索角色或文本');
    expect(search, findsOneWidget);
    expect(find.text('搜索'), findsNothing);
    final firstCard = find.ancestor(
      of: find.text('待翻译原文'),
      matching: find.byType(Card),
    );
    final colors = Theme.of(tester.element(firstCard)).colorScheme;
    expect(tester.widget<Card>(firstCard).color, colors.surfaceContainerLow);
    await tester.tap(
      find.descendant(
        of: firstCard,
        matching: find.widgetWithText(TextFormField, '译文'),
      ),
    );
    await tester.pump();
    expect(tester.widget<Card>(firstCard).color, colors.secondaryContainer);
    await tester.tap(find.text('已翻译原文'));
    await tester.pump();
    expect(tester.widget<Card>(firstCard).color, colors.surfaceContainerLow);
    await tester.enterText(search, '咲希');
    await tester.pump();
    expect(find.text('待翻译原文'), findsNothing);
    expect(find.text('已翻译原文'), findsOneWidget);

    await tester.tap(find.byTooltip('清除搜索关键词'));
    await tester.pump();
    expect(search, findsOneWidget);
    expect(find.text('待翻译原文'), findsOneWidget);
    await _filterUntranslated(tester);

    expect(find.text('待翻译原文'), findsOneWidget);
    expect(find.text('已翻译原文'), findsNothing);
  });

  testWidgets('resets editor filters when switching scripts', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(1200, 2000)
      ..devicePixelRatio = 1;
    final firstScript = ScriptDocument(
      name: 'first.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '第一份待翻译原文',
        ),
      ],
    );
    final secondScript = ScriptDocument(
      name: 'second.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '咲希',
          sourceText: '第二份已翻译原文',
          translation: '第二份已翻译译文',
        ),
      ],
    );
    var currentScript = firstScript;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => setState(() => currentScript = secondScript),
                  child: const Text('切换剧本'),
                ),
                Expanded(
                  child: EditorPage(
                    script: currentScript,
                    onScriptChanged: (_) async {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await _filterUntranslated(tester);
    expect(find.text('第一份待翻译原文'), findsOneWidget);

    await tester.tap(find.text('切换剧本'));
    await tester.pump();

    expect(find.text('第二份已翻译原文'), findsOneWidget);
    await tester.tap(find.byTooltip('筛选与工作模式'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, '只看未翻译'))
          .value,
      isFalse,
    );
  });

  testWidgets('keeps typing in a filtered event with the phone keyboard open', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(320, 600)
      ..devicePixelRatio = 1;
    final script = ScriptDocument(
      name: 'phone.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '原文',
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: EditorPage(
              script: script,
              keyboardOpen: MediaQuery.viewInsetsOf(context).bottom > 0,
              onScriptChanged: (_) async {},
            ),
          ),
        ),
      ),
    );
    await _filterUntranslated(tester);
    final field = find.widgetWithText(TextFormField, '译文');
    await tester.tap(field);
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 315);
    await tester.pump();
    expect(find.byTooltip('编辑工具'), findsNothing);
    await tester.enterText(field, '正在输入');
    await tester.pump();
    expect(field, findsOneWidget);
    expect(script.lines.single.translation, '正在输入');
    FocusManager.instance.primaryFocus?.unfocus();
    tester.view.viewInsets = const FakeViewPadding();
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(find.text('没有匹配的行'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shows the reference above the translation field and rejects a fourth line',
    (tester) async {
      final line = StoryLine(
        sourceIndex: 0,
        kind: StoryLineKind.dialogue,
        speaker: 'ミク',
        sourceText: '原文一\n原文二',
        reference: '参考一。\n参考二。\n参考三。',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EditorPage(
              script: ScriptDocument(name: 'event.json', lines: [line]),
              onScriptChanged: (_) async {},
            ),
          ),
        ),
      );
      final field = find.widgetWithText(TextFormField, '译文');
      expect(field, findsOneWidget);
      expect(find.text('原文一\n原文二'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text('参考一。\n参考二。\n参考三。')).dy,
        lessThan(tester.getTopLeft(field).dy),
      );
      expect(find.text('确认此行'), findsNothing);
      await tester.enterText(field, '合成一行。');
      await tester.pump();
      expect(line.translation, '合成一行。');
      await tester.enterText(field, '一。\n二。\n三。');
      await tester.pump();
      expect(line.translation, '一。\n二。\n三。');
      await tester.enterText(field, '一。\n二。\n三。\n四。');
      await tester.pump();
      expect(line.translation, '一。\n二。\n三。');
    },
  );

  testWidgets('limits scenes to one line and flags existing multiline text', (
    tester,
  ) async {
    final scene = StoryLine(
      sourceIndex: 0,
      kind: StoryLineKind.scene,
      speaker: '场景',
      sourceText: '场景原文',
      translation: '旧场景\n旧第二行',
      reference: '参考场景\n参考第二行',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(
            script: ScriptDocument(name: 'scene.json', lines: [scene]),
            onScriptChanged: (_) async {},
          ),
        ),
      ),
    );

    final field = find.widgetWithText(TextFormField, '场景译文');
    expect(scene.translation, '旧场景\n旧第二行');
    expect(find.text('译文超过 1 行 · 校对参考超过 1 行'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, '采用正文'))
          .onPressed,
      isNull,
    );
    await tester.enterText(field, '地点');
    await tester.pump();
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: field, matching: find.byType(TextField)),
          )
          .maxLines,
      1,
    );
    await tester.enterText(field, '地点\n第二行');
    await tester.pump();
    expect(StoryLine.textLineCount(scene.translation), 1);
  });

  testWidgets('synchronizes speaker translations and undoes them together', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(800, 1400)
      ..devicePixelRatio = 1;
    final script = ScriptDocument(
      name: 'speaker.json',
      lines: [
        for (final (index, speaker) in ['ミク', 'ミク', 'リン'].indexed)
          StoryLine(
            sourceIndex: index,
            kind: StoryLineKind.dialogue,
            speaker: speaker,
            sourceText: '原文',
          ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(
            script: script,
            onScriptChanged: (_) async {},
            translationWorkspace: TranslationWorkspaceState(cardLayout: false),
          ),
        ),
      ),
    );
    final speakers = find.widgetWithText(TextFormField, '说话人译名');
    expect(speakers, findsNWidgets(3));
    await tester.enterText(speakers.first, '初音 未来');
    await tester.pump();
    expect(script.lines.map((line) => line.speakerTranslation), [
      '初音 未来',
      '初音 未来',
      '',
    ]);
    expect(
      tester.widget<TextFormField>(speakers.at(1)).controller!.text,
      '初音 未来',
    );
    await tester.tap(find.byTooltip('撤销'));
    await tester.pump();
    expect(
      script.lines.every((line) => line.speakerTranslation.isEmpty),
      isTrue,
    );
  });

  testWidgets('refreshes an edited line after undo restores the model', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(1200, 2000)
      ..devicePixelRatio = 1;
    final script = ScriptDocument(
      name: 'controlled-editor.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '原文',
          translation: '旧译文。',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(script: script, onScriptChanged: (_) async {}),
        ),
      ),
    );
    await tester.pump();

    final translationField = find.widgetWithText(TextFormField, '译文');
    await tester.tap(translationField);
    await tester.enterText(translationField, '新译文。');
    await tester.pump();
    expect(find.text('新译文。'), findsOneWidget);

    await tester.tap(find.byTooltip('撤销'));
    await tester.pump();
    expect(find.text('旧译文。'), findsOneWidget);
    expect(script.lines.single.translation, '旧译文。');
  });
}

Future<void> _filterUntranslated(WidgetTester tester) async {
  await tester.tap(find.byTooltip('筛选与工作模式'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('只看未翻译'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('完成'));
  await tester.tap(find.text('完成'));
  await tester.pumpAndSettle();
}
