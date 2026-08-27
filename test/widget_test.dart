import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('shows the mobile workspace', (tester) async {
    await tester.pumpWidget(const SekaiTextApp());

    expect(find.text('Sekai Text'), findsOneWidget);
    expect(find.text('翻译编辑'), findsOneWidget);

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(find.text('导入一个剧本 JSON 开始工作'), findsOneWidget);
  });

  testWidgets('offers mobile text size choices', (tester) async {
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

    await tester.tap(find.byType(DropdownButton<double>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('较大').last);

    expect(selectedScale, 1.15);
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
    await tester.pump();

    expect(find.text('待翻译原文'), findsOneWidget);
    expect(find.text('已翻译原文'), findsOneWidget);
    await tester.tap(find.text('只看未翻译'));
    await tester.pump();

    expect(find.text('待翻译原文'), findsOneWidget);
    expect(find.text('已翻译原文'), findsNothing);
  });

  testWidgets('shows an explicit drag handle in translation mode', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(1200, 2000)
      ..devicePixelRatio = 1;
    final script = ScriptDocument(
      name: 'drag-handle.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '第一句',
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.dialogue,
          speaker: '咲希',
          sourceText: '第二句',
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

    expect(find.byType(ReorderableListView), findsOneWidget);
    expect(find.byIcon(Icons.drag_handle), findsNWidgets(2));

    await tester.drag(
      find.byIcon(Icons.drag_handle).last,
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(script.lines.map((line) => line.speaker), ['咲希', '一歌']);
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

    await tester.tap(find.text('只看未翻译'));
    await tester.pump();
    expect(find.text('第一份待翻译原文'), findsOneWidget);

    await tester.tap(find.text('切换剧本'));
    await tester.pump();

    expect(find.text('第二份已翻译原文'), findsOneWidget);
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, '只看未翻译'))
          .selected,
      isFalse,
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

    final translationField = find.byType(TextFormField).last;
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
