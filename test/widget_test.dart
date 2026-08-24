import 'package:flutter_test/flutter_test.dart';

import 'package:sekai_text_flutter/main.dart';

void main() {
  testWidgets('shows the mobile workspace', (tester) async {
    await tester.pumpWidget(const SekaiTextApp());

    expect(find.text('Sekai Text'), findsOneWidget);
    expect(find.text('翻译编辑'), findsOneWidget);

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(find.text('导入一个剧本 JSON 开始工作'), findsOneWidget);
  });
}
