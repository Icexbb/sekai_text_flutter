import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets(
    'keeps editor actions usable on a narrow screen with large text',
    (tester) async {
      addTearDown(tester.view.reset);
      tester.view
        ..physicalSize = const Size(320, 740)
        ..devicePixelRatio = 1;
      final script = ScriptDocument(
        name: 'Leo/need 活动剧情 · 第三话',
        lines: [
          StoryLine(
            sourceIndex: 0,
            kind: StoryLineKind.dialogue,
            speaker: '一歌',
            sourceText: '第一条原文',
            translation: '第一条译文。',
          ),
          StoryLine(
            sourceIndex: 1,
            kind: StoryLineKind.dialogue,
            speaker: '咲希',
            sourceText: '第二条原文',
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
          home: Scaffold(
            body: EditorPage(script: script, onScriptChanged: (_) async {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('保存').hitTestable(), findsOneWidget);
      expect(find.text('导入').hitTestable(), findsOneWidget);

      await tester.tap(find.byTooltip('跳转到下一条'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('下一未译'));
      await tester.pumpAndSettle();
      expect(find.text('第二条原文').hitTestable(), findsOneWidget);

      await tester.tap(find.byTooltip('切换到列表模式'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('切换到卡片模式').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('jumps through lazy cards, wraps, and reveals filtered context', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(390, 760)
      ..devicePixelRatio = 1;
    final script = ScriptDocument(
      name: 'navigation.json',
      lines: [
        for (var i = 1; i <= 40; i++)
          StoryLine(
            sourceIndex: i - 1,
            kind: StoryLineKind.dialogue,
            speaker: '一歌',
            sourceText: '第 $i 条原文',
            translation: switch (i) {
              30 || 39 => '',
              35 => '缺少句号',
              _ => '译文。',
            },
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
    final search = find.widgetWithText(TextField, '搜索角色或文本');
    await tester.enterText(search, '#1');
    await tester.pumpAndSettle();
    expect(find.text('第 1 条原文').hitTestable(), findsOneWidget);
    expect(find.text('第 2 条原文'), findsNothing);

    Future<void> jump(String action, int number) async {
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(find.text('第 $number 条原文').hitTestable(), findsOneWidget);
    }

    await jump('下一未译', 30);
    expect(find.textContaining('已显示全部条目'), findsOneWidget);
    await jump('下一未译', 39);
    await jump('下一未译', 30);
    await jump('下一提示', 35);

    await tester.enterText(search, '#35');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('事件操作').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('查看上下文'));
    await tester.pumpAndSettle();
    expect(find.text('第 35 条原文').hitTestable(), findsOneWidget);
    expect(find.text('第 36 条原文'), findsOneWidget);
  });
}
