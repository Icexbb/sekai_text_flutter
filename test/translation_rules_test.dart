import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  StoryLine line() => StoryLine(
    sourceIndex: 0,
    kind: StoryLineKind.dialogue,
    speaker: '一歌',
    sourceText: '原文',
    translation: 'Project 25!',
  );

  test(
    'preserves saved checks and applies captured text during replacement',
    () {
      final rules = TranslationRules.fromJson({
        'defaultChecks': false,
        'defaultReplacements': false,
        'entries': [
          {'kind': 'check', 'pattern': 'Project', 'value': '检查专名'},
          {'kind': 'replace', 'pattern': r'Project (\d+)', 'value': r'企划 $1'},
          {'kind': 'check', 'pattern': '[', 'value': '无效规则'},
        ],
      });
      final restored = TranslationRules.fromJson(rules.toJson());
      final dialogue = line();
      expect(restored.entries, hasLength(2));
      expect(validateLine(dialogue, rules: restored).messages, ['第 1 行：检查专名']);
      expect(
        ScriptDocument.normalizeTranslation(dialogue, rules: restored),
        isTrue,
      );
      expect(dialogue.translation, '企划 25!');
    },
  );

  testWidgets('adds a project rule and updates visible checks', (tester) async {
    final script = ScriptDocument(name: 'rules.json', lines: [line()]);
    TranslationWorkspaceState? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(
            script: script,
            onTranslationWorkspaceChanged: (value) => saved = value,
            onScriptChanged: (_) async {},
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('编辑工具'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('检查与替换规则'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加规则'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, '正则表达式'),
      'Project',
    );
    await tester.enterText(find.widgetWithText(TextFormField, '提示文字'), '核对专名');
    await tester.tap(find.text('保存规则'));
    await tester.pumpAndSettle();
    expect(saved?.rules.entries.single.value, '核对专名');
    expect(find.textContaining('第 1 行：核对专名'), findsOneWidget);
  });
}
