part of '../services.dart';

class ProjectSwitchBlocked implements Exception {
  const ProjectSwitchBlocked();
}

class ProjectService {
  static const _suffix = '.sekai-project.json';

  static Future<bool> exists(ProjectSnapshot project) async {
    final directory = await _directory();
    final file = File('${directory.path}/${project.id}$_suffix');
    return await file.exists() || await File('${file.path}.bak').exists();
  }

  static Future<List<ProjectSnapshot>> listProjects() async {
    final directory = await _directory();
    if (!await directory.exists()) return const [];
    final projects = <ProjectSnapshot>[];
    final paths = <String>{};
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File) continue;
      if (entity.path.endsWith(_suffix)) paths.add(entity.path);
      if (entity.path.endsWith('$_suffix.bak')) {
        paths.add(entity.path.substring(0, entity.path.length - 4));
      }
    }
    for (final path in paths) {
      final project = await _read(File(path)) ?? await _read(File('$path.bak'));
      if (project != null) projects.add(project);
    }
    projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return projects;
  }

  static Future<ProjectSnapshot?> _read(File file) async {
    try {
      return _decode(await file.readAsString());
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }

  static ProjectSnapshot? _decode(String content) {
    try {
      final decoded = jsonDecode(content);
      if (decoded is Map<String, dynamic> &&
          ProjectSnapshot.isSnapshotJson(decoded)) {
        return ProjectSnapshot.fromJson(decoded);
      }
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
    return null;
  }

  static Future<void> save(ProjectSnapshot project) async {
    final encoded = jsonEncode(project.toJson());
    final directory = await _directory();
    await directory.create(recursive: true);
    final file = File('${directory.path}/${project.id}$_suffix');
    final temporary = File('${file.path}.tmp');
    final backupTemporary = File('${file.path}.bak.tmp');
    try {
      await temporary.writeAsString(encoded, flush: true);
      if (await file.exists()) {
        final previous = utf8.decode(
          await file.readAsBytes(),
          allowMalformed: true,
        );
        if (previous != encoded && _decode(previous) != null) {
          await backupTemporary.writeAsString(previous, flush: true);
          await backupTemporary.rename('${file.path}.bak');
        }
      }
      await temporary.rename(file.path);
    } finally {
      for (final pending in [temporary, backupTemporary]) {
        if (await pending.exists()) await pending.delete();
      }
    }
  }

  static Future<void> delete(ProjectSnapshot project) async {
    final directory = await _directory();
    final path = '${directory.path}/${project.id}$_suffix';
    for (final file in [File('$path.bak'), File(path)]) {
      if (await file.exists()) await file.delete();
    }
  }

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    return Directory('${root.path}/projects');
  }
}

class ProjectSaveQueue {
  ProjectSaveQueue(this._save);

  final Future<void> Function(ProjectSnapshot project) _save;
  Future<void> _tail = Future<void>.value();

  Future<void> enqueue(ProjectSnapshot project) =>
      _enqueue(() => _save(project));

  Future<void> delete(ProjectSnapshot project) =>
      _enqueue(() => ProjectService.delete(project));

  Future<void> _enqueue(Future<void> Function() operation) {
    final next = _tail.then((_) => operation());
    _tail = next.then<void>((_) {}, onError: (_, _) {});
    return next;
  }
}
