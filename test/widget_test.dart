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
          body: EditorPage(script: script, onScriptChanged: (_) {}),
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
}
