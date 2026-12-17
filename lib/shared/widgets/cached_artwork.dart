import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services.dart';

class CachedArtwork extends StatelessWidget {
  const CachedArtwork({
    super.key,
    required this.urls,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.label,
    this.cacheWidth,
    this.cardBundle,
    this.width,
    this.height,
  });

  final List<Uri> urls;
  final Widget fallback;
  final BoxFit fit;
  final String? label;
  final int? cacheWidth;
  final String? cardBundle;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return fallback;

    return Image(
      image: ResizeImage.resizeIfNeeded(
        cacheWidth,
        null,
        _ArtworkImage(urls, cardBundle),
      ),
      fit: fit,
      width: width,
      height: height,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          frame == null ? fallback : child,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}

class _ArtworkImage extends ImageProvider<_ArtworkImage> {
  _ArtworkImage(List<Uri> urls, this.cardBundle)
    : urls = List.unmodifiable(urls);

  final List<Uri> urls;
  final String? cardBundle;

  @override
  Future<_ArtworkImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _ArtworkImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: key._decode(decode), scale: 1);

  Future<ui.Codec> _decode(ImageDecoderCallback decode) async {
    final bytes = cardBundle == null
        ? await MediaStore.image(urls)
        : (await MediaStore.cardImage(cardBundle!, false, urls)).bytes;
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is _ArtworkImage &&
      cardBundle == other.cardBundle &&
      listEquals(urls, other.urls);

  @override
  int get hashCode => Object.hash(cardBundle, Object.hashAll(urls));
}
