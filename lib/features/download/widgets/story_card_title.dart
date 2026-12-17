import '../../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

import '../../../models.dart';

class StoryCardTitle extends StatelessWidget {
  const StoryCardTitle({
    required this.story,
    required this.chapterCount,
    required this.foreground,
    super.key,
  });

  final StoryCollection? story;
  final int chapterCount;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final story = this.story;
    final text = Theme.of(context).textTheme;
    final eventId = story?.eventId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          story?.displayTitle ?? UiText.catalogView16,
          locale: story == null ? null : const Locale('ja'),
          style: (eventId == null ? text.titleLarge : text.titleMedium)
              ?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                height: 1.22,
              ),
        ),
        if (story != null) ...[
          const SizedBox(height: 6),
          ActivityIdentifiers(
            story: story,
            chapterCount: chapterCount,
            foreground: foreground,
          ),
          if (story.category == StoryCategory.special) ...[
            const SizedBox(height: 8),
            Text(
              uiMessages.specialStoryPickerRow1(formatStoryTime(story.startAt)),
              style: text.bodySmall?.copyWith(color: foreground),
            ),
            const SizedBox(height: 2),
            Text(
              uiMessages.storyCardTitle1(formatStoryTime(story.endAt)),
              style: text.bodySmall?.copyWith(color: foreground),
            ),
          ],
        ],
      ],
    );
  }
}

String formatStoryTime(DateTime? value) {
  if (value == null) return UiText.storyCardTitle2;
  String two(int part) => part.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)} '
      '${two(value.hour)}:${two(value.minute)}';
}

class ActivityIdentifiers extends StatelessWidget {
  const ActivityIdentifiers({
    required this.story,
    required this.foreground,
    this.chapterCount,
    super.key,
  });

  final StoryCollection story;
  final int? chapterCount;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final caption =
        (Theme.of(context).textTheme.labelSmall ??
                const TextStyle(fontSize: 11))
            .copyWith(color: foreground.withValues(alpha: 0.82), height: 1.2);
    final number = story.eventNumber;
    final eventId = story.eventId;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (number != null)
          Semantics(
            label: uiMessages.storyCardTitle3('$number'),
            excludeSemantics: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: foreground.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text('#$number', style: caption, maxLines: 1),
              ),
            ),
          ),
        if (eventId != null)
          Text(
            uiMessages.storyCatalog5('$eventId'),
            style: caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        if (chapterCount case final count?)
          Text(uiMessages.storyCardTitle4('$count'), style: caption),
      ],
    );
  }
}
