import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/catalog_tabs.dart';
import 'package:sekai_text_flutter/l10n/app_localizations_en.dart';
import 'package:sekai_text_flutter/l10n/ui_text.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('mouse drag reveals and selects the last story category', (
    tester,
  ) async {
    uiMessages = AppLocalizationsEn();
    addTearDown(() => uiMessages = sourceMessages);
    StoryCategory? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 250,
              child: CatalogCategoryStrip(
                selected: StoryCategory.main,
                onSelected: (category) => selected = category,
              ),
            ),
          ),
        ),
      ),
    );
    final last = find.text(UiText.catalogTabs4);
    expect(last.hitTestable(), findsNothing);
    await tester.drag(
      find.byType(CatalogCategoryStrip),
      const Offset(-600, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, closeTo(position.maxScrollExtent, 1));
    expect(last.hitTestable(), findsOneWidget);
    await tester.tap(last);
    expect(selected, StoryCategory.area);
  });
}
