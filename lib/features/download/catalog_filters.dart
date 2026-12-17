part of 'download_page.dart';

extension _CatalogFilters on _DownloadPageState {
  Widget _buildCatalogFilters(BuildContext context) {
    final characterIds = _catalogCharacterIds;
    final eventTypes = _catalogEventTypes;
    final rarities = _catalogRarities;
    if (_category == StoryCategory.area) {
      return AreaDialogueFilters(
        characters: characterIds,
        places: _catalogAreas,
        options: _catalogActionFilters,
        character: _catalogCharacterFilter,
        place: _catalogAreaFilter,
        mode: _catalogActionMode,
        option: _catalogActionFilter,
        range: _areaRange,
        onRange: (range) => _update(() {
          _areaRange = range;
          _resetCatalogSelection();
        }),
        onCharacter: (value) => _setCatalogFilters(character: value),
        onPlace: (value) => _setCatalogFilters(area: value),
        onMode: (mode) =>
            _setCatalogFilters(actionMode: mode, actionFilter: ''),
        onOption: (value) => _setCatalogFilters(actionFilter: value),
      );
    }
    final hasFilters =
        characterIds.isNotEmpty || eventTypes.isNotEmpty || rarities.isNotEmpty;
    final characterPage = _category == StoryCategory.character;
    if (!hasFilters && !characterPage) return const SizedBox.shrink();

    final characterValue = characterIds.contains(_catalogCharacterFilter)
        ? _catalogCharacterFilter
        : 0;
    final eventTypeValue = eventTypes.contains(_catalogEventTypeFilter)
        ? _catalogEventTypeFilter
        : '';
    final rarityValue = rarities.contains(_catalogRarityFilter)
        ? _catalogRarityFilter
        : '';
    final roleFilter = DropdownButtonFormField<int>(
      key: ValueKey(('character', characterValue)),
      initialValue: characterValue,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: characterPage
            ? UiText.catalogFilters1
            : UiText.catalogFilters2,
      ),
      items: [
        const DropdownMenuItem(value: 0, child: Text(UiText.catalogFilters3)),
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
      onChanged: (value) => _setCatalogFilters(character: value ?? 0),
    );
    final rarityFilter = DropdownButtonFormField<String>(
      key: ValueKey(('rarity', rarityValue)),
      initialValue: rarityValue,
      isExpanded: true,
      decoration: const InputDecoration(labelText: UiText.catalogFilters4),
      items: [
        const DropdownMenuItem(value: '', child: Text(UiText.catalogFilters5)),
        for (final rarity in rarities)
          DropdownMenuItem(value: rarity, child: Text(cardRarityLabel(rarity))),
      ],
      onChanged: (value) => _setCatalogFilters(rarity: value ?? ''),
    );
    if (characterPage) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CharacterStoryFilters(
              characterIds: characterIds,
              rarities: rarities,
              characterId: characterValue,
              rarity: rarityValue,
              onCharacterChanged: (value) =>
                  _setCatalogFilters(character: value),
              onRarityChanged: (value) => _setCatalogFilters(rarity: value),
            ),
            if (characterValue > 0 || rarityValue.isNotEmpty)
              TextButton(
                onPressed: () => _setCatalogFilters(character: 0, rarity: ''),
                child: const Text(UiText.catalogFilters6),
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            UiText.catalogFilters7,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (characterIds.isNotEmpty)
                SizedBox(width: 210, child: roleFilter),
              if (eventTypes.isNotEmpty)
                SizedBox(
                  width: 210,
                  child: DropdownButtonFormField<String>(
                    initialValue: eventTypeValue,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: UiText.catalogFilters8,
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text(UiText.catalogFilters9),
                      ),
                      ...eventTypes.map(
                        (type) => DropdownMenuItem<String>(
                          value: type,
                          child: Text(_eventTypeLabel(type)),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        _setCatalogFilters(eventType: value ?? ''),
                  ),
                ),
              if (rarities.isNotEmpty)
                SizedBox(width: 180, child: rarityFilter),
              if (_catalogCharacterFilter > 0 ||
                  _catalogEventTypeFilter.isNotEmpty ||
                  _catalogAreaFilter > 0 ||
                  _catalogRarityFilter.isNotEmpty ||
                  _catalogActionFilter.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _setCatalogFilters(
                    character: 0,
                    eventType: '',
                    area: 0,
                    rarity: '',
                    actionFilter: '',
                  ),
                  icon: const Icon(Icons.clear),
                  label: const Text(UiText.catalogFilters6),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
