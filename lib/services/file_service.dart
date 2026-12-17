part of '../services.dart';

class DownloadedFile {
  const DownloadedFile({
    required this.name,
    required this.path,
    this.storyLabel = '',
  });
  final String storyLabel;
  String get displayName => FileService.downloadLabel(name, storyLabel);

  final String name;
  final String path;
}

class DownloadCancellationToken {
  bool _cancelled = false;
  final _cancellationListeners = <VoidCallback>{};

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final listener in _cancellationListeners.toList()) {
      listener();
    }
    _cancellationListeners.clear();
  }

  void throwIfCancelled() {
    if (_cancelled) throw const DownloadCancelledException();
  }
}

class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => UiText.fileService1;
}

class FileService {
  static String sanitizeFileName(String value) => _safeFileName(value);

  static Uri validateUrl(String value) {
    final uri = Uri.parse(value.trim());
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw const FormatException(UiText.fileService2);
    }
    if (Platform.isIOS && uri.scheme != 'https') {
      throw const FormatException(UiText.fileService3);
    }
    return uri;
  }

  static Future<PickedTextFile?> pickTextFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'asset', 'txt'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.single;
    final bytes =
        file.bytes ??
        (file.path == null ? null : await File(file.path!).readAsBytes());
    if (bytes == null) return null;
    return _decodePickedFile(file.name, bytes);
  }

  static Future<PickedTextFile?> readTextFilePath(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    final segments = path.split(RegExp(r'[\\/]'));
    final name = segments.lastWhere(
      (segment) => segment.trim().isNotEmpty,
      orElse: () => 'incoming.txt',
    );
    try {
      return _decodePickedFile(name, bytes);
    } on FormatException {
      return null;
    }
  }

  static PickedTextFile _decodePickedFile(String name, List<int> bytes) {
    return PickedTextFile(
      name: name,
      content: utf8.decode(bytes).replaceFirst('\uFEFF', ''),
    );
  }

  static Future<File> artworkFile(String bundle, bool trained) async {
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(bundle)) {
      throw const FormatException(UiText.fileService4);
    }
    final root = await StorageRoot.directory();
    return File(
      '${root.path}/artwork/$bundle/${StoryDataSource.cardImageName(trained)}',
    );
  }

  static Future<String?> exportArtwork(
    Uint8List bytes,
    String bundle,
    bool trained,
    bool save,
    Rect? shareOrigin,
  ) async {
    final file = await artworkFile(bundle, trained);
    final mime = switch (bytes.first) {
      0x89 => 'image/png',
      0xff => 'image/jpeg',
      0x52 => 'image/webp',
      _ => throw const FormatException(UiText.fileService5),
    };
    final name = StoryDataSource.cardImageName(trained);
    File? saved;
    if (save) {
      await file.parent.create(recursive: true);
      final part = File(
        '${file.path}.${DateTime.now().microsecondsSinceEpoch}.part',
      );
      try {
        await part.writeAsBytes(bytes, flush: true);
        saved = await part.rename(file.path);
      } finally {
        if (await part.exists()) await part.delete();
      }
    } else if (await file.exists()) {
      saved = file;
    }
    if (shareOrigin != null) {
      try {
        await Share.shareXFiles(
          [
            saved == null
                ? XFile.fromData(bytes, mimeType: mime, name: name)
                : XFile(saved.path, mimeType: mime),
          ],
          fileNameOverrides: [name],
          sharePositionOrigin: shareOrigin,
        );
      } catch (error) {
        if (saved == null) rethrow;
        return uiMessages.fileService6('$error');
      }
    }
    return saved == null ? null : uiMessages.fileService7(bundle, name);
  }

  static Future<String?> saveTextFile({
    required String fileName,
    required String content,
    String dialogTitle = UiText.fileService8,
  }) => _saveDocument(fileName, content, dialogTitle, 'txt');

  static Future<String?> saveJsonFile({
    required String fileName,
    required String content,
    String dialogTitle = UiText.fileService9,
  }) => _saveDocument(fileName, content, dialogTitle, 'json');

  static Future<String?> _saveDocument(
    String fileName,
    String content,
    String dialogTitle,
    String extension,
  ) async {
    final mobile = Platform.isAndroid || Platform.isIOS;
    final path = await FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: _safeFileName(fileName),
      type: FileType.custom,
      allowedExtensions: [extension],
      bytes: mobile ? Uint8List.fromList(utf8.encode(content)) : null,
    );
    if (path != null && !mobile) {
      await File(path).writeAsString(content, flush: true);
    }
    return path;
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
      fileNameOverrides: [_safeFileName(fileName)],
      subject: fileName,
      text: uiMessages.fileService10(fileName),
    );
  }

  static Future<void> shareJsonFile({
    required String fileName,
    required String content,
  }) async {
    await Share.shareXFiles(
      [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(content)),
          name: fileName,
          mimeType: 'application/json',
        ),
      ],
      fileNameOverrides: [_safeFileName(fileName)],
      subject: fileName,
      text: uiMessages.fileService11(fileName),
    );
  }

  static Future<void> shareDownload(
    DownloadedFile file,
    String name,
    Rect origin,
  ) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      fileNameOverrides: [_safeFileName(name)],
      sharePositionOrigin: origin,
    );
  }

  static Future<void> openDownloadFolder(DownloadedFile file) async {
    final folder = File(file.path).parent;
    if (!await folder.exists()) {
      throw const FileSystemException(UiText.fileService12);
    }
    if (Platform.isWindows) {
      await Process.start('explorer.exe', [
        folder.path,
      ], mode: ProcessStartMode.detached);
      return;
    }
    final result = await Process.run(Platform.isMacOS ? 'open' : 'xdg-open', [
      folder.path,
    ]);
    if (result.exitCode != 0) {
      throw const FileSystemException(UiText.fileService13);
    }
  }

  static String downloadLabel(String name, String label) =>
      label.isEmpty ? name : '$label-$name';

  static String downloadFolder(String label) =>
      label.isEmpty ? 'downloads' : 'downloads/story-${_safeFileName(label)}';

  static Future<DownloadedFile?> existingDownload(
    String fileName, {
    String storyLabel = '',
  }) async {
    final directory = await StorageRoot.directory();
    final name = _safeFileName(fileName);
    final file = File('${directory.path}/${downloadFolder(storyLabel)}/$name');
    return await file.exists()
        ? DownloadedFile(name: name, path: file.path, storyLabel: storyLabel)
        : null;
  }

  static Future<DownloadedFile> _publishDownload(DownloadedFile staged) async {
    final directory = await StorageRoot.directory();
    final folder = Directory(
      '${directory.path}/${downloadFolder(staged.storyLabel)}',
    );
    await folder.create(recursive: true);
    final path = '${folder.path}/${staged.name}';
    await File(staged.path).rename(path);
    return DownloadedFile(
      name: staged.name,
      path: path,
      storyLabel: staged.storyLabel,
    );
  }

  static Future<DownloadedFile> downloadText({
    required String url,
    String? fileName,
    String? stagingId,
    String storyLabel = '',
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final uri = validateUrl(url);
    final directory = await StorageRoot.directory();
    final base = '${directory.path}/downloads';
    final downloadDirectory = Directory(
      stagingId == null
          ? '${directory.path}/${downloadFolder(storyLabel)}'
          : '$base/.staging-${_safeFileName(stagingId)}',
    );
    await downloadDirectory.create(recursive: true);
    final safeName = _safeFileName(
      fileName ??
          (uri.pathSegments.isEmpty ? 'script.json' : uri.pathSegments.last),
    );
    final path = '${downloadDirectory.path}/$safeName';
    final partPath = '$path.part';
    await _downloadToFile(
      url: url,
      partPath: partPath,
      finalPath: path,
      cancellationToken: cancellationToken,
      onProgress: onProgress,
    );
    return DownloadedFile(name: safeName, path: path, storyLabel: storyLabel);
  }

  static Future<DownloadedFile> downloadBinary({
    required String url,
    required String fileName,
    bool reuseExisting = false,
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final directory = await StorageRoot.directory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    await downloadDirectory.create(recursive: true);
    final safeName = _safeFileName(fileName);
    final path = '${downloadDirectory.path}/$safeName';
    if (reuseExisting && await File(path).exists()) {
      return DownloadedFile(name: safeName, path: path);
    }
    await _downloadToFile(
      url: url,
      partPath: '$path.part',
      finalPath: path,
      cancellationToken: cancellationToken,
      onProgress: onProgress,
    );
    return DownloadedFile(name: safeName, path: path);
  }

  static Future<DownloadedFile> saveGeneratedJson({
    required String fileName,
    required String content,
    String storyLabel = '',
    DownloadConflictPolicy conflictPolicy = DownloadConflictPolicy.skip,
  }) async {
    final directory = await StorageRoot.directory();
    final downloadDirectory = Directory(
      '${directory.path}/${downloadFolder(storyLabel)}',
    );
    await downloadDirectory.create(recursive: true);
    final safeName = _safeFileName(fileName);
    final file = File('${downloadDirectory.path}/$safeName');
    if (conflictPolicy == DownloadConflictPolicy.skip && await file.exists()) {
      return DownloadedFile(
        name: safeName,
        path: file.path,
        storyLabel: storyLabel,
      );
    }
    final temporary = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.part',
    );
    try {
      await temporary.writeAsString(content, encoding: utf8, flush: true);
      await temporary.rename(file.path);
    } finally {
      if (await temporary.exists()) await temporary.delete();
    }
    return DownloadedFile(
      name: safeName,
      path: file.path,
      storyLabel: storyLabel,
    );
  }

  static Future<void> _downloadToFile({
    required String url,
    required String partPath,
    required String finalPath,
    DownloadCancellationToken? cancellationToken,
    void Function(double? progress)? onProgress,
  }) async {
    final uri = validateUrl(url);
    if (cancellationToken?.isCancelled ?? false) {
      throw const DownloadCancelledException();
    }

    final partFile = File(partPath);
    var existingLength = await partFile.exists() ? await partFile.length() : 0;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    IOSink? sink;
    try {
      Future<HttpClientResponse> requestFile({required bool resume}) async {
        final request = await client.getUrl(uri);
        request.headers.set(
          HttpHeaders.userAgentHeader,
          'SekaiTextFlutter/1.0',
        );
        if (resume) {
          request.headers.set(
            HttpHeaders.rangeHeader,
            'bytes=$existingLength-',
          );
        }
        return request.close().timeout(const Duration(seconds: 30));
      }

      var response = await requestFile(resume: existingLength > 0);
      if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
          existingLength > 0) {
        await response.drain<void>();
        existingLength = 0;
        response = await requestFile(resume: false);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(uiMessages.fileService14('${response.statusCode}'));
      }

      final resumed = existingLength > 0 && response.statusCode == 206;
      if (!resumed) {
        existingLength = 0;
        await partFile.writeAsBytes(const [], flush: true);
      }
      final total = response.contentLength > 0
          ? response.contentLength + existingLength
          : -1;
      sink = partFile.openWrite(
        mode: resumed ? FileMode.append : FileMode.write,
      );
      onProgress?.call(total > 0 ? existingLength / total : null);
      var received = existingLength;
      await for (final chunk in response) {
        if (cancellationToken?.isCancelled ?? false) {
          throw const DownloadCancelledException();
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(
          total > 0 ? (received / total).clamp(0, 1).toDouble() : null,
        );
      }
      await sink.flush();
      await sink.close();
      sink = null;
      if (cancellationToken?.isCancelled ?? false) {
        throw const DownloadCancelledException();
      }
      final finalFile = File(finalPath);
      if (await finalFile.exists()) await finalFile.delete();
      await partFile.rename(finalPath);
    } finally {
      await sink?.close();
      client.close(force: true);
    }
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
    int? maxBytes,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    cancellationToken?.throwIfCancelled();
    final uri = validateUrl(url);

    final client = HttpClient()..connectionTimeout = timeout;
    void cancelRequest() => client.close(force: true);
    cancellationToken?._cancellationListeners.add(cancelRequest);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, 'SekaiTextFlutter/1.0');
      final response = await request.close().timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(uiMessages.fileService14('${response.statusCode}'));
      }
      final bytes = <int>[];
      final total = response.contentLength;
      onProgress?.call(total > 0 ? 0 : null);
      if (maxBytes != null && total > maxBytes) {
        throw const FormatException(UiText.fileService15);
      }
      await for (final chunk in response.timeout(timeout)) {
        if (cancellationToken?.isCancelled ?? false) {
          throw const DownloadCancelledException();
        }
        if (maxBytes != null && bytes.length + chunk.length > maxBytes) {
          throw const FormatException(UiText.fileService15);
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
    } catch (_) {
      cancellationToken?.throwIfCancelled();
      rethrow;
    } finally {
      cancellationToken?._cancellationListeners.remove(cancelRequest);
      client.close(force: true);
    }
  }

  static Future<List<DownloadedFile>> listDownloads() async {
    final directory = await StorageRoot.directory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    if (!await downloadDirectory.exists()) return const [];
    final files = <DownloadedFile>[];
    await for (final entity in downloadDirectory.list(followLinks: false)) {
      if (entity is Directory) {
        final folder = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
        if (!folder.startsWith('story-')) continue;
        await for (final child in entity.list(followLinks: false)) {
          if (child is File && child.path.endsWith('.json')) {
            files.add(
              DownloadedFile(
                name: child.uri.pathSegments.last,
                path: child.path,
                storyLabel: folder.substring(6),
              ),
            );
          }
        }
      }
      if (entity is File &&
          !entity.path.endsWith('.part') &&
          !entity.path.endsWith('tasks.json')) {
        files.add(
          DownloadedFile(name: entity.uri.pathSegments.last, path: entity.path),
        );
      }
    }
    files.sort((a, b) => a.displayName.compareTo(b.displayName));
    return files;
  }

  static bool isSafeDownloadPath({
    required String downloadsPath,
    required String filePath,
  }) {
    final root = _normalizePath(downloadsPath);
    final candidate = _normalizePath(filePath);
    final prefix = root.endsWith('/') ? root : '$root/';
    if (!candidate.startsWith(prefix)) return false;
    final relative = candidate.substring(prefix.length);
    final parts = relative.split('/');
    if (parts.any((p) => p.isEmpty || p == '.' || p == '..')) return false;
    return parts.length == 1 ||
        (parts.length == 2 &&
            parts.first.startsWith('story-') &&
            parts.last.endsWith('.json'));
  }

  static Future<void> deleteDownload(DownloadedFile downloaded) async {
    final directory = await StorageRoot.directory();
    final downloadDirectory = Directory('${directory.path}/downloads');
    if (!isSafeDownloadPath(
      downloadsPath: downloadDirectory.path,
      filePath: downloaded.path,
    )) {
      throw const FileSystemException(UiText.fileService16);
    }
    final file = File(downloaded.path);
    if (await file.exists()) await file.delete();
  }

  static Future<void> clearCaches() async {
    final directory = await StorageRoot.directory();
    for (final name in ['downloads', 'catalog']) {
      final cache = Directory('${directory.path}/$name');
      if (await cache.exists()) await cache.delete(recursive: true);
    }
  }

  static String _safeFileName(String value) {
    var name = value.trim().isEmpty ? 'script.json' : value.trim();
    name = name.replaceAll(RegExp(r'[\x00-\x1F<>:"/\\|?*]'), '_');
    name = name.replaceFirst(RegExp(r'[. ]+$'), '');
    if (name.isEmpty || name == '.' || name == '..') return 'script.json';
    if (RegExp(
      r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$',
      caseSensitive: false,
    ).hasMatch(name)) {
      name = '_$name';
    }
    return name;
  }

  static String _normalizePath(String value) {
    final normalized = value.replaceAll('\\', '/');
    final withoutTrailingSlash = normalized.replaceFirst(RegExp(r'/+$'), '');
    return Platform.isWindows
        ? withoutTrailingSlash.toLowerCase()
        : withoutTrailingSlash;
  }
}
