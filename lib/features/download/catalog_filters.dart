part of 'download_page.dart';

extension _CatalogFilters on _DownloadPageState {
  Widget _buildCatalogFilters(BuildContext context) {
    final characterIds = _catalogCharacterIds;
    final eventTypes = _catalogEventTypes;
    final areas = _catalogAreas.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final rarities = _catalogRarities;
    final actionFilters = _catalogActionFilters;
    final hasFilters =
        characterIds.isNotEmpty ||
        eventTypes.isNotEmpty ||
        areas.isNotEmpty ||
        rarities.isNotEmpty ||
        actionFilters.isNotEmpty;
    final characterPage = _category == StoryCategory.character;
    if (!hasFilters && !characterPage) return const SizedBox.shrink();

    final characterValue = characterIds.contains(_catalogCharacterFilter)
        ? _catalogCharacterFilter
        : 0;
    final areaValue = areas.any((entry) => entry.key == _catalogAreaFilter)
        ? _catalogAreaFilter
        : 0;
    final eventTypeValue = eventTypes.contains(_catalogEventTypeFilter)
        ? _catalogEventTypeFilter
        : '';
    final rarityValue = rarities.contains(_catalogRarityFilter)
        ? _catalogRarityFilter
        : '';
    final actionFilterValue = actionFilters.contains(_catalogActionFilter)
        ? _catalogActionFilter
        : '';
    final roleFilter = DropdownButtonFormField<int>(
      key: ValueKey(('character', characterValue)),
      initialValue: characterValue,
      isExpanded: true,
      decoration: InputDecoration(labelText: characterPage ? '角色名' : '角色'),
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
      onChanged: (value) => _setCatalogFilters(character: value ?? 0),
    );
    final rarityFilter = DropdownButtonFormField<String>(
      key: ValueKey(('rarity', rarityValue)),
      initialValue: rarityValue,
      isExpanded: true,
      decoration: const InputDecoration(labelText: '稀有度'),
      items: [
        const DropdownMenuItem(value: '', child: Text('全部稀有度')),
        for (final rarity in rarities)
          DropdownMenuItem(value: rarity, child: Text(_rarityLabel(rarity))),
      ],
      onChanged: (value) => _setCatalogFilters(rarity: value ?? ''),
    );
    if (characterPage) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Expanded(child: roleFilter),
                const SizedBox(width: 8),
                Expanded(child: rarityFilter),
              ],
            ),
            if (characterValue > 0 || rarityValue.isNotEmpty)
              TextButton(
                onPressed: () => _setCatalogFilters(character: 0, rarity: ''),
                child: const Text('清除筛选'),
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
          Text('目录筛选', style: Theme.of(context).textTheme.titleSmall),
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
                    decoration: const InputDecoration(labelText: '活动类型'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('全部活动类型'),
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
              if (areas.isNotEmpty)
                SizedBox(
                  width: 230,
                  child: DropdownButtonFormField<int>(
                    initialValue: areaValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '地点'),
                    items: [
                      const DropdownMenuItem<int>(
                        value: 0,
                        child: Text('全部地点'),
                      ),
                      ...areas.map(
                        (entry) => DropdownMenuItem<int>(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      ),
                    ],
                    onChanged: (value) => _setCatalogFilters(area: value ?? 0),
                  ),
                ),
              if (actionFilters.isNotEmpty)
                SizedBox(
                  width: 230,
                  child: DropdownButtonFormField<String>(
                    initialValue: actionFilterValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '地图类型'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('全部地图对话'),
                      ),
                      ...actionFilters.map(
                        (filter) => DropdownMenuItem<String>(
                          value: filter,
                          child: Text(_actionFilterLabel(filter)),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        _setCatalogFilters(actionFilter: value ?? ''),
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
                  label: const Text('清除筛选'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _rarityLabel(String value) {
    if (value == 'rarity_birthday') return '生日';
    final match = RegExp(r'rarity_(\d+)').firstMatch(value);
    return match == null ? value : '${match.group(1)} 星';
  }

  String _actionFilterLabel(String value) => switch (value) {
    'initial' => '初始地图对话',
    'upgrade' => '后续年级地图对话',
    'additional' => '追加地图对话',
    _ => value,
  };
}
