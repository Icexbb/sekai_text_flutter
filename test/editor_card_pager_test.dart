import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('swipes and edits individual cards, then returns to the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final script = ScriptDocument(
      name: 'cards.json',
      lines: [
        for (var i = 1; i <= 3; i++)
          StoryLine(
            sourceIndex: i - 1,
            originalNumber: i,
            kind: StoryLineKind.dialogue,
            speaker: '一歌',
            sourceText: '原文第$i条',
          ),
      ],
    );
    TranslationWorkspaceState? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(
            script: script,
            onScriptChanged: (_) async {},
            onTranslationWorkspaceChanged: (value) => saved = value,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('筛选与工作模式'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('逐卡编辑'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('原文第2条').hitTestable(), findsNothing);
    await tester.drag(find.byType(PageView), const Offset(-370, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(saved?.lineKey, 'dialog:2');
    expect(
      TranslationWorkspaceState.fromJson(saved!.toJson()).cardLayout,
      isTrue,
    );
    final field = find.widgetWithText(TextFormField, '译文').hitTestable();
    await tester.enterText(field, '第二条译文。');
    await tester.pumpAndSettle();
    expect(script.lines[1].translation, '第二条译文。');
    await tester.tap(find.byTooltip('上一张卡片'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.text('下一未译'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);

    await tester.tap(find.byTooltip('筛选与工作模式'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('逐卡编辑'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsNothing);
    expect(find.text('原文第3条').hitTestable(), findsOneWidget);
  });
}
