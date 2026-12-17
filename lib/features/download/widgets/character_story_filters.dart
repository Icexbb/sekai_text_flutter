import '../../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

import '../../../models.dart';

class CharacterStoryFilters extends StatelessWidget {
  const CharacterStoryFilters({
    required this.characterIds,
    required this.rarities,
    required this.characterId,
    required this.rarity,
    required this.onCharacterChanged,
    required this.onRarityChanged,
    super.key,
  });

  final List<int> characterIds;
  final List<String> rarities;
  final int characterId;
  final String rarity;
  final ValueChanged<int> onCharacterChanged;
  final ValueChanged<String> onRarityChanged;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            key: ValueKey(('character', characterId)),
            initialValue: characterId,
            isExpanded: true,
            decoration: InputDecoration(labelText: UiText.catalogFilters1),
            items: [
              DropdownMenuItem(value: 0, child: Text(UiText.catalogFilters3)),
              for (final id in characterIds)
                DropdownMenuItem(
                  value: id,
                  child: Text(
                    StoryCatalog.characterLabel(id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => onCharacterChanged(value ?? 0),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: DropdownButtonFormField<String>(
            key: ValueKey(('rarity', rarity)),
            initialValue: rarity,
            isExpanded: true,
            decoration: InputDecoration(labelText: UiText.catalogFilters4),
            items: [
              DropdownMenuItem(value: '', child: Text(UiText.catalogFilters5)),
              for (final value in rarities)
                DropdownMenuItem(
                  value: value,
                  child: Text(cardRarityLabel(value)),
                ),
            ],
            onChanged: (value) => onRarityChanged(value ?? ''),
          ),
        ),
      ],
    );
  }
}

String cardRarityLabel(String value) {
  if (value == 'rarity_birthday') return UiText.characterStoryFilters1;
  final match = RegExp(r'^rarity_(\d+)$').firstMatch(value);
  return match == null
      ? value
      : uiMessages.characterStoryFilters2('${match.group(1)}');
}
