import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';

class PickedTextFile {
  const PickedTextFile({required this.name, required this.content});

  final String name;
  final String content;
}

class DownloadedFile {
  const DownloadedFile({required this.name, required this.path});

  final String name;
  final String path;
}

class DownloadCancellationToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}

class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => '下载已取消';
}

class FileService {
  static Future<PickedTextFile?> pickTextFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'txt'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.single;
    final bytes =
        file.bytes ??
        (file.path == null ? null : await File(file.path!).readAsBytes());
    if (bytes == null) return null;
    return PickedTextFile(name: file.name, content: utf8.decode(bytes));
  }

  static Future<String?> saveTextFile({
    required String fileName,
    required String content,
    String dialogTitle = '导出翻译文件',
  }) async {
    return FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['txt'],
      bytes: Uint8List.fromList(utf8.encode(content)),
    );
  }

  static Future<void> shareTextFile({
    required String fileName,
    required String content,
  }) async {
    await Share.shareXFiles(
      [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(content)),
          name: fileName,
          mimeType: 'text/plain',
        ),
      ],
      subject: fileName,
      text: 'Sekai Text 翻译文件：$fileName',
    );
  }

  static Future<DownloadedFile> downloadText({
    required String url,
    String? fileName,
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final uri = Uri.parse(url.trim());
    final bytes = await _fetchBytes(
      url,
      cancellationToken: cancellationToken,
      onProgress: onProgress,
    );
    final directory = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    await downloadDirectory.create(recursive: true);
    final safeName = _safeFileName(
      fileName ??
          (uri.pathSegments.isEmpty ? 'script.json' : uri.pathSegments.last),
    );
    final path = '${downloadDirectory.path}/$safeName';
    await File(path).writeAsBytes(bytes, flush: true);
    return DownloadedFile(name: safeName, path: path);
  }

  static Future<String> fetchText(
    String url, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final bytes = await _fetchBytes(
      url,
      cancellationToken: cancellationToken,
      onProgress: onProgress,
    );
    return utf8.decode(bytes);
  }

  static Future<List<int>> _fetchBytes(
    String url, {
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final uri = Uri.parse(url.trim());
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw const FormatException('只支持 HTTP/HTTPS 下载地址');
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, 'SekaiTextFlutter/1.0');
      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('服务器返回 HTTP ${response.statusCode}');
      }
      final bytes = <int>[];
      final total = response.contentLength;
      onProgress?.call(total > 0 ? 0 : null);
      await for (final chunk in response) {
        if (cancellationToken?.isCancelled ?? false) {
          throw const DownloadCancelledException();
        }
        bytes.addAll(chunk);
        onProgress?.call(
          total > 0 ? (bytes.length / total).clamp(0, 1).toDouble() : null,
        );
      }
      if (cancellationToken?.isCancelled ?? false) {
        throw const DownloadCancelledException();
      }
      return bytes;
    } finally {
      client.close(force: true);
    }
  }

  static Future<List<DownloadedFile>> listDownloads() async {
    final directory = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    if (!await downloadDirectory.exists()) return const [];
    final files = <DownloadedFile>[];
    await for (final entity in downloadDirectory.list()) {
      if (entity is File) {
        files.add(
          DownloadedFile(name: entity.uri.pathSegments.last, path: entity.path),
        );
      }
    }
    files.sort((a, b) => a.name.compareTo(b.name));
    return files;
  }

  static Future<void> clearCaches() async {
    final directory = await getApplicationDocumentsDirectory();
    for (final name in ['downloads', 'catalog']) {
      final cache = Directory('${directory.path}/$name');
      if (await cache.exists()) await cache.delete(recursive: true);
    }
  }

  static String _safeFileName(String value) {
    final name = value.trim().isEmpty ? 'script.json' : value.trim();
    return name.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
  }
}

class CatalogService {
  static const _sources = <String, String>{
    'events.json':
        'https://sekai-world.github.io/sekai-master-db-diff/events.json',
    'eventStories.json':
        'https://sekai-world.github.io/sekai-master-db-diff/eventStories.json',
    'unitStories.json':
        'https://sekai-world.github.io/sekai-master-db-diff/unitStories.json',
    'specialStories.json': 'https://sekai-world.github.io/sekai-master-db-diff/specialStories.json',
    'cards.json':
        'https://sekai-world.github.io/sekai-master-db-diff/cards.json',
    'eventCards.json':
        'https://sekai-world.github.io/sekai-master-db-diff/eventCards.json',
    'actionSets.json':
        'https://sekai-world.github.io/sekai-master-db-diff/actionSets.json',
  };

  static Future<StoryCatalog> load({bool refresh = false}) async {
    final values = <String, List<dynamic>>{};
    for (final entry in _sources.entries) {
      final text = await _loadSource(
        name: entry.key,
        url: entry.value,
        refresh: refresh,
      );
      final decoded = jsonDecode(text);
      if (decoded is! List) {
        throw FormatException('${entry.key} 不是 JSON 数组');
      }
      values[entry.key] = decoded;
    }

    return StoryCatalog.fromJson(
      events: values['events.json'] ?? const [],
      eventStories: values['eventStories.json'] ?? const [],
      unitStories: values['unitStories.json'] ?? const [],
      specialStories: values['specialStories.json'] ?? const [],
      cards: values['cards.json'] ?? const [],
      eventCards: values['eventCards.json'] ?? const [],
      actionSets: values['actionSets.json'] ?? const [],
    );
  }

  static Future<String> _loadSource({
    required String name,
    required String url,
    required bool refresh,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final cacheDirectory = Directory('${directory.path}/catalog');
    await cacheDirectory.create(recursive: true);
    final file = File('${cacheDirectory.path}/$name');

    if (!refresh && await file.exists()) {
      return file.readAsString();
    }

    try {
      final content = await FileService.fetchText(url);
      await file.writeAsString(content, flush: true);
      return content;
    } catch (error) {
      if (await file.exists()) {
        return file.readAsString();
      }
      throw Exception('无法加载 $name：$error');
    }
  }
}

class ProjectService {
  static Future<List<ProjectSnapshot>> listProjects() async {
    final directory = await _directory();
    if (!await directory.exists()) return const [];
    final projects = <ProjectSnapshot>[];
    await for (final entity in directory.list()) {
      if (entity is! File || !entity.path.endsWith('.sekai-project.json')) {
        continue;
      }
      try {
        final decoded = jsonDecode(await entity.readAsString());
        if (decoded is Map) {
          projects.add(
            ProjectSnapshot.fromJson(Map<String, dynamic>.from(decoded)),
          );
        }
      } catch (_) {
        // A damaged project should not prevent other projects from opening.
      }
    }
    projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return projects;
  }

  static Future<void> save(ProjectSnapshot project) async {
    final directory = await _directory();
    await directory.create(recursive: true);
    final file = File('${directory.path}/${project.id}.sekai-project.json');
    await file.writeAsString(jsonEncode(project.toJson()), flush: true);
  }

  static Future<void> delete(ProjectSnapshot project) async {
    final directory = await _directory();
    final file = File('${directory.path}/${project.id}.sekai-project.json');
    if (await file.exists()) await file.delete();
  }

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    return Directory('${root.path}/projects');
  }
}
