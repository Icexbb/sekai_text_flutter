import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/editor/widgets/translation_comparison.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('converts brackets in one event and undoes in one step', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    const original = '【甲】“乙”\n(丙)『丁』';
    final script = ScriptDocument(
      name: 'input.json',
      lines: [
        for (var i = 0; i < 2; i++)
          StoryLine(
            sourceIndex: i,
            kind: StoryLineKind.dialogue,
            speaker: '一歌',
            sourceText: '原文',
            translation: original,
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
    await tester.tap(find.byTooltip('事件操作').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('转换括号和引号'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('转换为「」'));
    await tester.pumpAndSettle();
    expect(script.lines.first.translation, '「甲」「乙」\n「丙」「丁」');
    expect(script.lines.last.translation, original);
    await tester.tap(find.byTooltip('撤销'));
    await tester.pumpAndSettle();
    expect(script.lines.first.translation, original);
  });

  testWidgets(
    'restores independent text size and markers, and inserts symbols',
    (tester) async {
      final line = StoryLine(
        sourceIndex: 0,
        kind: StoryLineKind.dialogue,
        speaker: '一歌',
        sourceText: '原文',
        translation: '上行。\n下行。',
      );
      final script = ScriptDocument(name: 'input.json', lines: [line]);
      final saved = TranslationWorkspaceState.fromJson(
        TranslationWorkspaceState(
          editorTextScale: 1.3,
          newlineMarker: EditorNewlineMarker.arrow,
        ).toJson(),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EditorPage(
              script: script,
              translationWorkspace: saved,
              onScriptChanged: (_) async {},
            ),
          ),
        ),
      );
      final markers = find.byWidgetPredicate(
        (widget) =>
            widget is TranslationGapMarkers && widget.newlineSymbol == '↵',
      );
      expect(tester.widget<TranslationGapMarkers>(markers).newlineOffsets, [3]);
      final field = find.widgetWithText(TextFormField, '译文');
      final input = find.descendant(
        of: field,
        matching: find.byType(TextField),
      );
      final body = Theme.of(tester.element(input))
          .textTheme
          .bodyMedium!
          .fontSize!;
      expect(
        tester.widget<TextField>(input).style!.fontSize,
        closeTo(body * 1.3, 0.01),
      );

      await tester.tap(find.byTooltip('事件操作'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('插入特殊字符'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('♪'));
      await tester.pumpAndSettle();
      expect(line.translation, '上行。\n下行。♪');
      expect(tester.takeException(), isNull);
    },
  );
}
