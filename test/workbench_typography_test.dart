import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/app/workbench_theme.dart';

void main() {
  testWidgets(
    'bundled font gives Chinese characters and Japanese kana equal advances',
    (tester) async {
      await tester.runAsync(() async {
        final font = FontLoader(workbenchFontFamily)
          ..addFont(rootBundle.load('assets/fonts/NotoSansCJKsc-VF.ttf'));
        await font.load();
      });

      final theme = workbenchTheme(Brightness.light);
      final style = theme.textTheme.bodyLarge!.copyWith(fontSize: 16);
      expect(style.fontFamily, workbenchFontFamily);
      expect(style.letterSpacing, 0);

      double width(String value, Locale locale) {
        final paragraph = TextPainter(
          text: TextSpan(
            text: value,
            style: style.copyWith(locale: locale),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final width = paragraph.width;
        paragraph.dispose();
        return width;
      }

      final chineseWidth = width('简体中文', const Locale('zh', 'CN'));
      expect(chineseWidth, closeTo(style.fontSize! * 4, 0.1));
      expect(width('かなカナ', const Locale('ja')), closeTo(chineseWidth, 0.1));
      expect(width('日本語文', const Locale('ja')), closeTo(chineseWidth, 0.1));
    },
  );
}
