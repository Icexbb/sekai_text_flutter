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
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: DropdownButtonFormField<int>(
          key: ValueKey(('character', characterId)),
          initialValue: characterId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: '角色名'),
          items: [
            const DropdownMenuItem(value: 0, child: Text('全部角色')),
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
          decoration: const InputDecoration(labelText: '稀有度'),
          items: [
            const DropdownMenuItem(value: '', child: Text('全部稀有度')),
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

String cardRarityLabel(String value) {
  if (value == 'rarity_birthday') return '生日';
  final match = RegExp(r'^rarity_(\d+)$').firstMatch(value);
  return match == null ? value : '${match.group(1)} 星';
}
