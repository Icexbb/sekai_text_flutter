part of '../services.dart';

class ProjectService {
  static Future<bool> exists(ProjectSnapshot project) async {
    final directory = await _directory();
    return File('${directory.path}/${project.id}.sekai-project.json').exists();
  }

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
