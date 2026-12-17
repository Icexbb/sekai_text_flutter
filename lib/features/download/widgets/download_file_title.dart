import 'package:flutter/material.dart';

class DownloadFileTitle extends StatelessWidget {
  const DownloadFileTitle(this.name, {this.storyLabel = '', super.key});

  final String name;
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
    final scheme = Theme.of(context).colorScheme;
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
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: accent ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(legacy?[2] ?? name, maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 5),
        Row(
          children: [
            Flexible(
              flex: 4,
              child: tag(label.substring(0, first), accent: true),
            ),
            const SizedBox(width: 4),
            Flexible(flex: 5, child: tag(label.substring(first + 1, last))),
            const SizedBox(width: 4),
            Flexible(
              flex: 4,
              child: tag(label.substring(last + 1), accent: true),
            ),
          ],
        ),
      ],
    );
  }
}
