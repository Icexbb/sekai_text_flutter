import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/main.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('Windows drops load a script before reference and translation', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('sekai_drop_test');
    addTearDown(() => directory.deleteSync(recursive: true));
    final scriptFile = File('${directory.path}/episode.ASSET')
      ..writeAsStringSync('''
      {"ScenarioId":"episode","Snippets":[{"Action":1},{"Action":1}],
       "TalkData":[{"WindowDisplayName":"一歌","Body":"原文甲"},
                   {"WindowDisplayName":"一歌","Body":"原文乙"}]}
      ''');
    final referenceFile = File('${directory.path}/reference.txt')
      ..writeAsStringSync('一歌：参考甲\n一歌：参考乙');
    final translationFile = File('${directory.path}/translation.txt')
      ..writeAsStringSync('一歌：译文甲\n一歌：译文乙');
    final invalidFile = File('${directory.path}/invalid.txt')
      ..writeAsStringSync('一歌：条数不匹配');

    const codec = StandardMethodCodec();
    final messenger = tester.binding.defaultBinaryMessenger;
    Future<void> drag(String method, {File? file, bool upper = true}) async {
      final response = Completer<void>();
      await messenger.handlePlatformMessage(
        'sekai_text/windows_drop',
        codec.encodeMethodCall(
          MethodCall(method, {'path': file?.path, 'upper': upper}),
        ),
        (_) => response.complete(),
      );
      await response.future;
    }

    Future<void> drop(File file, {bool upper = true}) async {
      await tester.runAsync(() => drag('drop', file: file, upper: upper));
      await tester.pump();
    }

    ScriptDocument? script;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setHostState) => EditorPage(
              script: script,
              enableFileDrop: true,
              onScriptChanged: (value) async {
                setHostState(() => script = value);
              },
            ),
          ),
        ),
      ),
    );

    await drop(translationFile);
    expect(find.text('请先拖入剧本，再载入翻译文件'), findsOneWidget);
    await drop(scriptFile);
    expect(script?.lines, hasLength(2));

    await drag('hover', file: referenceFile);
    await tester.pump();
    expect(find.text('载入校对参考'), findsOneWidget);
    expect(find.text('载入当前译文'), findsOneWidget);
    await drag('leave');
    await tester.pump();
    expect(find.text('载入校对参考'), findsNothing);

    await drop(referenceFile);
    expect(script!.lines.first.reference, '参考甲');
    expect(script!.lines.first.translation, isEmpty);
    await drop(invalidFile, upper: false);
    expect(find.textContaining('翻译条目与剧本不匹配'), findsOneWidget);
    expect(script!.lines.first.translation, isEmpty);
    await drop(translationFile, upper: false);
    expect(script!.lines.first.translation, '译文甲');
    expect(script!.lines.first.reference, '参考甲');
    expect(scriptFile.existsSync(), isTrue);
    expect(referenceFile.readAsStringSync(), '一歌：参考甲\n一歌：参考乙');
    expect(translationFile.readAsStringSync(), '一歌：译文甲\n一歌：译文乙');

    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: const TargetPlatformVariant({TargetPlatform.windows}));
}
