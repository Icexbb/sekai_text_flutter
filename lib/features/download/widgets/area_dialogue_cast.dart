import 'package:flutter/material.dart';

import '../../../models.dart';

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
    final fallback = Text(name, style: Theme.of(context).textTheme.labelSmall);
    if (id < 1 || id > 31) return fallback;
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: Image.asset(
        'assets/characters/chr_$id.png',
        width: 24,
        height: 24,
        cacheWidth: (24 * MediaQuery.devicePixelRatioOf(context)).ceil(),
        fit: BoxFit.contain,
        semanticLabel: name,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}
