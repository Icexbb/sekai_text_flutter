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
      title: '文件根目录',
      children: [
        const SizedBox(height: 8),
        const Text('当前目录'),
        SelectableText(storage.active.path),
        if (storage.next case final next?) ...[
          const SizedBox(height: 8),
          const Text('下次启动使用'),
          SelectableText(next.path),
        ],
        const SizedBox(height: 12),
        const Text('重启后切换。每个目录独立保存项目、下载、缓存、设置和日志。原文件不会移动，切回原目录可继续使用。请先完成后台下载。'),
        const SizedBox(height: 8),
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.folder_open),
            title: const Text('选择文件夹'),
            subtitle: const Text('选择可写的空文件夹或已使用的根目录'),
            onTap: () => Navigator.pop(context, _Choice.pick),
          ),
        ),
        if (StorageRoot.mobile)
          Builder(
            builder: (context) => ListTile(
              leading: const Icon(Icons.create_new_folder_outlined),
              title: const Text('使用应用内子目录'),
              onTap: () => Navigator.pop(context, _Choice.internal),
            ),
          ),
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('恢复默认目录'),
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
            dialogTitle: '选择文件根目录',
          );
          if (path == null) return;
          await storage.select(Directory(path));
        case _Choice.internal:
          var name = '';
          final folder = await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
              scrollable: true,
              title: const Text('应用内子目录'),
              content: TextField(
                autofocus: true,
                maxLength: 48,
                decoration: const InputDecoration(
                  labelText: '文件夹名称',
                  prefixText: 'SekaiText-',
                ),
                onChanged: (value) => name = value.trim(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, name),
                  child: const Text('使用'),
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
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('目录设置已保存，重启应用后生效')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('无法更改目录：$error')));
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
      title: const Text('文件根目录'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            storage.active.path,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (storage.next case final next?)
            Text('重启后使用 ${next.path}')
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
