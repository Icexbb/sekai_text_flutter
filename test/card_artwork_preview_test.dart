import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/features/download/widgets/card_artwork_preview.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  testWidgets('exports only the loaded version of the card', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    final normal = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIW2NgYGD4DwABBAEAHnOcQAAAAABJRU5ErkJggg==',
    );
    final trained = Uint8List.fromList(normal);
    final pending = Completer<Uint8List>();
    final saved = <String, Uint8List>{};
    final actions = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CardArtworkPreview(
            story: const StoryCollection(
              id: 'character:1',
              title: '一歌',
              category: StoryCategory.character,
              chapters: [],
              artworkBundle: 'res001_no001',
              hasTrainedArtwork: true,
            ),
            load: (after) async => (
              bytes: after ? await pending.future : normal,
              saved: saved.containsKey(
                'res001_no001/${StoryDataSource.cardImageName(after)}',
              ),
            ),
            export: (bytes, bundle, trained, save, shareOrigin) async {
              if (shareOrigin != null) actions.add(save);
              if (!save) return null;
              saved['$bundle/${StoryDataSource.cardImageName(trained)}'] =
                  bytes;
              return '卡图已保存';
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存卡图'));
    await tester.pumpAndSettle();
    expect(saved['res001_no001/card_normal.png'], same(normal));
    expect(find.text('保存卡图'), findsNothing);
    expect(find.text('分享卡图'), findsOneWidget);
    await tester.tap(find.text('特训后'));
    await tester.pump();
    expect(find.text('保存卡图'), findsNothing);
    pending.complete(trained);
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存卡图'));
    await tester.pumpAndSettle();
    expect(saved['res001_no001/card_after_training.png'], same(trained));
    await tester.tap(find.text('特训前'));
    await tester.pumpAndSettle();
    expect(find.text('保存卡图'), findsNothing);
    await tester.tap(find.text('分享卡图'));
    await tester.pumpAndSettle();
    expect(actions, [true, true, false]);
  });
}
