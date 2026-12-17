import '../../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

class DownloadHeaderTitle extends StatelessWidget {
  const DownloadHeaderTitle({
    super.key,
    required this.source,
    required this.titleColor,
    required this.sourceColor,
  });

  final String? source;
  final Color titleColor;
  final Color sourceColor;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Text(
            UiText.downloadsTab,
            style: text.headlineSmall?.copyWith(color: titleColor),
          ),
          if (source case final name?) ...[
            const SizedBox(width: 12),
            Flexible(
              child: Tooltip(
                message: name,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: sourceColor),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
