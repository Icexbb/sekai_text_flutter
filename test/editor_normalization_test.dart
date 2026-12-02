import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  test('weights punctuation, ASCII, and full-width characters', () {
    expect(translationLineWeight(' .a中 '), 11);
  });

  testWidgets('normalizes edited dialogue on blur in the same undo step', (
    tester,
  ) async {
    final script = ScriptDocument(
      name: 'auto-format.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '原文',
          translation: '旧文。',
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
    final field = find.widgetWithText(TextFormField, '译文');
    await tester.enterText(field, '欸...Hi?');
    await tester.pump();
    expect(script.lines.single.translation, '欸...Hi?');
    expect(find.text('最长行加权长度 3.5 · 字符数 7'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(script.lines.single.translation, '诶......Hi？');

    await tester.tap(find.byTooltip('撤销'));
    await tester.pump();
    expect(script.lines.single.translation, '旧文。');
  });
}
