part of '../services.dart';

/// The location pointer stays outside the selected data directory.
class StorageRoot {
  StorageRoot._(this.defaultDirectory, this._support, this._documents);

  static StorageRoot? current;
  static Future<Directory> directory() async =>
      current?.active ?? await getApplicationDocumentsDirectory();

  final Directory defaultDirectory;
  final Directory _support;
  final Directory _documents;
  late Directory active;
  Directory? next;
  String? warning;
  File get _pointer => File('${_support.path}/sekai-text-root.json');
  static const _marker = '.sekai-text-root';
  static bool get mobile => Platform.isAndroid || Platform.isIOS;

  static Future<void> initialize() async {
    final documents = await getApplicationDocumentsDirectory();
    final support = await getApplicationSupportDirectory();
    current = await open(
      documents: documents,
      support: support,
      executable: File(Platform.resolvedExecutable),
      mobile: mobile,
    );
  }

  static Future<StorageRoot> open({
    required Directory documents,
    required Directory support,
    required File executable,
    required bool mobile,
  }) async {
    final standard = mobile
        ? documents
        : Directory('${executable.parent.path}${Platform.pathSeparator}data');
    final store = StorageRoot._(standard, support, documents);
    store.active = standard;
    try {
      if (await store._pointer.exists()) {
        final saved = jsonDecode(await store._pointer.readAsString()) as Map;
        final path = saved['path'] as String;
        final custom = saved['relative'] == true
            ? Directory('${documents.path}/$path')
            : Directory(path);
        if (!await File('${custom.path}/$_marker').exists()) {
          throw const FileSystemException('找不到已选目录');
        }
        await _probe(custom);
        store.active = custom;
        return store;
      }
    } catch (_) {
      store.warning = '已选目录不可用，暂时使用默认目录。原文件仍在原目录。';
    }
    try {
      await standard.create(recursive: true);
      await _probe(standard);
    } on FileSystemException {
      store.active = Directory('${support.path}/SekaiTextData');
      await store.active.create(recursive: true);
      store.warning = '默认目录不可写，已改用应用支持目录。';
    }
    if (!mobile) {
      await store._importLegacyProjects();
    } else {
      final previous = Directory('${support.path}/media-cache');
      final cache = Directory('${store.active.path}/media-cache');
      try {
        if (await previous.exists() && !await cache.exists()) {
          await previous.rename(cache.path);
        }
      } on FileSystemException {
        store.warning = '旧媒体缓存未迁移，图片和语音将按需重新下载。';
      }
    }
    return store;
  }

  // Previous desktop builds used the user's general Documents directory.
  // Only copy recognized projects, never entire folders such as Downloads.
  Future<void> _importLegacyProjects() async {
    final marker = File('${active.path}/.legacy-projects-checked');
    try {
      if (await marker.exists()) return;
      final old = Directory('${_documents.path}/projects');
      if (await old.exists()) {
        final target = Directory('${active.path}/projects');
        await for (final entry in old.list(followLinks: false)) {
          if (entry is! File || !entry.path.endsWith(ProjectService._suffix)) {
            continue;
          }
          final project = await ProjectService._read(entry);
          if (project == null) continue;
          await target.create(recursive: true);
          final dest = File('${target.path}/${entry.uri.pathSegments.last}');
          if (!await dest.exists()) await entry.copy(dest.path);
        }
      }
      final downloads = Directory('${_documents.path}/downloads');
      if (await downloads.exists()) {
        await for (final folder in downloads.list(followLinks: false)) {
          if (folder is! Directory) continue;
          final name = folder.uri.pathSegments.where((s) => s.isNotEmpty).last;
          if (!StoryCategory.values.any(
            (c) => name.startsWith('story-${c.label}-'),
          )) {
            continue;
          }
          final target = Directory('${active.path}/downloads/$name');
          await for (final entry in folder.list(followLinks: false)) {
            if (entry is! File || !entry.path.endsWith('.json')) continue;
            final dest = File('${target.path}/${entry.uri.pathSegments.last}');
            if (await dest.exists()) continue;
            await target.create(recursive: true);
            await entry.copy(dest.path);
          }
        }
      }
      await marker.create();
    } on FileSystemException {
      warning = '部分旧项目或下载未能复制，原文件仍保留在文档目录。';
    }
  }

  static Future<void> _probe(Directory directory) async {
    final file = File(
      '${directory.path}/.sekai-write-${DateTime.now().microsecondsSinceEpoch}',
    );
    await file.create(exclusive: true);
    try {
      await file.writeAsString('ok', flush: true);
    } finally {
      await file.delete();
    }
  }

  Future<void> select(Directory? selected) async {
    if (selected == null ||
        FileService._normalizePath(selected.path) ==
            FileService._normalizePath(defaultDirectory.path)) {
      if (await _pointer.exists()) await _pointer.delete();
      next = defaultDirectory;
      return;
    }
    if (!selected.isAbsolute || !await selected.exists()) {
      throw const FileSystemException('请选择可直接读写的本地目录');
    }
    final target = Directory(await selected.resolveSymbolicLinks());
    final normalized = FileService._normalizePath(target.path);
    for (final root in [active, defaultDirectory]) {
      final base = FileService._normalizePath(root.path);
      if (['downloads', 'catalog', 'projects', 'media-cache'].any(
        (name) =>
            normalized == '$base/$name' ||
            normalized.startsWith('$base/$name/'),
      )) {
        throw const FileSystemException('不能使用项目或缓存目录作为根目录');
      }
    }
    final marker = File('${target.path}/$_marker');
    if (!await marker.exists() &&
        !await target.list(followLinks: false).isEmpty) {
      throw const FileSystemException('请选择空文件夹或曾使用过的 Sekai Text 根目录');
    }
    await _probe(target);
    if (!await marker.exists()) await marker.create(exclusive: true);
    final prefix =
        '${await _documents.resolveSymbolicLinks()}${Platform.pathSeparator}';
    final relative = target.path.startsWith(prefix);
    await _support.create(recursive: true);
    final temp = File('${_pointer.path}.tmp');
    await temp.writeAsString(
      jsonEncode({
        'relative': relative,
        'path': relative ? target.path.substring(prefix.length) : target.path,
      }),
      flush: true,
    );
    await temp.rename(_pointer.path);
    next = target;
  }

  Future<void> selectSubfolder(String name) async {
    if (name.trim().isEmpty ||
        name != FileService.sanitizeFileName(name) ||
        name.startsWith('.')) {
      throw const FormatException('请输入不含路径分隔符的文件夹名称');
    }
    final folder = Directory('${_documents.path}/SekaiText-$name');
    await folder.create();
    await select(folder);
  }
}
