import 'dart:math' as math;

import 'package:flutter/material.dart';

class ActivityPickerRow extends StatelessWidget {
  const ActivityPickerRow({
    required this.label,
    required this.banner,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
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
    final textHeight = MediaQuery.textScalerOf(context)
        .scale(style.fontSize ?? 16);
    final height = math.max(64.0, (textHeight * 2.7 + 16).ceilToDouble());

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
                    child: Tooltip(
                      message: label,
                      excludeFromSemantics: true,
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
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
