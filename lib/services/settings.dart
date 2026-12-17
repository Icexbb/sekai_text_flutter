part of '../services.dart';

class SettingsService {
  static Future<String?> loadLanguage() async {
    final value = (await _read())['language'];
    return value is String ? value : null;
  }

  static Future<void> saveLanguage(String language) =>
      _update('language', language);

  static Future<void> _settingsQueue = Future.value();

  static Future<void> _update(String key, Object value) {
    final result = _settingsQueue.then((_) async {
      final settings = await _read();
      settings[key] = value;
      try {
        await _write(settings);
      } catch (error, stackTrace) {
        unawaited(
          ErrorLogService.record(
            error,
            stackTrace,
            operation: 'settings.write',
          ),
        );
        rethrow;
      }
    });
    _settingsQueue = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  static Future<int> loadMediaLimitMiB() async {
    final settings = await _read();
    final value = settings['mediaLimitMiB'];
    return value is int && MediaStore.limitsMiB.contains(value)
        ? value
        : MediaStore.defaultLimitMiB;
  }

  static Future<void> saveMediaLimitMiB(int value) async {
    if (!MediaStore.limitsMiB.contains(value)) throw ArgumentError.value(value);
    await _update('mediaLimitMiB', value);
    await MediaStore.cache.trim();
  }

  static Future<bool> loadVoiceWifiOnly() async =>
      (await _read())['voiceWifiOnly'] == true;

  static Future<void> saveVoiceWifiOnly(bool value) =>
      _update('voiceWifiOnly', value);

  static Future<String?> loadDataSourceName() async {
    final settings = await _read();
    return settings['dataSource'] is String
        ? settings['dataSource'] as String
        : null;
  }

  static Future<void> saveDataSourceName(String name) async {
    await _update('dataSource', name);
    DownloadSourceService.setting.value = name;
  }

  static Future<DownloadConflictPolicy> loadDownloadConflictPolicy() async {
    final settings = await _read();
    return settings['downloadConflictPolicy'] == 'replace'
        ? DownloadConflictPolicy.replace
        : DownloadConflictPolicy.skip;
  }

  static Future<void> saveDownloadConflictPolicy(
    DownloadConflictPolicy policy,
  ) => _update('downloadConflictPolicy', policy.name);

  static Future<String?> loadThemeMode() async {
    final settings = await _read();
    return settings['themeMode'] is String
        ? settings['themeMode'] as String
        : null;
  }

  static Future<void> saveThemeMode(String mode) async {
    await _update('themeMode', mode);
  }

  static Future<double?> loadTextScale() async {
    final settings = await _read();
    final value = settings['textScale'];
    if (value is! num) return null;
    final scale = value.toDouble();
    return scale >= 0.8 && scale <= 1.5 ? scale : null;
  }

  static Future<void> saveTextScale(double scale) async {
    await _update('textScale', scale.clamp(0.8, 1.5).toDouble());
  }

  static Future<Map<String, dynamic>> _read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return {};
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      // Invalid settings should fall back to defaults.
    }
    return {};
  }

  static Future<void> _write(Map<String, dynamic> settings) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(settings), flush: true);
  }

  static Future<File> _file() async {
    final directory = await StorageRoot.directory();
    return File('${directory.path}/settings.json');
  }
}
