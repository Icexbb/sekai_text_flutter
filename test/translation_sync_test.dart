import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  test('keeps sync choices in project snapshots and defaults old projects', () {
    final script = ScriptDocument(name: 'sync.json', lines: []);
    final project = ProjectSnapshot.create(script)
        .withScript(script, translationSync: (scenes: false, speakers: true));
    expect(
      ProjectSnapshot.fromJson(project.withScrollOffset(50).toJson())
          .translationSync,
      (scenes: false, speakers: true),
    );
    final legacy = project.toJson()..remove('syncSceneTranslations');
    expect(
      ProjectSnapshot.fromJson(legacy).translationSync,
      defaultTranslationSync,
    );
  });

  testWidgets('syncs matching scene text as one edit and supports opting out', (
    tester,
  ) async {
    final script = ScriptDocument(
      name: 'sync.json',
      lines: [
        for (final (index, original) in ['大厅', '大厅', '走廊'].indexed)
          StoryLine(
            sourceIndex: index,
            kind: StoryLineKind.scene,
            speaker: '',
            sourceText: original,
          ),
      ],
    );
    TranslationSyncOptions? options;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(
            script: script,
            onScriptChanged: (_) async {},
            onTranslationSyncChanged: (value) => options = value,
          ),
        ),
      ),
    );
    final field = find.widgetWithText(TextFormField, '场景译文').first;
    await tester.tap(field);
    await tester.enterText(field, '主大厅');
    await tester.pump();
    expect(script.lines.map((line) => line.translation), ['主大厅', '主大厅', '']);
    await tester.tap(find.byTooltip('撤销'));
    await tester.pump();
    expect(script.lines.map((line) => line.translation), ['', '', '']);

    await tester.tap(find.byTooltip('编辑工具'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('显示与比较'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('同步相同场景译文'));
    await tester.pumpAndSettle();
    expect(options, (scenes: false, speakers: true));
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    await tester.enterText(field, '仅此条');
    await tester.pump();
    expect(script.lines.map((line) => line.translation), ['仅此条', '', '']);
  });
}
