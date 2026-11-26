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
    final story = this.story;
    final text = Theme.of(context).textTheme;
    final number = story?.eventNumber;
    final eventId = story?.eventId;
    final caption = text.labelSmall?.copyWith(
      color: foreground.withValues(alpha: 0.82),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          story?.displayTitle ?? '选择故事',
          style: (eventId == null ? text.titleLarge : text.titleMedium)
              ?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                height: 1.22,
              ),
        ),
        if (story != null) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (number != null)
                Semantics(
                  label: '活动序号 $number',
                  excludeSemantics: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: foreground.withValues(alpha: 0.09),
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
                ),
              if (eventId != null) Text('活动 ID $eventId', style: caption),
              Text('$chapterCount 个章节', style: caption),
            ],
          ),
        ],
      ],
    );
  }
}
