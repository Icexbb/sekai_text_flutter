import 'package:flutter/material.dart';

import '../../../models.dart';
import '../../../services.dart';
import '../../../shared/widgets/cached_artwork.dart';

class AreaDialogueCast extends StatelessWidget {
  const AreaDialogueCast({required this.characterIds, super.key});

  final List<int> characterIds;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 5,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [for (final id in characterIds) _character(context, id)],
  );

  Widget _character(BuildContext context, int id) {
    final name = StoryCatalog.characterLabel(id);
    final uri = CharacterImageService.avatarUriForId(id);
    final fallback = Text(name, style: Theme.of(context).textTheme.labelSmall);
    if (uri == null) return fallback;
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: CachedArtwork(
        urls: [uri],
        fallback: fallback,
        label: name,
        cacheWidth: 64,
        width: 24,
        height: 24,
      ),
    );
  }
}
