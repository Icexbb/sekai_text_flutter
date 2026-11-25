import 'package:flutter/material.dart';

Future<T?> showWorkspaceSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    top: false,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  ),
);

Future<void> showWorkspaceActions(
  BuildContext context, {
  required String title,
  required List<(IconData, String, VoidCallback)> actions,
}) async {
  final action = await showWorkspaceSheet<VoidCallback>(
    context,
    title: title,
    children: [
      for (final (icon, label, run) in actions)
        Builder(
          builder: (context) => ListTile(
            leading: Icon(icon),
            title: Text(label),
            onTap: () => Navigator.pop(context, run),
          ),
        ),
    ],
  );
  if (context.mounted) action?.call();
}
