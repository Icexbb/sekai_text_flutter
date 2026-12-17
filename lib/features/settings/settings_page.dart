import 'package:flutter/material.dart';

import '../../services.dart';
import 'widgets/data_source_setting.dart';
import 'widgets/media_cache_setting.dart';
import 'widgets/storage_root_setting.dart';

const _textScaleOptions = <double>[0.85, 1.0, 1.15, 1.3];

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.textScale,
    required this.onTextScaleChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final double textScale;
  final ValueChanged<double> onTextScaleChanged;

  Future<void> _clearCaches(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清理下载缓存？'),
        content: const Text('会删除已下载剧本和故事目录缓存，不会删除当前项目。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清理'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DownloadTaskService.cancelAllAndClear();
    await FileService.clearCaches();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('下载和目录缓存已清理')));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
    children: [
      Text('设置', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 18),
      Text('显示', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('界面主题'),
              subtitle: Text(_themeModeLabel(themeMode)),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<ThemeMode>(
                  value: themeMode,
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('跟随系统'),
                    ),
                    DropdownMenuItem(value: ThemeMode.light, child: Text('浅色')),
                    DropdownMenuItem(value: ThemeMode.dark, child: Text('深色')),
                  ],
                  onChanged: (mode) {
                    if (mode != null) onThemeModeChanged(mode);
                  },
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.format_size),
              title: const Text('文字大小'),
              subtitle: Text('${_textScaleLabel(textScale)} · 与系统字体大小叠加生效'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<double>(
                  value: _nearestTextScale(textScale),
                  items: [
                    for (final scale in _textScaleOptions)
                      DropdownMenuItem(
                        value: scale,
                        child: Text(_textScaleLabel(scale)),
                      ),
                  ],
                  onChanged: (scale) {
                    if (scale != null) onTextScaleChanged(scale);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Text('内容与存储', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            const DataSourceSettingCard(),
            const Divider(height: 1),
            const MediaCacheSetting(),
            if (StorageRoot.current case final storage?) ...[
              const Divider(height: 1),
              StorageRootSetting(storage: storage),
            ],
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.folder_delete_outlined),
              title: const Text('清理已下载剧本'),
              subtitle: const Text('同时清理故事目录和下载任务'),
              onTap: () => _clearCaches(context),
            ),
          ],
        ),
      ),
    ],
  );

  String _themeModeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => '当前跟随系统设置',
    ThemeMode.light => '当前使用浅色主题',
    ThemeMode.dark => '当前使用深色主题',
  };
}

double _nearestTextScale(double value) => _textScaleOptions.reduce(
  (a, b) => (a - value).abs() <= (b - value).abs() ? a : b,
);

String _textScaleLabel(double scale) => switch (scale) {
  0.85 => '较小',
  1.15 => '较大',
  1.3 => '特大',
  _ => '标准',
};
