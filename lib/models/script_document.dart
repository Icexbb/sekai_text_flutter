part of '../models.dart';

class ScriptDocument {
  ScriptDocument({
    required this.name,
    required this.lines,
    this.origin,
    this.sourceJson,
    this.scenarioId = '',
    List<String>? referenceExtras,
    List<String>? translationExtras,
  }) : referenceExtras = referenceExtras ?? [],
       translationExtras = translationExtras ?? [];

  final String name;
  final StoryOrigin? origin;
  final List<StoryLine> lines;
  final String? sourceJson;
  final String scenarioId;

  String get exportStem {
    final stem = name.replaceFirst(
      RegExp(r'\.(?:json|asset)$', caseSensitive: false),
      '',
    );
    final legacy = RegExp(
      r'^(mainStory|eventStory|specialStory|card|area_\d+)_(?:source_[a-f0-9]+|sekai_best|haruki_neo)_(.+)$',
    ).firstMatch(stem);
    if (legacy == null) return stem;
    if (scenarioId.isNotEmpty && stem.endsWith('_$scenarioId')) {
      return scenarioId;
    }
    if (legacy[1] == 'card') {
      final card = RegExp(r'^.+-\d+-res\d+_no\d+_(.+)$').firstMatch(legacy[2]!);
      if (card != null) return card[1]!;
    }
    return stem;
  }

  late final Set<String?> _originalTranslationKeys = sourceJson == null
      ? const {}
      : ScriptDocument.fromJsonText(
          name,
          sourceJson!,
        ).lines.map((line) => line.translationKey).toSet();

  String? get translationV2UnavailableReason {
    if (scenarioId.trim().isEmpty || scenarioId.contains(RegExp(r'[\r\n]'))) {
      return UiText.scriptDocument1;
    }
    final keys = lines.map((line) => line.translationKey).toSet();
    if (keys.contains(null) ||
        keys.length != lines.length ||
        keys.length != _originalTranslationKeys.length ||
        !keys.containsAll(_originalTranslationKeys)) {
      return UiText.scriptDocument2;
    }
    return null;
  }

  final List<String> referenceExtras;
  final List<String> translationExtras;

  ScriptDocument copy() => ScriptDocument(
    name: name,
    origin: origin,
    lines: lines.map((line) => StoryLine.fromJson(line.toJson())).toList(),
    sourceJson: sourceJson,
    scenarioId: scenarioId,
    referenceExtras: List<String>.from(referenceExtras),
    translationExtras: List<String>.from(translationExtras),
  );

  void restoreFrom(ScriptDocument snapshot) {
    lines
      ..clear()
      ..addAll(snapshot.lines.map((line) => StoryLine.fromJson(line.toJson())));
    referenceExtras
      ..clear()
      ..addAll(snapshot.referenceExtras);
    translationExtras
      ..clear()
      ..addAll(snapshot.translationExtras);
  }

  int replaceTranslations(String find, String replacement) {
    if (find.isEmpty) return 0;
    var count = 0;
    for (final line in lines) {
      final occurrences = findOccurrences(line.translation, find);
      if (occurrences > 0) {
        line.translation = line.translation.replaceAll(find, replacement);
        line.proofread = false;
        count += occurrences;
      }
    }
    return count;
  }

  int clearTranslations() {
    var count = 0;
    for (final line in lines) {
      if (!line.isUntranslated ||
          line.translation.isNotEmpty ||
          line.speakerTranslation.isNotEmpty ||
          line.explicitEmptySpeaker ||
          line.translationMismatch) {
        line.translation = '';
        line.speakerTranslation = '';
        line.translationMismatch = false;
        line.mismatch = line.referenceMismatch;
        line.proofread = false;
        count++;
      }
    }
    return count;
  }

  int clearReferences() {
    var count = 0;
    for (final line in lines) {
      if (!line.hasReferenceBody &&
          line.referenceSpeaker.isEmpty &&
          !line.referenceMismatch) {
        continue;
      }
      line.reference = '';
      line.hasEmptyReference = false;
      line.referenceSpeaker = '';
      line.referenceMismatch = false;
      line.mismatch = line.translationMismatch;
      line.proofread = false;
      count++;
    }
    count += referenceExtras.length;
    referenceExtras.clear();
    return count;
  }

