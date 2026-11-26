import 'package:flutter/material.dart';

import '../../../models.dart';

class AreaDialogueFilters extends StatelessWidget {
  const AreaDialogueFilters({
    required this.characters,
    required this.places,
    required this.options,
    required this.character,
    required this.place,
    required this.mode,
    required this.option,
    required this.onCharacter,
    required this.onPlace,
    required this.onMode,
    required this.onOption,
    super.key,
  });

  final List<int> characters;
  final Map<int, String> places;
  final Map<String, String> options;
  final int character;
  final int place;
  final AreaDialogueFilter mode;
  final String option;
  final ValueChanged<int> onCharacter;
  final ValueChanged<int> onPlace;
  final ValueChanged<AreaDialogueFilter> onMode;
  final ValueChanged<String> onOption;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: _field('角色', character, {
              0: '全部角色',
              for (final id in characters) id: StoryCatalog.characterLabel(id),
            }, onCharacter),
          ),
          const SizedBox(width: 8),
          Expanded(child: _field('地点', place, {0: '全部地点', ...places}, onPlace)),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: _field('筛选方式', mode, {
              for (final mode in AreaDialogueFilter.values) mode: mode.label,
            }, onMode),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _field('筛选条件', option, {'': '全部', ...options}, onOption),
          ),
        ],
      ),
    ],
  );

  Widget _field<T>(
    String label,
    T value,
    Map<T, String> choices,
    ValueChanged<T> onChanged,
  ) => DropdownButtonFormField<T>(
    key: ValueKey((label, value, mode)),
    initialValue: choices.containsKey(value) ? value : choices.keys.first,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final item in choices.entries)
        DropdownMenuItem(
          value: item.key,
          child: Text(item.value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );
}
