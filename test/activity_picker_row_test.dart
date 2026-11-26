import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/activity_picker_row.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets(
    'activity rows share a height even with long titles and scaled text',
    (tester) async {
      const short = ValueKey('short');
      const long = ValueKey('long');
      Widget page(double scale) => MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: 320,
                child: Column(
                  children: [
                    ActivityPickerRow(
                      key: short,
                      story: const StoryCollection(
                        id: 'event:227',
                        title: '# 224 · 活动 ID 227 · 短标题',
                        eventNumber: 224,
                        category: StoryCategory.event,
                        chapters: [],
                      ),
                      selected: true,
                      banner: const SizedBox(width: 104, height: 48),
                      onTap: () {},
                    ),
                    ActivityPickerRow(
                      key: long,
                      story: const StoryCollection(
                        id: 'event:226',
                        title: '这是一个窄屏上会超过两行的较长活动标题',
                        eventNumber: 223,
                        category: StoryCategory.event,
                        chapters: [],
                      ),
                      selected: false,
                      banner: const SizedBox(width: 104, height: 48),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(page(1));
      expect(find.text('短标题'), findsOneWidget);
      expect(find.text('#224'), findsOneWidget);
      expect(find.text('活动 ID 227'), findsOneWidget);
      final standard = tester.getSize(find.byKey(short)).height;
      expect(tester.getSize(find.byKey(long)).height, standard);

      await tester.pumpWidget(page(2));
      final large = tester.getSize(find.byKey(short)).height;
      expect(large, greaterThan(standard));
      expect(tester.getSize(find.byKey(long)).height, large);
      expect(tester.takeException(), isNull);
    },
  );
}
