import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/activity_picker_row.dart';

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
                      label: '短标题',
                      selected: true,
                      banner: const SizedBox(width: 104, height: 48),
                      onTap: () {},
                    ),
                    ActivityPickerRow(
                      key: long,
                      label: '这是一个窄屏上会超过两行的较长活动标题',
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