  int fillSourceTranslations() {
    var count = 0;
    for (final line in lines) {
      if (line.translation == line.sourceText &&
          line.speakerTranslation.isEmpty &&
          !line.proofread) {
        continue;
      }
      line.translation = line.sourceText;
      line.speakerTranslation = '';
      line.translationMismatch = false;
      line.mismatch = line.referenceMismatch;
      line.proofread = false;
      count++;
    }
    return count;
  }

  int normalizeTranslations({
    TranslationRules rules = const TranslationRules(),
  }) {
    var count = 0;
    for (final line in lines) {
      if (!normalizeTranslation(line, rules: rules)) continue;
      count++;
    }
    return count;
  }

  static bool normalizeTranslation(
    StoryLine line, {
    TranslationRules rules = const TranslationRules(),
  }) {
    if (line.bodyState != TranslationBodyState.translated) {
      return false;
    }
    var normalized = line.isDialogue && rules.defaultReplacements
        ? _normalizeTranslationPart(line.translation)
        : line.translation;
    for (final rule in rules.entries) {
      if (rule.kind != TranslationRuleKind.replace) continue;
      normalized = rule.wholeText
          ? rule.replace(normalized)
          : normalized.split(StoryLine._lineBreak).map(rule.replace).join('\n');
    }
    if (StoryLine.textLineCount(normalized) > line.translationLineLimit &&
        StoryLine.textLineCount(normalized) >
            StoryLine.textLineCount(line.translation)) {
      return false;
    }
    if (normalized == line.translation) return false;
    line.translation = normalized;
    line.proofread = false;
    return true;
  }

  static String _normalizeTranslationPart(String value) => value
      .replaceAll(_translationEllipsisPattern, translationEllipsis)
      .replaceAll('(', '（')
      .replaceAll(')', '）')
      .replaceAll(',', '，')
      .replaceAll('?', '？')
      .replaceAll('!', '！')
      .replaceAll('欸', '诶');

  void syncSceneTranslation(StoryLine source) {
    if (source.isDialogue || source.sourceText.trim().isEmpty) return;
    for (final line in lines) {
      if (identical(line, source) ||
          line.isDialogue ||
          line.sourceText != source.sourceText) {
        continue;
      }
      if (source.bodyState == TranslationBodyState.translated) {
        line.translation = source.translation;
      } else {
        line.setBodyState(source.bodyState);
      }
      line.proofread = false;
    }
  }

  int replaceSpeakerTranslations(String speaker, String value) {
    final normalizedSpeaker = speaker.trim();
    if (normalizedSpeaker.isEmpty) return 0;
    final normalizedValue = value.trim();
    var count = 0;
    for (final line in lines) {
      if (!line.isDialogue || line.speaker.trim() != normalizedSpeaker) {
        continue;
      }
      if (line.speakerTranslation == normalizedValue &&
          !line.explicitEmptySpeaker) {
        continue;
      }
      line.speakerTranslation = normalizedValue;
      line.proofread = false;
      count++;
    }
    return count;
  }

  static int findOccurrences(String text, String query) {
    if (query.isEmpty) return 0;
    var count = 0;
    var start = 0;
    while (true) {
      final index = text.indexOf(query, start);
      if (index < 0) return count;
      count++;
      start = index + query.length;
    }
  }

  factory ScriptDocument.fromJsonText(
    String name,
    String content, {
    StoryOrigin? origin,
  }) {
    final decoded = jsonDecode(content.replaceFirst('\uFEFF', ''));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(UiText.scriptDocument3);
    }

