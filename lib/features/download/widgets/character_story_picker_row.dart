import '../../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

import '../../../models.dart';
import 'character_story_filters.dart';

class CharacterStoryPickerRow extends StatelessWidget {
  const CharacterStoryPickerRow({
    required this.story,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final StoryCollection story;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.surfaceContainer : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.cardTitle.isEmpty
                                ? UiText.characterStoryPickerRow1
                                : story.cardTitle,
                            locale: story.cardTitle.isEmpty
                                ? null
                                : const Locale('ja'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? colors.primary
                                  : colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (story.characterIds.firstOrNull case final id?)
                                Text(
                                  StoryCatalog.characterLabel(id),
                                  style: caption,
                                ),
                              if (story.cardRarity.isNotEmpty)
                                Text(
                                  cardRarityLabel(story.cardRarity),
                                  style: caption,
                                ),
                              if (story.cardNumber case final number?
                                  when number.isNotEmpty)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    child: Text('#$number', style: caption),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 12),
                      Icon(Icons.check, color: colors.primary),
                    ],
                  ],
                ),
              ),
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colors.outlineVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
