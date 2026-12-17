import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/services.dart';

void main() {
  testWidgets('switches pages immediately and restores the saved language', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final directory = Directory.systemTemp.createTempSync('sekai-language-');
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      pathProvider,
      (_) async => directory.path,
    );
    addTearDown(() async {
      messenger.setMockMethodCallHandler(pathProvider, null);
      await directory.delete(recursive: true);
    });

    final selector = find.byType(DropdownButton<Locale>);
    Future<void> choose(String name) async {
      await tester.tap(selector);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(name).last);
      });
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const SekaiTextApp());
    expect(find.text('项目'), findsOneWidget);
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await choose('English');
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    await choose('繁體中文');
    expect(find.text('語言'), findsOneWidget);
    expect(find.text('下載'), findsOneWidget);

    Future<bool> waitFor(Future<bool> Function() check) async {
      for (var attempt = 0; attempt < 60; attempt++) {
        await tester.pump();
        if (await tester.runAsync(() async {
              await Future<void>.delayed(const Duration(milliseconds: 10));
              return check();
            }) ==
            true) {
          return true;
        }
      }
      return false;
    }

    expect(
      await waitFor(
        () async => await SettingsService.loadLanguage() == 'zh-Hant',
      ),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const SekaiTextApp());
    expect(
      await waitFor(() async => find.text('下載').evaluate().isNotEmpty),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
