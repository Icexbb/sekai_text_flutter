import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services.dart';

class CachedArtwork extends StatefulWidget {
  const CachedArtwork({
    super.key,
    required this.urls,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.label,
    this.cacheWidth,
    this.width,
    this.height,
  });

  final List<Uri> urls;
  final Widget fallback;
  final BoxFit fit;
  final String? label;
  final int? cacheWidth;
  final double? width;
  final double? height;

  @override
  State<CachedArtwork> createState() => _CachedArtworkState();
}

class _CachedArtworkState extends State<CachedArtwork> {
  Future<Uint8List>? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CachedArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.urls, widget.urls)) _load();
  }

  void _load() =>
      _bytes = widget.urls.isEmpty ? null : MediaStore.image(widget.urls);

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: _bytes,
    builder: (context, snapshot) {
      final bytes = snapshot.connectionState == ConnectionState.done
          ? snapshot.data
          : null;
      if (bytes == null) return widget.fallback;
      return Image.memory(
        bytes,
        fit: widget.fit,
        cacheWidth: widget.cacheWidth,
        width: widget.width,
        height: widget.height,
        semanticLabel: widget.label,
        excludeFromSemantics: widget.label == null,
        errorBuilder: (context, error, stackTrace) => widget.fallback,
      );
    },
  );
}
