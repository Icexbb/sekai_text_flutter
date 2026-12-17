import 'package:flutter/material.dart';

class DownloadFileTitle extends StatelessWidget {
  const DownloadFileTitle(
    this.name, {
    this.storyLabel = '',
    this.eventTitle,
    super.key,
  });

  final String? eventTitle;
  final String name;
  static final _eventFile = RegExp(r'^event_(\d+)_');
  final String storyLabel;
  static final _legacy = RegExp(
    r'^([^-]+-.+?-(?:(?:第\d+章)?第\d+话|对话\d+|语音\d+))-(.+\.json)$',
  );

  @override
  Widget build(BuildContext context) {
    final legacy = storyLabel.isEmpty ? _legacy.firstMatch(name) : null;
    final label = legacy?[1] ?? storyLabel;
    final first = label.indexOf('-');
    final last = label.lastIndexOf('-');
    if (first < 1 || last <= first) {
      return Text(name, maxLines: 2, overflow: TextOverflow.ellipsis);
    }
    final fileName = legacy?[2] ?? name;
    final type = label.substring(0, first);
    final collection = label.substring(first + 1, last);
    final number = type == '活动剧情'
        ? _eventFile.firstMatch(fileName)?.group(1)
        : null;
    final title =
        eventTitle ?? (number == null ? collection : '#$number $collection');
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget tag(String text, {bool accent = false}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: accent
            ? scheme.secondaryContainer
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: accent ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          fileName,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [tag(type), tag(label.substring(last + 1), accent: true)],
        ),
      ],
    );
  }
}
