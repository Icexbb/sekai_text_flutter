import '../../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

import '../../../models.dart';
import 'story_card_title.dart';

class SpecialStoryPickerRow extends StatelessWidget {
  const SpecialStoryPickerRow({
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.displayTitle,
                            locale: const Locale('ja'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? colors.primary
                                  : colors.onSurface,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            uiMessages.specialStoryPickerRow1(
                              formatStoryTime(story.startAt),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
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
