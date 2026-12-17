import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/download_file_title.dart';

void main() {
  testWidgets('shows full event titles and episode tags on phones', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    final story = '夏日-星空' * 8;
    const name = 'event_231_03.json';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ListTile(
                title: DownloadFileTitle(
                  name,
                  storyLabel: '活动剧情-旧名称-第03话',
                  eventTitle: '#227 $story',
                ),
                trailing: const Icon(Icons.more_horiz),
              ),
              const DownloadFileTitle('活动剧情-往日-第08话-old.json'),
              const DownloadFileTitle(
                'event_227_12.json',
                storyLabel: '活动剧情-夏日星空-第12话',
              ),
              const DownloadFileTitle(
                '主线剧情-VIRTUAL SINGER-第1章第01话-vsleo_01_01.json',
              ),
              const DownloadFileTitle('本地译稿.txt'),
            ],
          ),
        ),
      ),
    );
    final tags = tester.getCenter(find.text('第03话'));
    expect(tags.dy, greaterThan(tester.getBottomLeft(find.text(name)).dy));
    final title = find.text('#227 $story');
    expect(tester.widget<Text>(title).maxLines, isNull);
    expect(tester.getBottomLeft(title).dy, lessThan(tags.dy));
    expect(find.text('#227 夏日星空'), findsOneWidget);
    expect(find.text('第1章第01话'), findsOneWidget);
    expect(tester.getCenter(find.text('活动剧情').first).dy, tags.dy);
    expect(find.text('old.json'), findsOneWidget);
    expect(find.text('往日'), findsOneWidget);
    expect(find.text('本地译稿.txt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
