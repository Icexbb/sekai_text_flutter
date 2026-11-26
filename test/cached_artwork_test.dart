import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/shared/widgets/cached_artwork.dart';

void main() {
  testWidgets('restores cached artwork on its first frame after remounting', (
    tester,
  ) async {
    CachedArtwork artwork() => CachedArtwork(
      urls: [Uri.parse('https://example.invalid/avatar.png')],
      fallback: const Text('头像占位'),
      cacheWidth: 32,
      width: 32,
      height: 32,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    final context = tester.element(find.byType(SizedBox));
    final first = artwork().build(context) as Image;
    final key = await first.image.obtainKey(ImageConfiguration.empty);
    final cache = PaintingBinding.instance.imageCache;
    addTearDown(() => cache.evict(key));

    final recorder = ui.PictureRecorder();
    Canvas(recorder);
    final picture = recorder.endRecording();
    final bitmap = picture.toImageSync(32, 32);
    picture.dispose();
    cache.putIfAbsent(
      key,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: bitmap)),
      ),
    );

    await tester.pumpWidget(MaterialApp(home: artwork()));
    expect(find.text('头像占位'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pumpWidget(MaterialApp(home: artwork()));
    expect(find.text('头像占位'), findsNothing);
  });
}
