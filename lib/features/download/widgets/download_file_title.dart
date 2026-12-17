import 'package:flutter/material.dart';

class DownloadFileTitle extends StatelessWidget {
  const DownloadFileTitle(this.name, {super.key});

  final String name;
  static final _episode = RegExp(
    r'^(.+?)-((?:第\d+章)?第\d+话|对话\d+|语音\d+)-(.+\.json)$',
  );

  @override
  Widget build(BuildContext context) {
    final match = _episode.firstMatch(name);
    if (match == null) {
      return Text(name, maxLines: 2, overflow: TextOverflow.ellipsis);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(match[1]!, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(
          '${match[2]}-${match[3]}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
