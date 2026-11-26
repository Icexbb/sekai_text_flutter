import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/chapter_checklist.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('scrolls through all chapters and selects more than one', (
    tester,
  ) async {
    final chapters = List.generate(20, (index) {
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

    await tester.tap(find.text('章节 1'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('章节 20'), 220);
    await tester.tap(find.text('章节 20'));
    await tester.pump();
    expect(selected, {'1', '20'});
    expect(find.text('章节  2/20'), findsOneWidget);
    await tester.tap(find.text('全选'));
    await tester.pump();
    expect(selected, hasLength(20));
    await tester.tap(find.text('取消全选'));
    await tester.pump();
    expect(selected, isEmpty);
  });
}
