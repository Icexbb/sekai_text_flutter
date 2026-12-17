import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/download_file_title.dart';

void main() {
  testWidgets('keeps episode visible below a long story title on phones', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    final story = '活动剧情-${'很长的活动名称' * 8}';
    const episode = '第08话-event_memories_long_scenario_08.json';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: DownloadFileTitle('$story-$episode'),
                trailing: const Icon(Icons.more_horiz),
              ),
              const DownloadFileTitle('本地译稿.txt'),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text(episode)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text(story)).dy),
    );
    expect(find.text('本地译稿.txt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
