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

typedef LoadedTranslation = ({String body, String speaker});

enum TranslationExportFormat { v2, legacy, legacyWithoutMarkers }

enum EditorNewlineMarker {
  hidden(SourceText.projectSnapshot1, ''),
  arrow('↵', '↵'),
  backslash(r'\N', r'\N');

  const EditorNewlineMarker(this._label, this.symbol);

  final String _label;
  String get label => localizeLabel(_label);
  final String symbol;
}

class TranslationWorkspaceState {
  TranslationWorkspaceState({
    this.lineKey,
    this.cardLayout = true,
    this.exportFormat = TranslationExportFormat.v2,
    this.showReference = true,
    this.autoNormalize = true,
    this.rules = const TranslationRules(),
    this.editorTextScale = 1,
    this.newlineMarker = EditorNewlineMarker.hidden,
    this.highlightReference = true,
    this.showLoadedTranslation = true,
    this.highlightModified = true,
    Map<String, LoadedTranslation> loaded = const {},
  }) : loaded = Map.unmodifiable(loaded);

  final String? lineKey;
  final bool cardLayout;
  final TranslationExportFormat exportFormat;
  final bool showReference;
  final bool autoNormalize;
  final TranslationRules rules;
  final double editorTextScale;
  final EditorNewlineMarker newlineMarker;
  final bool highlightReference;
  final bool showLoadedTranslation;
  final bool highlightModified;
  final Map<String, LoadedTranslation> loaded;

  Map<String, dynamic> toJson() => {
    'lineKey': lineKey,
    'cardLayout': cardLayout,
    'exportFormat': exportFormat.name,
    'showReference': showReference,
    'autoNormalize': autoNormalize,
    'translationRules': rules.toJson(),
    'editorTextScale': editorTextScale,
    'newlineMarker': newlineMarker.name,
    'highlightReference': highlightReference,
    'showLoadedTranslation': showLoadedTranslation,
    'highlightModified': highlightModified,
    'loaded': {
      for (final entry in loaded.entries)
        entry.key: {'body': entry.value.body, 'speaker': entry.value.speaker},
    },
  };

  factory TranslationWorkspaceState.fromJson(Map<String, dynamic> json) {
    final values = json['loaded'];
    return TranslationWorkspaceState(
      lineKey: json['lineKey'] is String ? json['lineKey'] as String : null,
      cardLayout: json['cardLayout'] != false,
      exportFormat:
          TranslationExportFormat.values
              .where((format) => format.name == json['exportFormat'])
              .firstOrNull ??
          TranslationExportFormat.v2,
      showReference: json['showReference'] != false,
      autoNormalize: json['autoNormalize'] != false,
      rules: TranslationRules.fromJson(json['translationRules']),
      editorTextScale: switch (json['editorTextScale']) {
        final num value when value >= 1 && value <= 1.5 => value.toDouble(),
        _ => 1,
      },
      newlineMarker:
          EditorNewlineMarker.values
              .where((value) => value.name == json['newlineMarker'])
              .firstOrNull ??
          EditorNewlineMarker.hidden,
      highlightReference: json['highlightReference'] != false,
      showLoadedTranslation: json['showLoadedTranslation'] != false,
      highlightModified: json['highlightModified'] != false,
      loaded: {
        if (values is Map)
          for (final entry in values.entries)
            if (entry.key is String &&
                entry.value is Map &&
                entry.value['body'] is String &&
                entry.value['speaker'] is String)
              entry.key as String: (
                body: entry.value['body'] as String,
                speaker: entry.value['speaker'] as String,
              ),
      },
    );
  }
}

class ProjectSnapshot {
  ProjectSnapshot({
    required String id,
    required this.name,
    required this.script,
    required this.updatedAt,
    this.scrollOffset = 0,
    this.translationSync = defaultTranslationSync,
    this.translationWorkspace,
  }) : id = _safeProjectId(id);

  final String id;
  final String name;
  final ScriptDocument script;
  final DateTime updatedAt;
  final double scrollOffset;
  final TranslationSyncOptions translationSync;
  final TranslationWorkspaceState? translationWorkspace;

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
    TranslationWorkspaceState? translationWorkspace,
  }) => ProjectSnapshot(
    id: id,
    name: name,
    script: nextScript,
    updatedAt: DateTime.now(),
    scrollOffset: scrollOffset ?? this.scrollOffset,
    translationSync: translationSync ?? this.translationSync,
    translationWorkspace: translationWorkspace ?? this.translationWorkspace,
  );

  ProjectSnapshot withScrollOffset(double offset) => ProjectSnapshot(
    id: id,
    name: name,
    script: script,
    updatedAt: DateTime.now(),
    scrollOffset: offset < 0 ? 0 : offset,
    translationSync: translationSync,
    translationWorkspace: translationWorkspace,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'scriptName': script.name,
    if (script.origin case final origin?) ...{
      'storyLabel': origin.label,
      'eventTitle': origin.eventTitle,
    },
    'updatedAt': updatedAt.toIso8601String(),
    'sourceJson': script.sourceJson,
    'lines': script.lines.map((line) => line.toJson()).toList(),
    'referenceExtras': script.referenceExtras,
    'translationExtras': script.translationExtras,
    'scrollOffset': scrollOffset,
    'syncSceneTranslations': translationSync.scenes,
    'syncSpeakerTranslations': translationSync.speakers,
    'translationWorkspace': translationWorkspace?.toJson(),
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
    final name = uiMessages.projectSnapshot2(
      '${json['name'] ?? UiText.projectSnapshot3}',
    );
    final scriptName = json['scriptName'];
    final savedName = scriptName is String && scriptName.isNotEmpty
        ? scriptName
        : name;
    final resolved = StoryOrigin.resolve(
      savedName,
      label: json['storyLabel'] is String ? json['storyLabel'] as String : '',
      eventTitle: json['eventTitle'] is String
          ? json['eventTitle'] as String
          : null,
    );
    final fileName = resolved.fileName;
    final origin = resolved.label.isEmpty ? null : resolved;
    final sourceJson = json['sourceJson'];
    ScriptDocument? original;
    if (sourceJson is String && sourceJson.isNotEmpty) {
      try {
        original = ScriptDocument.fromJsonText(
          fileName,
          sourceJson,
          origin: origin,
        );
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
      name: fileName,
      origin: origin,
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
      name: savedName != fileName && name == _projectName(savedName)
          ? _projectName(fileName)
          : name,
      script: script,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? DateTime.now(),
      scrollOffset: _doubleValue(json['scrollOffset']),
      translationWorkspace: json['translationWorkspace'] is Map
          ? TranslationWorkspaceState.fromJson(
              Map<String, dynamic>.from(json['translationWorkspace'] as Map),
            )
          : null,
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
    return name.isEmpty ? UiText.projectSnapshot3 : name;
  }
}
