import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  test('defaults to cards and preserves explicitly saved list layout', () {
    expect(TranslationWorkspaceState.fromJson({}).cardLayout, isTrue);
    final savedList = TranslationWorkspaceState(cardLayout: false);
    expect(
      TranslationWorkspaceState.fromJson(savedList.toJson()).cardLayout,
      isFalse,
    );
  });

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
            sourceText: i == 2 ? '原文第2条\n第二行\n第三行' : '原文第$i条',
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
    expect(find.text('卡片模式'), findsOneWidget);
    final swipe = find.byKey(const ValueKey('editor-card-swipe'));
    final tilt = find.byKey(const ValueKey('editor-card-tilt'));
    expect(swipe, findsOneWidget);
    final card = find.descendant(of: tilt, matching: find.byType(Card));
    final frame = tester.getSize(card);
    final cardBounds = tester.getRect(card);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.textContaining('原文第2条').hitTestable(), findsNothing);
    final gesture = await tester.startGesture(tester.getCenter(swipe));
    await gesture.moveBy(const Offset(-40, 0));
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    expect(tester.widget<Transform>(tilt).transform.storage[1], isNot(0));
    await tester.pump(const Duration(milliseconds: 150));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(
      tester.widget<Transform>(tilt).transform.storage[1],
      closeTo(0, 0.002),
    );
    final pendingSwipe = await tester.startGesture(tester.getCenter(swipe));
    await pendingSwipe.moveBy(const Offset(-260, 0));
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);
    final preview = find.textContaining('原文第2条');
    expect(preview, findsOneWidget);
    expect(
      find.ancestor(of: preview, matching: find.byType(ExcludeFocus)),
      findsWidgets,
    );
    await pendingSwipe.up();
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(tester.getSize(card), frame);
    expect(saved?.lineKey, 'dialog:2');
    expect(
      TranslationWorkspaceState.fromJson(saved!.toJson()).cardLayout,
      isTrue,
    );
    final field = find.widgetWithText(TextFormField, '译文').hitTestable();
    await tester.enterText(field, '第二条译文。');
    await tester.pumpAndSettle();
    expect(script.lines[1].translation, '第二条译文。');
    final overlay = find.byKey(const ValueKey('editor-card-return'));
    final readingArea = find.textContaining('原文第2条').hitTestable();
    final cancelledReturn = await tester.startGesture(
      tester.getCenter(readingArea),
    );
    await cancelledReturn.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(overlay, findsOneWidget);
    await cancelledReturn.cancel();
    await tester.pumpAndSettle();
    expect(overlay, findsNothing);
    expect(find.text('2 / 3'), findsOneWidget);
    final returning = await tester.startGesture(tester.getCenter(readingArea));
    await returning.moveBy(const Offset(250, 0));
    await tester.pump();
    expect(
      find.descendant(of: overlay, matching: find.text('原文第1条')),
      findsOneWidget,
    );
    final shift = tester.widget<FractionalTranslation>(overlay).translation;
    expect(shift.dx, inExclusiveRange(-1, 0));
    expect(shift.dy, 0);
    final entry = tester.widget<FractionalTranslation>(overlay);
    final arc = entry.child! as Transform;
    final rotation = arc.child! as Transform;
    expect(arc.transform.storage[13], greaterThan(0));
    expect(rotation.transform.storage[1], lessThan(0));
    expect(find.text('2 / 3'), findsOneWidget);
    await returning.up();
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.text('下一未译'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);

    await tester.tap(find.byTooltip('筛选与工作模式'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('卡片模式'),
      ),
      findsNothing,
    );
    await tester.tap(find.text('只看未翻译'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    final progress = find.byKey(const ValueKey('editor-card-progress'));
    final scrub = await tester.startGesture(tester.getCenter(progress));
    await scrub.moveBy(const Offset(32, 0));
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.text('原文第1条'), findsOneWidget);
    final scrubTarget = find.byKey(const ValueKey('editor-card-scrub-target'));
    final previewCard = find.descendant(
      of: scrubTarget,
      matching: find.byType(Card),
    );
    expect(tester.getSize(previewCard), frame);
    await tester.pump(const Duration(milliseconds: 45));
    expect(
      tester.widget<FractionalTranslation>(overlay).translation.dx,
      isNegative,
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(previewCard), cardBounds);
    expect(saved?.lineKey, 'dialog:3');
    await scrub.cancel();
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    final scrubAgain = await tester.startGesture(tester.getCenter(progress));
    await scrubAgain.moveBy(const Offset(32, 0));
    await tester.pump();
    await scrubAgain.up();
    await tester.pumpAndSettle();
    expect(saved?.lineKey, 'dialog:1');
    expect(find.text('1 / 3'), findsOneWidget);

    await tester.tapAt(tester.getCenter(progress) + const Offset(20, 0));
    await tester.pump();
    final animatedPreview = find.byKey(const ValueKey(('scrub', 1)));
    expect(animatedPreview, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 45));
    expect(animatedPreview, findsOneWidget);
    expect(tester.widget<Transform>(tilt).transform.storage[1], isNegative);
    expect(saved?.lineKey, 'dialog:1');
    final ticks = find.byKey(const ValueKey('editor-card-progress-ticks'));
    final beforeScroll = tester.widget<CustomPaint>(ticks).painter!;
    await tester.pump(const Duration(milliseconds: 45));
    expect(
      tester.widget<CustomPaint>(ticks).painter!.shouldRepaint(beforeScroll),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(saved?.lineKey, 'dialog:3');

    await tester.tap(find.text('卡片模式'));
    await tester.pumpAndSettle();
    expect(swipe, findsNothing);
    expect(find.text('列表模式'), findsOneWidget);
    expect(find.text('原文第3条').hitTestable(), findsOneWidget);
  });
}
