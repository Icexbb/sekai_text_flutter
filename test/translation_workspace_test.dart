import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/editor/editor_page.dart'
    show ProjectSaveState;
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets(
    'restores the edited card, display options and loaded translation',
    (tester) async {
      final script = ScriptDocument(
        name: 'resume.json',
        lines: [
          for (var i = 1; i <= 14; i++)
            StoryLine(
              sourceIndex: i - 1,
              originalNumber: i,
              kind: StoryLineKind.dialogue,
              speaker: '一歌',
              sourceText: '原文 $i',
              translation: i == 12 ? '后来改过。' : '当前正文。',
              reference: i == 12 ? '校对参考。' : '',
            ),
        ],
      );
      final original = ProjectSnapshot.create(script).withScript(
        script,
        translationWorkspace: TranslationWorkspaceState(
          lineKey: 'dialog:12',
          showReference: false,
          exportFormat: TranslationExportFormat.legacy,
          loaded: {'dialog:12': (body: '最初载入。', speaker: '')},
        ),
      );

      final restored = ProjectSnapshot.fromJson(original.toJson());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EditorPage(
              script: restored.script,
              translationWorkspace: restored.translationWorkspace,
              onScriptChanged: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('原文 12').hitTestable(), findsOneWidget);
      expect(find.text('最初载入。'), findsOneWidget);
      expect(find.text('校对参考。'), findsNothing);
      expect(restored.translationWorkspace?.lineKey, 'dialog:12');
      expect(
        restored.translationWorkspace?.exportFormat,
        TranslationExportFormat.legacy,
      );
    },
  );

  testWidgets('distinguishes pending, saved and failed local project writes', (
    tester,
  ) async {
    final script = ScriptDocument(name: 'save.json', lines: []);
    final state = ValueNotifier(ProjectSaveState.pending);
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorPage(
            script: script,
            projectSaveState: state,
            onRetryProjectSave: () => state.value = ProjectSaveState.pending,
            onScriptChanged: (_) async {},
          ),
        ),
      ),
    );
    expect(find.text(ProjectSaveState.pending.label), findsOneWidget);
    state.value = ProjectSaveState.failed;
    await tester.pump();
    expect(find.text(ProjectSaveState.saved.label), findsNothing);
    await tester.tap(find.text(ProjectSaveState.failed.label));
    await tester.pump();
    expect(find.text(ProjectSaveState.pending.label), findsOneWidget);
    state.value = ProjectSaveState.saved;
    await tester.pump();
    expect(find.text('已保存到项目'), findsOneWidget);
  });

  test('keeps an explicitly empty baseline while reading legacy snapshots', () {
    final script = ScriptDocument(name: 'legacy.json', lines: []);
    final legacy = ProjectSnapshot.create(script);
    expect(
      ProjectSnapshot.fromJson(legacy.toJson()).translationWorkspace,
      isNull,
    );
    final saved = legacy.withScript(
      script,
      translationWorkspace: TranslationWorkspaceState(),
    );
    final restored = ProjectSnapshot.fromJson(saved.toJson());
    expect(restored.translationWorkspace?.loaded, isEmpty);
  });
}