    final snippets = _mapList(decoded['Snippets']);
    final talks = _mapList(decoded['TalkData']);
    final effects = _mapList(decoded['SpecialEffectData']);
    var talkIndex = 0;
    var effectIndex = 0;
    var sourceIndex = 0;
    final lines = <StoryLine>[];
    final shakingTalkIndexes = <int>{};
    var shakeTalkIndex = 0;
    var shakeEffectIndex = 0;
    var shaking = false;
    for (final snippet in snippets) {
      final action = _intValue(snippet['Action']);
      if (action == 1) {
        if (shaking) shakingTalkIndexes.add(shakeTalkIndex);
        shakeTalkIndex++;
      } else if (action == 6) {
        if (shakeEffectIndex < effects.length) {
          final effect = effects[shakeEffectIndex];
          final effectType = _intValue(effect['EffectType']);
          if (effectType == 6) {
            if (shakeTalkIndex > 0) {
              shakingTalkIndexes.add(shakeTalkIndex - 1);
            }
            if (_doubleValue(effect['Duration']) > 10) shaking = true;
          } else if (effectType == 26) {
            shaking = false;
          }
        }
        shakeEffectIndex++;
      }
    }

    for (final snippet in snippets) {
      final action = _intValue(snippet['Action']);
      if (action == 1) {
        final currentTalkIndex = talkIndex;
        final talk = talkIndex < talks.length ? talks[talkIndex] : null;
        talkIndex++;
        if (talk == null) continue;
        final displayName = '${talk['WindowDisplayName'] ?? ''}'.trim();
        final speaker = displayName.split('_').first.trim();
        lines.add(
          StoryLine(
            sourceIndex: sourceIndex++,
            kind: StoryLineKind.dialogue,
            originalNumber: currentTalkIndex + 1,
            speaker: speaker.isEmpty ? '未知角色' : speaker,
            sourceText: '${talk['Body'] ?? ''}'.trimRight(),
            voiceIds: _voiceIds(talk['Voices']),
            voiceVolume: StoryLine._validVoiceVolume(
              _mapList(talk['Voices'])
                  .where(
                    (voice) => '${voice['VoiceId'] ?? ''}'.trim().isNotEmpty,
                  )
                  .firstOrNull?['Volume'],
            ),
            windowDisplayName: displayName,
            characterId: _intValue(talk['CharacterId'] ?? talk['CharacterID']),
            character2dId: _talkCharacter2dId(talk),
            closeWindow: _intValue(talk['WhenFinishCloseWindow']) == 1,
            shake:
                talk['Shake'] == true ||
                shakingTalkIndexes.contains(currentTalkIndex),
          ),
        );
      } else if (action == 6) {
        final effect = effectIndex < effects.length
            ? effects[effectIndex]
            : null;
        effectIndex++;
        if (effect == null) continue;
        final effectType = _intValue(effect['EffectType']);
        if (effectType == 8 || effectType == 18) {
          lines.add(
            StoryLine(
              sourceIndex: sourceIndex++,
              kind: StoryLineKind.scene,
              originalNumber: effectIndex,
              speaker: UiText.scriptDocument4,
              sourceText: '${effect['StringVal'] ?? ''}'.trim(),
              effectType: effectType,
            ),
          );
        }
      }
    }

