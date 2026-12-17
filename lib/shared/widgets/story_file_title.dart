import '../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

import '../../models.dart';

class StoryFileTitle extends StatelessWidget {
  const StoryFileTitle(this.origin, {super.key});

  final StoryOrigin origin;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final title = origin.headline;
    if (title.isEmpty) return Text(origin.fileName);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                origin.displayCategory,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                origin.fileName,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
