import '../../../l10n/ui_text.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../models.dart';
import '../../../services.dart';
import '../../../shared/widgets/workspace_sheet.dart';

class DataSourceSettingCard extends StatefulWidget {
  const DataSourceSettingCard({super.key});

  @override
  State<DataSourceSettingCard> createState() => _DataSourceSettingCardState();
}

class _DataSourceSettingCardState extends State<DataSourceSettingCard> {
  String _name = StoryDataSource.automatic;

  @override
  void initState() {
    super.initState();
    _loadSource();
  }

  Future<void> _loadSource() async {
    final name = await SettingsService.loadDataSourceName();
    if (mounted) setState(() => _name = name ?? StoryDataSource.automatic);
  }

  Future<void> _chooseSource() async {
    final selected = await showWorkspaceSheet<String>(
      context,
      title: UiText.dataSourceSetting1,
      children: [
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.speed_outlined),
            selected: _name == StoryDataSource.automatic,
            title: Text(UiText.storySource5),
            subtitle: Text(UiText.dataSourceSetting2),
            onTap: () => Navigator.pop(context, StoryDataSource.automatic),
          ),
        ),
        FutureBuilder<List<StoryDataSource>>(
          future: DownloadSourceService.available(),
          builder: (context, snapshot) => Column(
            children: [
              if (snapshot.connectionState != ConnectionState.done)
                const LinearProgressIndicator(),
              for (final source in snapshot.data ?? StoryDataSource.presets)
                ListTile(
                  leading: const Icon(Icons.dns_outlined),
                  selected: source.name == _name,
                  title: Text(source.name),
                  onTap: () => Navigator.pop(context, source.name),
                ),
            ],
          ),
        ),
      ],
    );
    if (selected == null || selected == _name) return;
    await SettingsService.saveDataSourceName(selected);
    if (mounted) setState(() => _name = selected);
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return ListTile(
      leading: const Icon(Icons.cloud_outlined),
      title: Text(UiText.dataSourceSetting1),
      subtitle: Text(
        _name == StoryDataSource.automatic ? UiText.storySource5 : _name,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: _chooseSource,
    );
  }
}
