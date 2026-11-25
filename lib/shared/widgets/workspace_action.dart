import 'package:flutter/material.dart';

class WorkspaceAction extends StatelessWidget {
  const WorkspaceAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: Tooltip(
          message: tooltip ?? label,
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 56),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              foregroundColor: selected ? scheme.primary : scheme.onSurface,
              shape: const RoundedRectangleBorder(),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    child: Icon(icon, size: 21),
                  ),
                ),
                const SizedBox(height: 2),
                Text(label, maxLines: 2, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
