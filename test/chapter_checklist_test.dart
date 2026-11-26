import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/chapter_checklist.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('scrolls through all chapters and selects more than one', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final chapters = List.generate(100, (index) {
      final id = '${index + 1}';
      return StoryChapter(
        id: id,
        title: '章节 $id',
        assetName: '',
        url: '',
        fileName: '',
      );
    });
    final selected = <String>{};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => ChapterChecklist(
              chapters: chapters,
              fillAvailableHeight: true,
              selectedIds: selected,
              onToggle: (id, checked) => update(() {
                if (checked) {
                  selected.add(id);
                } else {
                  selected.remove(id);
                }
              }),
              onToggleAll: (checked) => update(() {
                selected.clear();
                if (checked) {
                  selected.addAll(chapters.map((chapter) => chapter.id));
                }
              }),
              onDetails: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(tester.widget<ListView>(find.byType(ListView)).shrinkWrap, isFalse);
    expect(tester.getSize(find.byType(ListView)).height, greaterThan(320));
    await tester.tap(find.text('章节 1'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('章节 20'), 220);
    await tester.tap(find.text('章节 20'));
    await tester.pump();
    expect(selected, {'1', '20'});
    expect(find.text('章节  2/100'), findsOneWidget);
    await tester.tap(find.text('全选'));
    await tester.pump();
    expect(selected, hasLength(100));
    await tester.tap(find.text('取消全选'));
    await tester.pump();
    expect(selected, isEmpty);
    semantics.dispose();
  });
  testWidgets(
    'groups map dialogue by archive year and shows names without avatars',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final chapters = [
        for (final (id, timestamp) in [
          (1, DateTime.utc(2024, 12, 31, 15).millisecondsSinceEpoch),
          (2, DateTime.utc(2024, 1, 1).millisecondsSinceEpoch),
        ])
          StoryChapter(
            id: '$id',
            title: '地图对话',
            areaName: '地点 $id',
            assetName: '',
            url: '',
            fileName: '',
            archivePublishedAt: timestamp,
            characterIds: const [99],
            areaDialogue: AreaDialogue(
              actionId: id,
              talkId: '000$id',
              batch: ('other', '其他'),
            ),
          ),
      ];
      var descending = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, update) => ChapterChecklist(
                chapters: chapters,
                selectedIds: const {},
                onToggle: (_, _) {},
                onToggleAll: (_) {},
                onDetails: (_) {},
                descending: descending,
                onSort: () => update(() => descending = !descending),
              ),
            ),
          ),
        ),
      );
      expect(find.text('角色99'), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.text('2024 年')).dy,
        lessThan(tester.getTopLeft(find.text('2025 年')).dy),
      );
      await tester.tap(find.byTooltip('切换为年份降序'));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('2025 年')).dy,
        lessThan(tester.getTopLeft(find.text('2024 年')).dy),
      );
      semantics.dispose();
    },
  );
}
