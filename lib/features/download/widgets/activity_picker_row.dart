import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models.dart';
import 'story_card_title.dart';

class ActivityPickerRow extends StatelessWidget {
  const ActivityPickerRow({
    required this.story,
    required this.banner,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final StoryCollection story;
  final Widget? banner;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = (theme.textTheme.bodyLarge ?? const TextStyle(fontSize: 16))
        .copyWith(
          height: 1.35,
          color: selected ? colors.primary : colors.onSurface,
        );
    final media = MediaQuery.of(context);
    final textHeight = media.textScaler.scale(style.fontSize ?? 16);
    final captionHeight = media.textScaler.scale(
      theme.textTheme.labelSmall?.fontSize ?? 11,
    );
    final metadataRows = captionHeight > 14 || media.size.width < 320 ? 2 : 1;
    final height = math.max(
      64.0,
      (textHeight * 2.7 + metadataRows * (captionHeight * 1.2 + 8) + 20)
          .ceilToDouble(),
    );

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.surfaceContainer : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (banner != null) ...[banner!, const SizedBox(width: 12)],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Tooltip(
                          message: story.displayTitle,
                          excludeFromSemantics: true,
                          child: Text(
                            story.displayTitle,
                            locale: const Locale('ja'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: style.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ActivityIdentifiers(
                          story: story,
                          foreground: style.color ?? colors.onSurface,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 24,
                    child: selected
                        ? Icon(Icons.check, color: colors.primary)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
