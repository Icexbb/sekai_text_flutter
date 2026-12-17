import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/models.dart';
import 'package:sekai_text_flutter/shared/widgets/story_file_title.dart';

void main() {
  testWidgets(
    'phone shows the catalog number and episode above the category and source file',
    (tester) async {
      addTearDown(tester.view.reset);
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      const origin = StoryOrigin(
        'event_227_01.json',
        '活动剧情-Leo_need Memories-第01话',
        '#224 Leo/need Memories',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                const ListTile(
                  title: StoryFileTitle(origin),
                  trailing: Icon(Icons.more_horiz),
                ),
                StoryFileTitle(
                  StoryOrigin.resolve('角色剧情-东云彰人-第01话-akito01.json'),
                ),
                StoryFileTitle(
                  StoryOrigin.resolve('角色剧情-东云彰人-第02话-akito02.json'),
                ),
                StoryFileTitle(StoryOrigin.resolve('本地译稿.txt')),
              ],
            ),
          ),
        ),
      );
      final title = find.text('#224 Leo/need Memories 第1话');
      final tag = tester.getCenter(find.text('活动剧情'));
      expect(tester.getBottomLeft(title).dy, lessThan(tag.dy));
      expect(tester.getCenter(find.text(origin.fileName)).dy, tag.dy);
      expect(find.text('东云彰人 前篇'), findsOneWidget);
      expect(find.text('东云彰人 后篇'), findsOneWidget);
      expect(find.text('本地译稿.txt'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('project persists origin separately and accepts old joined names', () {
    const origin = StoryOrigin(
      'event_227_01.json',
      '活动剧情-Leo_need Memories-第01话',
      '#224 Leo/need Memories',
    );
    final script = ScriptDocument(
      name: origin.fileName,
      lines: [],
      origin: origin,
    );
    final saved = ProjectSnapshot.create(script.copy()).toJson();
    expect(saved['scriptName'], origin.fileName);
    final restored = ProjectSnapshot.fromJson(saved);
    expect(restored.script.origin?.headline, '#224 Leo/need Memories 第1话');
    saved.remove('storyLabel');
    saved.remove('eventTitle');
    saved['scriptName'] = '角色剧情-东云彰人-第02话-akito02.json';
    final old = ProjectSnapshot.fromJson(saved);
    expect(old.script.name, 'akito02.json');
    expect(old.script.origin?.headline, '东云彰人 后篇');
  });
}
