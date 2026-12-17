import '../../../l10n/ui_text.dart';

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
  final Future<({Uint8List bytes, bool saved})> Function(bool trained) load;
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
  late Future<({Uint8List bytes, bool saved})> image = widget.load(false);
  bool justSaved = false;
  bool get mobile => switch (Theme.of(context).platform) {
    TargetPlatform.android || TargetPlatform.iOS => true,
    _ => false,
  };

  void select(bool value) => setState(() {
    trained = value;
    message = null;
    justSaved = false;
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
        mobile ? box.localToGlobal(Offset.zero) & box.size : null,
      );
      if (!share) justSaved = true;
    } catch (error) {
      message = uiMessages.downloadFileActions26(
        share ? UiText.editorFiles28 : UiText.editorPage10,
        '$error',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return Column(
      children: [
        if (widget.story.hasTrainedArtwork)
          Wrap(
            spacing: 8,
            children: [
              for (final value in [false, true])
                ChoiceChip(
                  label: Text(
                    value
                        ? UiText.cardArtworkPreview1
                        : UiText.cardArtworkPreview2,
                  ),
                  selected: trained == value,
                  onSelected: busy
                      ? null
                      : (_) {
                          if (trained != value) select(value);
                        },
                ),
            ],
          ),
        FutureBuilder<({Uint8List bytes, bool saved})>(
          future: image,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AspectRatio(
                aspectRatio: 1.8,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final loaded = snapshot.data;
            if (loaded == null) {
              return TextButton.icon(
                onPressed: () => select(trained),
                icon: const Icon(Icons.refresh),
                label: Text(UiText.cardArtworkPreview3),
              );
            }
            final bytes = loaded.bytes;
            final saved = loaded.saved || justSaved;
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
                    if (!saved)
                      FilledButton.icon(
                        onPressed: busy ? null : () => send(bytes),
                        icon: const Icon(Icons.download_outlined),
                        label: Text(UiText.cardArtworkPreview4),
                      )
                    else if (!mobile)
                      Text(UiText.cardArtworkPreview5),
                    if (mobile)
                      OutlinedButton.icon(
                        onPressed: busy ? null : () => send(bytes, share: true),
                        icon: const Icon(Icons.share_outlined),
                        label: Text(UiText.cardArtworkPreview6),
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
}
