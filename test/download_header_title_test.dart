import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/download_header_title.dart';

void main() {
  testWidgets('source appears beside the title without moving the tabs', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    Future<double> position(String? source) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DownloadHeaderTitle(
                        source: source,
                        titleColor: Colors.white,
                        sourceColor: Colors.white70,
                      ),
                    ),
                    const IconButton(
                      onPressed: null,
                      icon: Icon(Icons.more_vert),
                    ),
                    if (source != null)
                      const IconButton(
                        onPressed: null,
                        icon: Icon(Icons.refresh),
                      ),
                  ],
                ),
                const Text('故事'),
              ],
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.text('故事')).dy;
    }

    final top = await position(null);
    for (final name in ['Haruki NEO CN', '很长的下载源名称' * 10]) {
      expect(await position(name), top);
      final title = tester.getRect(find.text('下载'));
      final label = tester.getRect(find.text(name));
      expect(label.left, greaterThan(title.right));
      expect(label.center.dy, closeTo(title.center.dy, 1));
    }
    expect(await position(null), top);
    expect(tester.takeException(), isNull);
  });
}
