import '../../l10n/ui_text.dart';

import 'package:flutter/material.dart';

import '../../services.dart';
import 'widgets/data_source_setting.dart';
import 'widgets/media_cache_setting.dart';
import 'widgets/storage_root_setting.dart';

const _textScaleOptions = <double>[0.85, 1.0, 1.15, 1.3];
const _displaySelectorWidth = 112.0;
const _displayMenuWidth = 180.0;

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.textScale,
    required this.onTextScaleChanged,
    this.locale = const Locale('zh'),
    this.onLanguageChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final double textScale;
  final ValueChanged<double> onTextScaleChanged;
  final Locale locale;
  final ValueChanged<Locale>? onLanguageChanged;

  Future<void> _clearCaches(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(UiText.settingsPage1),
        content: Text(UiText.settingsPage2),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(UiText.settingsPage3),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DownloadTaskService.cancelAllAndClear();
    await FileService.clearCaches();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(UiText.settingsPage4)));
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        Text(
          UiText.settingsTab,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),
        Text(
          UiText.settingsPage5,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              if (onLanguageChanged != null) ...[
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(UiText.languageSetting),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<Locale>(
                      value: locale,
                      items: const [
                        DropdownMenuItem(
                          value: Locale('zh'),
                          child: Text('简体中文'),
                        ),
                        DropdownMenuItem(
                          value: Locale.fromSubtags(
                            languageCode: 'zh',
                            scriptCode: 'Hant',
                          ),
                          child: Text('繁體中文'),
                        ),
                        DropdownMenuItem(
                          value: Locale('en'),
                          child: Text('English'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) onLanguageChanged!(value);
                      },
                    ),
                  ),
                ),
                const Divider(height: 1),
              ],
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: Text(UiText.settingsPage6),
                subtitle: Text(_themeModeLabel(themeMode)),
                trailing: SizedBox(
                  width: _displaySelectorWidth,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<ThemeMode>(
                      isExpanded: true,
                      menuWidth: _displayMenuWidth,
                      value: themeMode,
                      items: [
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text(
                            UiText.settingsPage7,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text(UiText.settingsPage8),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text(UiText.settingsPage9),
                        ),
                      ],
                      onChanged: (mode) {
                        if (mode != null) onThemeModeChanged(mode);
                      },
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.format_size),
                title: Text(UiText.settingsPage10),
                subtitle: Text(
                  uiMessages.settingsPage11(_textScaleLabel(textScale)),
                ),
                trailing: SizedBox(
                  width: _displaySelectorWidth,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<double>(
                      isExpanded: true,
                      menuWidth: _displayMenuWidth,
                      value: _nearestTextScale(textScale),
                      items: [
                        for (final scale in _textScaleOptions)
                          DropdownMenuItem(
                            value: scale,
                            child: Text(
                              _textScaleLabel(scale),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (scale) {
                        if (scale != null) onTextScaleChanged(scale);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          UiText.settingsPage12,
          style: Theme.of(context).textTheme.titleMedium,
        ),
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
                title: Text(UiText.settingsPage13),
                subtitle: Text(UiText.settingsPage14),
                onTap: () => _clearCaches(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _themeModeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => UiText.settingsPage15,
    ThemeMode.light => UiText.settingsPage16,
    ThemeMode.dark => UiText.settingsPage17,
  };
}

double _nearestTextScale(double value) => _textScaleOptions.reduce(
  (a, b) => (a - value).abs() <= (b - value).abs() ? a : b,
);

String _textScaleLabel(double scale) => switch (scale) {
  0.85 => UiText.settingsPage18,
  1.15 => UiText.settingsPage19,
  1.3 => UiText.settingsPage20,
  _ => UiText.settingsPage21,
};
