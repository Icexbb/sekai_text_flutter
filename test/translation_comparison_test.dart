import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/editor/widgets/translation_comparison.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';
import 'package:sekai_text_flutter/models/text_difference.dart';

void main() {
  test('aligns changes on graphemes and normalizes line endings', () {
    final difference = compareTranslationText('甲👩‍🔧乙\r\n丙新', '甲👨‍🔧乙\n丙');
    expect(difference.current, [(start: 1, end: 6), (start: 10, end: 11)]);
    expect(difference.baseline, [(start: 1, end: 6)]);
    final deletion = compareTranslationText('甲乙', '甲删乙');
    expect(deletion.current, isEmpty);
    expect(deletion.currentGaps, [1]);
    expect(deletion.baselineGaps, isEmpty);
    expect(deletion.baseline, [(start: 1, end: 2)]);
  });

  testWidgets('shows loaded changes and independent reference highlights', (
    tester,
  ) async {
    final script = ScriptDocument(
      name: 'compare.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '原文',
          translation: '原稿。',
          reference: '参考。',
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
    final controller =
        tester.widget<TextFormField>(field).controller!
            as TranslationComparisonController;
    expect(controller.reference, '参考。');
    expect(controller.baseline, '原稿。');
    expect(find.text('载入时译文'), findsNothing);

    await tester.tap(field);
    await tester.enterText(field, '改稿。');
    await tester.pump();
    expect(find.text('载入时译文'), findsOneWidget);
    final context = tester.element(field);
    final span = controller.buildTextSpan(
      context: context,
      withComposing: false,
    );
    final changes = span.children!.cast<TextSpan>();
    expect(changes.first.text, '改');
    expect(changes.first.style!.decoration, TextDecoration.underline);

    await tester.tap(find.byTooltip('撤销'));
    await tester.pump();
    expect(script.lines.single.translation, '原稿。');
    expect(find.text('载入时译文'), findsNothing);

    await tester.tap(find.byTooltip('编辑工具'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('显示与比较'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('高亮参考差异'));
    await tester.pumpAndSettle();
    expect(find.text('参考。'), findsOneWidget);
    final current =
        tester.widget<TextFormField>(field).controller!
            as TranslationComparisonController;
    expect(current.reference, isNull);
    expect(current.baseline, '原稿。');
    await tester.ensureVisible(find.text('高亮载入后的修改'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('高亮载入后的修改'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    await tester.enterText(field, '稿。');
    await tester.pump();
    expect(find.text('载入时译文'), findsOneWidget);
    expect(current.baseline, isNull);

    await tester.tap(find.byTooltip('编辑工具'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('显示与比较'));
    await tester.pumpAndSettle();
    final showLoaded = find.widgetWithText(SwitchListTile, '显示载入时译文');
    await tester.ensureVisible(showLoaded);
    await tester.tap(showLoaded);
    await tester.pumpAndSettle();
    final highlightLoaded = find.text('高亮载入后的修改');
    await tester.ensureVisible(highlightLoaded);
    await tester.tap(highlightLoaded);
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.text('载入时译文'), findsNothing);
    expect(current.baseline, '原稿。');
    expect(tester.takeException(), isNull);
  });

  test('loaded translation is visible by default and persists when hidden', () {
    expect(
      TranslationWorkspaceState.fromJson({}).showLoadedTranslation,
      isTrue,
    );
    final saved = TranslationWorkspaceState.fromJson(
      TranslationWorkspaceState(showLoadedTranslation: false).toJson(),
    );
    expect(saved.showLoadedTranslation, isFalse);
    expect(saved.highlightModified, isTrue);
  });
}
