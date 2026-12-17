import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../models.dart';

class CardArtworkPreview extends StatefulWidget {
  const CardArtworkPreview({
    super.key,
    required this.story,
    required this.load,
    required this.export,
  });
  final StoryCollection story;
  final Future<Uint8List> Function(bool trained) load;
  final Future<String?> Function(
    Uint8List bytes,
    String bundle,
    bool trained,
    bool save,
    Rect? shareOrigin,
  )
  export;

  @override
  State<CardArtworkPreview> createState() => _CardArtworkPreviewState();
}

class _CardArtworkPreviewState extends State<CardArtworkPreview> {
  bool trained = false;
  bool busy = false;
  String? message;
  late Future<Uint8List> image = widget.load(false);

  void select(bool value) => setState(() {
    trained = value;
    message = null;
    image = widget.load(value);
  });

  Future<void> send(Uint8List bytes, {bool share = false}) async {
    setState(() {
      busy = true;
      message = null;
    });
    final box = context.findRenderObject() as RenderBox;
    try {
      message = await widget.export(
        bytes,
        widget.story.artworkBundle,
        trained,
        !share,
        Platform.isAndroid || Platform.isIOS
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      );
    } catch (error) {
      message = '${share ? '分享' : '保存'}失败：$error';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (widget.story.hasTrainedArtwork)
        Wrap(
          spacing: 8,
          children: [
            for (final value in [false, true])
              ChoiceChip(
                label: Text(value ? '特训后' : '特训前'),
                selected: trained == value,
                onSelected: busy
                    ? null
                    : (_) {
                        if (trained != value) select(value);
                      },
              ),
          ],
        ),
      FutureBuilder<Uint8List>(
        future: image,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AspectRatio(
              aspectRatio: 1.8,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final bytes = snapshot.data;
          if (bytes == null) {
            return TextButton.icon(
              onPressed: () => select(trained),
              icon: const Icon(Icons.refresh),
              label: const Text('卡图加载失败，重试'),
            );
          }
          return Column(
            children: [
              Image.memory(
                bytes,
                fit: BoxFit.contain,
                semanticLabel: widget.story.displayTitle,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: busy ? null : () => send(bytes),
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('保存卡图'),
                  ),
                  if (Platform.isAndroid || Platform.isIOS)
                    OutlinedButton.icon(
                      onPressed: busy ? null : () => send(bytes, share: true),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('分享卡图'),
                    ),
                ],
              ),
              if (message != null) Text(message!),
            ],
          );
        },
      ),
    ],
  );
}
