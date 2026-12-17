import '../../../l10n/ui_text.dart';

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../services.dart';
import '../../../shared/widgets/workspace_sheet.dart';

class StorageRootSetting extends StatefulWidget {
  const StorageRootSetting({required this.storage, super.key});
  final StorageRoot storage;

  @override
  State<StorageRootSetting> createState() => _StorageRootSettingState();
}

enum _Choice { pick, internal, reset }

class _StorageRootSettingState extends State<StorageRootSetting> {
  bool busy = false;

  Future<void> _manage() async {
    final storage = widget.storage;
    final choice = await showWorkspaceSheet<_Choice>(
      context,
      title: SourceText.storageRootSetting1,
      children: [
        const SizedBox(height: 8),
        const Text(SourceText.storageRootSetting2),
        SelectableText(storage.active.path),
        if (storage.next case final next?) ...[
          const SizedBox(height: 8),
          const Text(SourceText.storageRootSetting3),
          SelectableText(next.path),
        ],
        const SizedBox(height: 12),
        const Text(SourceText.storageRootSetting4),
        const SizedBox(height: 8),
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.folder_open),
            title: const Text(SourceText.storageRootSetting5),
            subtitle: const Text(SourceText.storageRootSetting6),
            onTap: () => Navigator.pop(context, _Choice.pick),
          ),
        ),
        if (StorageRoot.mobile)
          Builder(
            builder: (context) => ListTile(
              leading: const Icon(Icons.create_new_folder_outlined),
              title: const Text(SourceText.storageRootSetting7),
              onTap: () => Navigator.pop(context, _Choice.internal),
            ),
          ),
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.restore),
            title: const Text(SourceText.storageRootSetting8),
            subtitle: Text(storage.defaultDirectory.path),
            onTap: () => Navigator.pop(context, _Choice.reset),
          ),
        ),
      ],
    );
    if (!mounted || choice == null) return;
    setState(() => busy = true);
    try {
      switch (choice) {
        case _Choice.pick:
          final path = await FilePicker.platform.getDirectoryPath(
            dialogTitle: SourceText.storageRootSetting9,
          );
          if (path == null) return;
          await storage.select(Directory(path));
        case _Choice.internal:
          var name = '';
          final folder = await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
              scrollable: true,
              title: const Text(SourceText.storageRootSetting10),
              content: TextField(
                autofocus: true,
                maxLength: 48,
                decoration: const InputDecoration(
                  labelText: SourceText.storageRootSetting11,
                  prefixText: 'SekaiText-',
                ),
                onChanged: (value) => name = value.trim(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(SourceText.appShell14),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, name),
                  child: const Text(SourceText.storageRootSetting12),
                ),
              ],
            ),
          );
          if (folder == null) return;
          await storage.selectSubfolder(folder);
        case _Choice.reset:
          await storage.select(null);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(SourceText.storageRootSetting13)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.storageRootSetting14('$error'))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = widget.storage;
    return ListTile(
      leading: const Icon(Icons.folder_outlined),
      title: const Text(SourceText.storageRootSetting1),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            storage.active.path,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (storage.next case final next?)
            Text(uiMessages.storageRootSetting15(next.path))
          else if (storage.warning case final warning?)
            Text(
              warning,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: busy ? null : _manage,
    );
  }
}