    return ScriptDocument(
      name: name,
      origin: origin,
      lines: lines,
      sourceJson: content,
      scenarioId: decoded['ScenarioId'] is String
          ? decoded['ScenarioId'] as String
          : '',
    );
  }

  static List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return <Map<String, dynamic>>[];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static int _intValue(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  static double _doubleValue(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  static List<String> _voiceIds(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((voice) => '${voice['VoiceId'] ?? ''}'.trim())
        .where((voice) => voice.isNotEmpty)
        .toList();
  }

  static int _talkCharacter2dId(Map<String, dynamic> talk) {
    final talkCharacters = _mapList(talk['TalkCharacters']);
    if (talkCharacters.isNotEmpty) {
      return _intValue(
        talkCharacters.first['Character2dId'] ??
            talkCharacters.first['Character2DId'],
      );
    }
    final voices = _mapList(talk['Voices']);
    if (voices.isNotEmpty) {
      return _intValue(
        voices.first['Character2DId'] ?? voices.first['Character2dId'],
      );
    }
    return 0;
  }

  void insertDialogueAfter(int index, {String? speaker}) {
    if (index < 0 || index >= lines.length) return;
    final current = lines[index];
    lines.insert(
      index + 1,
      StoryLine(
        sourceIndex: index + 1,
        kind: StoryLineKind.dialogue,
        speaker: speaker?.trim().isNotEmpty == true
            ? speaker!.trim()
            : current.speaker,
        sourceText: '',
        inserted: true,
      ),
    );
    _reindexLines();
  }

  void removeLineAt(int index) {
    if (index < 0 || index >= lines.length) return;
    lines.removeAt(index);
    _reindexLines();
  }

  bool mergeLineWithNext(int index) {
    if (index < 0 || index + 1 >= lines.length) return false;
    final current = lines[index];
    final next = lines[index + 1];
    if (current.kind != next.kind ||
        (current.isDialogue && current.speaker != next.speaker)) {
      return false;
    }
    current.sourceText = _joinParts(current.sourceText, next.sourceText);
    current.translation = _joinParts(current.translation, next.translation);
    current.reference = _joinParts(current.reference, next.reference);
    final speakerTranslationConflict =
        current.speakerTranslation.trim().isNotEmpty &&
        next.speakerTranslation.trim().isNotEmpty &&
        current.speakerTranslation.trim() != next.speakerTranslation.trim();
    final referenceSpeakerConflict =
        current.referenceSpeaker.trim().isNotEmpty &&
        next.referenceSpeaker.trim().isNotEmpty &&
        current.referenceSpeaker.trim() != next.referenceSpeaker.trim();
    if (current.speakerTranslation.trim().isEmpty) {
      current.speakerTranslation = next.speakerTranslation;
    }
    if (current.referenceSpeaker.trim().isEmpty) {
      current.referenceSpeaker = next.referenceSpeaker;
    }
    if (current.voiceIds.isEmpty) current.voiceVolume = next.voiceVolume;
    final voices = {...current.voiceIds, ...next.voiceIds};
    current.voiceIds
      ..clear()
      ..addAll(voices);
    current.proofread = false;
    current.translationMismatch =
        current.translationMismatch ||
        next.translationMismatch ||
        speakerTranslationConflict ||
        referenceSpeakerConflict;
    current.referenceMismatch =
        current.referenceMismatch || next.referenceMismatch;
    current.mismatch = current.translationMismatch || current.referenceMismatch;
    lines.removeAt(index + 1);
    _reindexLines();
    return true;
  }

  bool moveLine(int index, int offset) {
    if (index < 0 || index >= lines.length) return false;
    return moveLines([lines[index]], offset);
  }

  bool moveLines(Iterable<StoryLine> selected, int offset) {
    if (offset == 0) return false;
    final selectedLines = <StoryLine>{
      for (final line in selected)
        if (lines.contains(line)) line,
    };
    if (selectedLines.isEmpty) return false;

    final ordered = lines.where(selectedLines.contains).toList();
    var moved = false;
    if (offset < 0) {
      for (final line in ordered) {
        final index = lines.indexOf(line);
        if (index > 0 && !selectedLines.contains(lines[index - 1])) {
          lines.removeAt(index);
          lines.insert(index - 1, line);
          moved = true;
        }
      }
    } else {
      for (final line in ordered.reversed) {
        final index = lines.indexOf(line);
        if (index >= 0 &&
            index + 1 < lines.length &&
            !selectedLines.contains(lines[index + 1])) {
          lines.removeAt(index);
          lines.insert(index + 1, line);
          moved = true;
        }
      }
    }
    if (!moved) return false;
    for (final line in selectedLines) {
      line.translationMismatch = true;
      line.mismatch = true;
      line.proofread = false;
    }
    _reindexLines();
    return true;
  }

  void _reindexLines() {
    for (var index = 0; index < lines.length; index++) {
      lines[index].sourceIndex = index;
    }
  }

  static String _joinParts(String first, String second) {
    if (first.isEmpty) return second;
    if (second.isEmpty) return first;
    return '$first\n$second';
  }
}
