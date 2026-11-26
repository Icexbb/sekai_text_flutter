part of '../models.dart';

String _safeProjectId(String value) {
  final candidate = value.trim();
  if (RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(candidate)) {
    return candidate;
  }
  return 'project-${DateTime.now().microsecondsSinceEpoch}';
}

typedef TranslationSyncOptions = ({bool scenes, bool speakers});

const defaultTranslationSync = (scenes: true, speakers: true);

class ProjectSnapshot {
  ProjectSnapshot({
    required String id,
    required this.name,
    required this.script,
    required this.updatedAt,
    this.scrollOffset = 0,
    this.translationSync = defaultTranslationSync,
  }) : id = _safeProjectId(id);

  final String id;
  final String name;
  final ScriptDocument script;
  final DateTime updatedAt;
  final double scrollOffset;
  final TranslationSyncOptions translationSync;

  factory ProjectSnapshot.create(ScriptDocument script) => ProjectSnapshot(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    name: _projectName(script.name),
    script: script,
    updatedAt: DateTime.now(),
  );

  ProjectSnapshot withScript(
    ScriptDocument nextScript, {
    double? scrollOffset,
    TranslationSyncOptions? translationSync,
  }) => ProjectSnapshot(
    id: id,
    name: name,
    script: nextScript,
    updatedAt: DateTime.now(),
    scrollOffset: scrollOffset ?? this.scrollOffset,
    translationSync: translationSync ?? this.translationSync,
  );

  ProjectSnapshot withScrollOffset(double offset) => ProjectSnapshot(
    id: id,
    name: name,
    script: script,
    updatedAt: DateTime.now(),
    scrollOffset: offset < 0 ? 0 : offset,
    translationSync: translationSync,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'updatedAt': updatedAt.toIso8601String(),
    'sourceJson': script.sourceJson,
    'lines': script.lines.map((line) => line.toJson()).toList(),
    'referenceExtras': script.referenceExtras,
    'translationExtras': script.translationExtras,
    'scrollOffset': scrollOffset,
    'syncSceneTranslations': translationSync.scenes,
    'syncSpeakerTranslations': translationSync.speakers,
  };

  static bool isSnapshotJson(Map<String, dynamic> json) =>
      json['id'] is String &&
      json['name'] is String &&
      json['lines'] is List &&
      (json.containsKey('sourceJson') ||
          json.containsKey('referenceExtras') ||
          json.containsKey('translationExtras'));

  factory ProjectSnapshot.fromJson(Map<String, dynamic> json) {
    final rawLines = json['lines'];
    final name = '${json['name'] ?? '未命名项目'}';
    final sourceJson = json['sourceJson'];
    ScriptDocument? original;
    if (sourceJson is String && sourceJson.isNotEmpty) {
      try {
        original = ScriptDocument.fromJsonText(name, sourceJson);
      } on FormatException {
        // Saved lines remain usable as a legacy project.
      }
    }
    final savedLines = rawLines is List
        ? rawLines
              .whereType<Map>()
              .map(
                (line) => StoryLine.fromJson(Map<String, dynamic>.from(line)),
              )
              .toList()
        : <StoryLine>[];
    // Older snapshots have no stable IDs. Recover them only when the saved
    // event sequence still matches the original, including voice identifiers.
    if (original != null &&
        savedLines.length == original.lines.length &&
        Iterable<int>.generate(savedLines.length).every((i) {
          final saved = savedLines[i];
          final source = original!.lines[i];
          return !saved.inserted &&
              saved.kind == source.kind &&
              saved.effectType == source.effectType &&
              saved.speaker == source.speaker &&
              saved.sourceText == source.sourceText &&
              saved.voiceIds.join('\u0000') == source.voiceIds.join('\u0000');
        })) {
      for (var i = 0; i < savedLines.length; i++) {
        if (savedLines[i].originalNumber != null) continue;
        savedLines[i] = StoryLine.fromJson({
          ...savedLines[i].toJson(),
          'originalNumber': original.lines[i].originalNumber,
        });
      }
    }
    final referenceExtras = json['referenceExtras'] is List
        ? List<String>.from(json['referenceExtras'])
        : <String>[];
    final translationExtras = json['translationExtras'] is List
        ? List<String>.from(json['translationExtras'])
        : <String>[];
    var script = ScriptDocument(
      name: name,
      lines: savedLines,
      sourceJson: original?.sourceJson,
      scenarioId: original?.scenarioId ?? '',
      referenceExtras: referenceExtras,
      translationExtras: translationExtras,
    );
    if (rawLines is! List && original != null) {
      script = original;
    }
    return ProjectSnapshot(
      id: '${json['id'] ?? ''}',
      name: name,
      script: script,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? DateTime.now(),
      scrollOffset: _doubleValue(json['scrollOffset']),
      translationSync: (
        scenes: json['syncSceneTranslations'] != false,
        speakers: json['syncSpeakerTranslations'] != false,
      ),
    );
  }

  static double _doubleValue(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  static String _projectName(String fileName) {
    final name = fileName.replaceFirst(RegExp(r'\.[^.]+$'), '').trim();
    return name.isEmpty ? '未命名项目' : name;
  }
}
