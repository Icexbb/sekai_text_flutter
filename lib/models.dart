import 'dart:convert';

enum StoryLineKind { dialogue, scene }

class StoryLine {
  StoryLine({
    required this.sourceIndex,
    required this.kind,
    required this.speaker,
    required this.sourceText,
    List<String>? voiceIds,
    this.voiceVolume = 1,
    this.windowDisplayName = '',
    this.characterId = 0,
    this.character2dId = 0,
    this.closeWindow = false,
    this.shake = false,
    this.effectType = 0,
    this.inserted = false,
    this.originalNumber,
    this.translation = '',
    this._speakerTranslation = '',
    this.explicitEmptySpeaker = false,
    this.reference = '',
    this.referenceSpeaker = '',
    this.mismatch = false,
    this.translationMismatch = false,
    this.referenceMismatch = false,
    this.proofread = false,
  }) : voiceIds = List<String>.from(voiceIds ?? const []);

  int sourceIndex;
  final StoryLineKind kind;
  final String speaker;
  String sourceText;
  final List<String> voiceIds;
  double voiceVolume;
  final String windowDisplayName;
  final int characterId;
  final int character2dId;
  final bool closeWindow;
  final bool shake;
  final int effectType;
  final bool inserted;
  final int? originalNumber;

  String? get translationKey {
    final number = originalNumber;
    if (number == null || number <= 0) return null;
    final type = isDialogue
        ? 'dialog'
        : effectType == 8
        ? 'banner'
        : 'marker';
    return '$type:$number';
  }

  String translation;
  String _speakerTranslation;
  bool explicitEmptySpeaker;
  String get speakerTranslation => _speakerTranslation;
  set speakerTranslation(String value) {
    _speakerTranslation = value;
    explicitEmptySpeaker = false;
  }

  String reference;
  String referenceSpeaker;
  bool mismatch;
  bool translationMismatch;
  bool referenceMismatch;
  bool proofread;

  bool get isDialogue => kind == StoryLineKind.dialogue;

  bool get isUntranslated => translation.trim().isEmpty;

  String get label => isDialogue ? speaker : '场景';

  String get effectiveSpeaker =>
      speakerTranslation.trim().isEmpty ? speaker : speakerTranslation;

  bool get hasSpeakerDifference =>
      isDialogue &&
      speakerTranslation.trim().isNotEmpty &&
      speakerTranslation.trim() != speaker;

  bool get hasReferenceSpeakerDifference =>
      isDialogue &&
      referenceSpeaker.trim().isNotEmpty &&
      referenceSpeaker.trim() != effectiveSpeaker;

  static const maxTranslationLines = 3;
  static final _lineBreak = RegExp(r'\r\n|[\r\n]');

  static int textLineCount(String text) =>
      _lineBreak.allMatches(text).length + 1;

  List<String> get translationParts => translation.split(_lineBreak);

  bool get hasReferenceDifference =>
      (reference.isNotEmpty && reference != translation) ||
      hasReferenceSpeakerDifference;

  Map<String, dynamic> toJson() => {
    'sourceIndex': sourceIndex,
    'kind': kind.name,
    'speaker': speaker,
    'sourceText': sourceText,
    'voiceIds': voiceIds,
    'voiceVolume': voiceVolume,
    'windowDisplayName': windowDisplayName,
    'characterId': characterId,
    'character2dId': character2dId,
    'closeWindow': closeWindow,
    'shake': shake,
    'effectType': effectType,
    'inserted': inserted,
    'originalNumber': originalNumber,
    'translation': translation,
    'speakerTranslation': speakerTranslation,
    'explicitEmptySpeaker': explicitEmptySpeaker,
    'reference': reference,
    'referenceSpeaker': referenceSpeaker,
    'mismatch': mismatch,
    'translationMismatch': translationMismatch,
    'referenceMismatch': referenceMismatch,
    'proofread': proofread,
  };

  factory StoryLine.fromJson(Map<String, dynamic> json) => StoryLine(
    sourceIndex: int.tryParse('${json['sourceIndex'] ?? 0}') ?? 0,
    kind: '${json['kind']}' == StoryLineKind.scene.name
        ? StoryLineKind.scene
        : StoryLineKind.dialogue,
    speaker: '${json['speaker'] ?? ''}',
    sourceText: '${json['sourceText'] ?? ''}',
    voiceIds: json['voiceIds'] is List
        ? (json['voiceIds'] as List).map((item) => '$item').toList()
        : const [],
    voiceVolume: _validVoiceVolume(json['voiceVolume']),
    windowDisplayName: '${json['windowDisplayName'] ?? ''}',
    characterId: _intValue(json['characterId']),
    character2dId: _intValue(json['character2dId']),
    closeWindow: json['closeWindow'] == true,
    shake: json['shake'] == true,
    effectType: _intValue(json['effectType']),
    inserted: json['inserted'] == true,
    originalNumber: json['originalNumber'] as int?,
    translation: '${json['translation'] ?? ''}',
    speakerTranslation: '${json['speakerTranslation'] ?? ''}',
    explicitEmptySpeaker: json['explicitEmptySpeaker'] == true,
    reference: '${json['reference'] ?? ''}',
    referenceSpeaker: '${json['referenceSpeaker'] ?? ''}',
    mismatch: json['mismatch'] == true,
    translationMismatch:
        json['translationMismatch'] == true ||
        (json['mismatch'] == true && json['referenceMismatch'] != true),
    referenceMismatch: json['referenceMismatch'] == true,
    proofread: json['proofread'] == true,
  );

  static int _intValue(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  static double _validVoiceVolume(dynamic value) {
    final volume = double.tryParse('$value');
    return volume == null || !volume.isFinite
        ? 1
        : volume.clamp(0, 1).toDouble();
  }
}

class CharacterProfile {
  const CharacterProfile({
    required this.id,
    required this.firstName,
    required this.givenName,
    required this.modelName,
    required this.unit,
    required this.assetName,
    this.character2dIds = const [],
  });

  final int id;
  final String firstName;
  final String givenName;
  final String modelName;
  final String unit;
  final String assetName;
  final List<int> character2dIds;

  String get displayName => '$firstName$givenName'.trim();

  String get avatarLabel {
    final value = givenName.trim().isNotEmpty ? givenName.trim() : displayName;
    if (value.isEmpty) return '?';
    return String.fromCharCode(value.runes.first);
  }

  String get unitLabel => switch (unit) {
    'light_sound' => 'Leo/need',
    'idol' => 'MORE MORE JUMP!',
    'street' => 'Vivid BAD SQUAD',
    'theme_park' => 'Wonderlands×Showtime',
    'school_refusal' => '25时，在Nightcord。',
    'piapro' => 'Virtual Singer',
    _ => unit,
  };

  List<String> get speakerAliases {
    final aliases = <String>{givenName, displayName, modelName, assetName};
    for (final value in [modelName, assetName]) {
      aliases.add(value.replaceFirst(RegExp(r'^\d+'), ''));
    }
    return aliases.where((value) => value.trim().isNotEmpty).toList();
  }

  factory CharacterProfile.fromJson(
    Map<String, dynamic> json, {
    String assetName = '',
    List<int> character2dIds = const [],
  }) => CharacterProfile(
    id: _intValue(json['id']),
    firstName: '${json['firstName'] ?? ''}'.trim(),
    givenName: '${json['givenName'] ?? ''}'.trim(),
    modelName: '${json['modelName'] ?? ''}'.trim(),
    unit: '${json['unit'] ?? ''}'.trim(),
    assetName: assetName,
    character2dIds: character2dIds,
  );

  static int _intValue(dynamic value) =>
      value is int ? value : int.tryParse('$value') ?? 0;
}

class CharacterDirectory {
  const CharacterDirectory({required this.profiles});

  final List<CharacterProfile> profiles;

  CharacterProfile? findBySpeaker(String speaker) {
    final name = speaker.trim();
    if (name.isEmpty) return null;
    for (final profile in profiles) {
      if (profile.speakerAliases.any(
        (alias) => alias.toLowerCase() == name.toLowerCase(),
      )) {
        return profile;
      }
    }
    return null;
  }

  CharacterProfile? findByCharacter2dId(int character2dId) {
    if (character2dId <= 0) return null;
    for (final profile in profiles) {
      if (profile.character2dIds.contains(character2dId)) return profile;
    }
    return null;
  }

  factory CharacterDirectory.fromJson({
    required List<dynamic> gameCharacters,
    required List<dynamic> character2ds,
  }) {
    final assets = <int, String>{};
    final character2dIds = <int, List<int>>{};
    for (final item in character2ds.whereType<Map>()) {
      final json = Map<String, dynamic>.from(item);
      final character2dId = CharacterProfile._intValue(json['id']);
      final id = CharacterProfile._intValue(json['characterId']);
      final assetName = '${json['assetName'] ?? ''}'.trim();
      if (character2dId > 0 && id > 0) {
        character2dIds.putIfAbsent(id, () => []).add(character2dId);
      }
      if (id > 0 && assetName.isNotEmpty && !assets.containsKey(id)) {
        assets[id] = assetName;
      }
    }
    final profiles = gameCharacters
        .whereType<Map>()
        .map((item) {
          final json = Map<String, dynamic>.from(item);
          final id = CharacterProfile._intValue(json['id']);
          return CharacterProfile.fromJson(
            json,
            assetName: assets[id] ?? '',
            character2dIds: character2dIds[id] ?? const [],
          );
        })
        .where((profile) => profile.id > 0 && profile.givenName.isNotEmpty)
        .toList();
    return CharacterDirectory(profiles: profiles);
  }
}

class ScriptDocument {
  ScriptDocument({
    required this.name,
    required this.lines,
    this.sourceJson,
    this.scenarioId = '',
    List<String>? referenceExtras,
    List<String>? translationExtras,
  }) : referenceExtras = referenceExtras ?? [],
       translationExtras = translationExtras ?? [];

  final String name;
  final List<StoryLine> lines;
  final String? sourceJson;
  final String scenarioId;

  late final Set<String?> _originalTranslationKeys = sourceJson == null
      ? const {}
      : ScriptDocument.fromJsonText(
          name,
          sourceJson!,
        ).lines.map((line) => line.translationKey).toSet();

  String? get translationV2UnavailableReason {
    if (scenarioId.trim().isEmpty || scenarioId.contains(RegExp(r'[\r\n]'))) {
      return '剧本缺少有效的 ScenarioId';
    }
    final keys = lines.map((line) => line.translationKey).toSet();
    if (keys.contains(null) ||
        keys.length != lines.length ||
        keys.length != _originalTranslationKeys.length ||
        !keys.containsAll(_originalTranslationKeys)) {
      return '当前事件与原剧本不一致，请恢复原剧本事件或使用旧 TXT';
    }
    return null;
  }

  final List<String> referenceExtras;
  final List<String> translationExtras;

  ScriptDocument copy() => ScriptDocument(
    name: name,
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
      if (line.translation.isNotEmpty ||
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
      if (line.reference.isEmpty &&
          line.referenceSpeaker.isEmpty &&
          !line.referenceMismatch) {
        continue;
      }
      line.reference = '';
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

  int normalizeTranslations() {
    var count = 0;
    for (final line in lines) {
      if (!line.isDialogue || line.translation.trim().isEmpty) continue;
      final normalized = line.translation
          .split('\n')
          .map(_normalizeTranslationPart)
          .join('\n');
      if (normalized == line.translation) continue;
      line.translation = normalized;
      line.proofread = false;
      count++;
    }
    return count;
  }

  static String _normalizeTranslationPart(String value) => value
      .replaceAllMapped(RegExp(r'(?:\.{3,}|…+)'), (_) => '……')
      .replaceAll('(', '（')
      .replaceAll(')', '）')
      .replaceAll(',', '，')
      .replaceAll('?', '？')
      .replaceAll('!', '！')
      .replaceAll('欸', '诶');

  int replaceSpeakerTranslations(String speaker, String value) {
    final normalizedSpeaker = speaker.trim();
    if (normalizedSpeaker.isEmpty) return 0;
    final normalizedValue = value.trim();
    var count = 0;
    for (final line in lines) {
      if (!line.isDialogue || line.speaker != normalizedSpeaker) continue;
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

  factory ScriptDocument.fromJsonText(String name, String content) {
    final decoded = jsonDecode(content.replaceFirst('\uFEFF', ''));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('剧本 JSON 顶层必须是对象');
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
              speaker: '场景',
              sourceText: '${effect['StringVal'] ?? ''}'.trim(),
              effectType: effectType,
            ),
          );
        }
      }
    }

    return ScriptDocument(
      name: name,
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

enum StoryCategory { main, event, special, character, area, greet }

extension StoryCategoryLabel on StoryCategory {
  String get label => switch (this) {
    StoryCategory.main => '主线剧情',
    StoryCategory.event => '活动剧情',
    StoryCategory.special => '特殊剧情',
    StoryCategory.character => '角色剧情',
    StoryCategory.area => '地图对话',
    StoryCategory.greet => '主界面语音',
  };
}

const storyDirectoryCategories = <StoryCategory>[
  StoryCategory.main,
  StoryCategory.event,
  StoryCategory.special,
  StoryCategory.character,
  StoryCategory.area,
];

class StoryDataSource {
  const StoryDataSource({
    required this.name,
    required this.cacheKey,
    required this.sourceTemplate,
    required this.storageBaseUrl,
    required this.actionSetTemplate,
    required this.memberStoryTemplate,
    required this.eventStoryTemplate,
    required this.specialStoryTemplate,
    required this.unitStoryTemplate,
    required this.systemVoiceTemplate,
    this.eventBannerTemplate,
    this.usageWeight = 1,
  });

  final String name;
  final String cacheKey;
  final String sourceTemplate;
  final String storageBaseUrl;
  final String actionSetTemplate;
  final String memberStoryTemplate;
  final String eventStoryTemplate;
  final String specialStoryTemplate;
  final String unitStoryTemplate;
  final String systemVoiceTemplate;
  final String? eventBannerTemplate;
  final int usageWeight;
  static const automatic = '自动';

  static const sekaiBest = StoryDataSource(
    name: 'Sekai Best',
    cacheKey: 'sekai_best',
    sourceTemplate:
        'https://sekai-world.github.io/sekai-master-db-diff/{type}.json',
    storageBaseUrl: 'https://storage.sekai.best/sekai-jp-assets/',
    actionSetTemplate: 'scenario/actionset/{abName}/{scenarioId}.asset',
    memberStoryTemplate: 'character/member/{abName}/{scenarioId}.asset',
    eventStoryTemplate: 'event_story/{abName}/scenario/{scenarioId}.asset',
    specialStoryTemplate: 'scenario/special/{abName}/{scenarioId}.asset',
    unitStoryTemplate: 'scenario/unitstory/{abName}/{scenarioId}.asset',
    systemVoiceTemplate: 'sound/systemvoice/{abName}/{voiceId}.mp3',
    eventBannerTemplate: 'home/banner/{assetbundleName}/{assetbundleName}.png',
  );

  static const harukiNeo = StoryDataSource(
    name: 'Haruki NEO',
    cacheKey: 'haruki_neo',
    sourceTemplate: 'https://sekai-master-direct.haruki.seiunx.com/haruki-sekai-master/master/{type}.json',
    storageBaseUrl:
        'https://production-sekai-assets.neo.bot.haruki.seiunx.com/jp-assets/',
    actionSetTemplate: 'startapp/scenario/actionset/{abName}/{scenarioId}.json',
    memberStoryTemplate: 'startapp/character/member/{abName}/{scenarioId}.json',
    eventStoryTemplate:
        'ondemand/event_story/{abName}/scenario/{scenarioId}.json',
    specialStoryTemplate:
        'startapp/scenario/special/{abName}/{scenarioId}.json',
    unitStoryTemplate: 'startapp/scenario/unitstory/{abName}/{scenarioId}.json',
    systemVoiceTemplate: 'startapp/sound/systemvoice/{abName}/{voiceId}.mp3',
  );

  static const presets = [sekaiBest, harukiNeo];

  String indexUrl(String type) => sourceTemplate.replaceFirst('{type}', type);

  String actionSetUrl(String assetName, String scenarioId) =>
      _assetUrl(actionSetTemplate, assetName, scenarioId);

  String memberStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(memberStoryTemplate, assetName, scenarioId);

  String eventStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(eventStoryTemplate, assetName, scenarioId);

  String specialStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(specialStoryTemplate, assetName, scenarioId);

  String unitStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(unitStoryTemplate, assetName, scenarioId);

  String systemVoiceUrl(String assetName, String voiceId) =>
      '$storageBaseUrl${systemVoiceTemplate.replaceAll('{abName}', assetName).replaceAll('{voiceId}', voiceId)}';

  Uri? artworkUri(StoryCollection story, {bool trained = false}) {
    final bundle = story.artworkBundle;
    if (bundle.isEmpty || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(bundle)) {
      return null;
    }
    if (story.category == StoryCategory.event && !trained) {
      final template = eventBannerTemplate;
      final storyBundle = story.chapters.firstOrNull?.assetName ?? '';
      if (template == null ||
          (template.contains('{abName}') && storyBundle.isEmpty)) {
        return null;
      }
      return Uri.parse(
        '$storageBaseUrl${template.replaceAll('{assetbundleName}', bundle).replaceAll('{abName}', Uri.encodeComponent(storyBundle))}',
      );
    }
    if (story.category != StoryCategory.character ||
        (trained && !story.hasTrainedArtwork)) {
      return null;
    }
    final folder = memberStoryTemplate
        .substring(0, memberStoryTemplate.lastIndexOf('/') + 1)
        .replaceAll('{abName}', bundle);
    return Uri.parse(
      '$storageBaseUrl$folder${trained ? 'card_after_training.png' : 'card_normal.png'}',
    );
  }

  static StoryDataSource fromName(String? name) => presets.firstWhere(
    (source) => source.name == name,
    orElse: () => sekaiBest,
  );

  String _assetUrl(String template, String assetName, String scenarioId) =>
      '$storageBaseUrl${template.replaceAll('{abName}', assetName).replaceAll('{scenarioId}', scenarioId)}';
}

class StoryChapter {
  const StoryChapter({
    required this.id,
    required this.title,
    required this.assetName,
    required this.url,
    required this.fileName,
    this.scenarioId = '',
    this.characterIds = const [],
    this.areaId = 0,
    this.areaName = '',
    this.rarity = '',
    this.scriptId = '',
    this.actionSetType = '',
    this.isNextGrade = false,
    this.isBaseArea = false,
    this.archivePublishedAt = 0,
    this.releaseConditionId = 0,
    this.generatedContent,
    this.voiceId = '',
  });

  final String id;
  final String title;
  final String assetName;
  final String url;
  final String fileName;
  final String scenarioId;
  final List<int> characterIds;
  final int areaId;
  final String areaName;
  final String rarity;
  final String scriptId;
  final String actionSetType;
  final bool isNextGrade;
  final bool isBaseArea;
  final int archivePublishedAt;
  final int releaseConditionId;
  final String? generatedContent;
  final String voiceId;
}

class StoryCollection {
  const StoryCollection({
    required this.id,
    required this.title,
    required this.category,
    required this.chapters,
    this.characterIds = const [],
    this.eventType = '',
    this.eventNumber,
    this.artworkBundle = '',
    this.hasTrainedArtwork = false,
  });

  final String id;
  final String title;
  final StoryCategory category;
  final List<StoryChapter> chapters;
  final List<int> characterIds;
  final String eventType;
  final int? eventNumber;
  static const eventGroupSize = 50;

  int? get eventGroupStart {
    final number = eventNumber;
    return number == null
        ? null
        : ((number - 1) ~/ eventGroupSize) * eventGroupSize + 1;
  }

  final String artworkBundle;
  final bool hasTrainedArtwork;
}

class _GreetBucket {
  _GreetBucket({required this.key, required this.title, required this.sortKey});

  final String key;
  final String title;
  int sortKey;
  final List<StoryChapter> chapters = [];
}

class _GreetGroupInfo {
  const _GreetGroupInfo({required this.key, required this.title});

  final String key;
  final String title;
}

class StoryCatalog {
  const StoryCatalog({
    required this.mainStories,
    required this.eventStories,
    required this.specialStories,
    this.characterStories = const [],
    this.areaStories = const [],
    this.greetStories = const [],
    this.greetTimeStories = const [],
    this.source = StoryDataSource.sekaiBest,
    required this.updatedAt,
  });

  final List<StoryCollection> mainStories;
  final List<StoryCollection> eventStories;
  final List<StoryCollection> specialStories;
  final List<StoryCollection> characterStories;
  final List<StoryCollection> areaStories;
  final List<StoryCollection> greetStories;
  final List<StoryCollection> greetTimeStories;
  final StoryDataSource source;
  final DateTime updatedAt;

  List<StoryCollection> forCategory(StoryCategory category) =>
      switch (category) {
        StoryCategory.main => mainStories,
        StoryCategory.event => eventStories,
        StoryCategory.special => specialStories,
        StoryCategory.character => characterStories,
        StoryCategory.area => areaStories,
        StoryCategory.greet => greetStories,
      };

  List<StoryCollection> forGreetSort({bool byTime = false}) =>
      byTime ? greetTimeStories : greetStories;

  factory StoryCatalog.fromJson({
    required List<dynamic> events,
    required List<dynamic> eventStories,
    required List<dynamic> unitStories,
    required List<dynamic> specialStories,
    List<dynamic> cards = const [],
    List<dynamic> actionSets = const [],
    List<dynamic> areas = const [],
    List<dynamic> character2ds = const [],
    List<dynamic> cardEpisodes = const [],
    List<dynamic> worldBlooms = const [],
    List<dynamic> systemLive2ds = const [],
    StoryDataSource source = StoryDataSource.sekaiBest,
  }) {
    final main = <StoryCollection>[];
    final sortedUnits = _mapList(unitStories)
      ..sort((a, b) => _intValue(a['seq']).compareTo(_intValue(b['seq'])));
    for (final unit in sortedUnits) {
      final unitName =
          _unitNames['${unit['unit']}'] ?? '${unit['unit'] ?? '未知组合'}';
      final assetName = '${unit['assetbundleName'] ?? unit['unit'] ?? ''}';
      final chapters = <StoryChapter>[];
      final chapterGroups = _mapList(unit['chapters']);
      for (final group in chapterGroups) {
        final chapterAssetName = '${group['assetbundleName'] ?? assetName}'
            .trim();
        for (final episode in _mapList(group['episodes'])) {
          final scenarioId = '${episode['scenarioId'] ?? ''}';
          if (scenarioId.isEmpty) continue;
          chapters.add(
            _chapter(
              id: 'main:$assetName:$scenarioId',
              title: '${episode['title'] ?? scenarioId}',
              assetName: chapterAssetName,
              scenarioId: scenarioId,
              url: source.unitStoryUrl(chapterAssetName, scenarioId),
              prefix: 'mainStory',
              source: source,
            ),
          );
        }
      }
      if (chapters.isNotEmpty) {
        main.add(
          StoryCollection(
            id: 'main:$assetName',
            title: unitName,
            category: StoryCategory.main,
            chapters: chapters,
          ),
        );
      }
    }

    final eventMetadata = <String, Map<String, dynamic>>{
      for (final event in _mapList(events)) '${event['id']}': event,
    };
    final eventStoriesByEventId = <String, Map<String, dynamic>>{
      for (final story in _mapList(eventStories))
        '${story['eventId'] ?? story['id']}': story,
    };
    final eventStoryIdsByEventId = <String, int>{
      for (final story in _mapList(eventStories))
        '${story['eventId'] ?? story['id']}': _intValue(story['id']),
    };
    final worldBloomCharactersByEvent = <String, List<int>>{};
    for (final chapter in _mapList(worldBlooms)) {
      if ('${chapter['worldBloomChapterType'] ?? ''}' != 'game_character') {
        continue;
      }
      final eventId = '${chapter['eventId'] ?? ''}';
      final characterId = _canonicalCharacterId(
        _intValue(chapter['gameCharacterId']),
      );
      if (eventId.isEmpty || characterId <= 0) continue;
      final characters = worldBloomCharactersByEvent.putIfAbsent(
        eventId,
        () => [],
      );
      if (!characters.contains(characterId)) characters.add(characterId);
    }
    final activity = <StoryCollection>[];
    for (final entry in eventMetadata.entries) {
      final metadata = entry.value;
      final story = eventStoriesByEventId[entry.key];
      final assetName =
          '${story?['assetbundleName'] ?? story?['assetBundleName'] ?? metadata['assetbundleName'] ?? metadata['assetBundleName'] ?? ''}';
      final eventType = '${metadata['eventType'] ?? ''}'.trim();
      final bannerCharacterId = _canonicalCharacterId(
        _intValue(story?['bannerGameCharacterUnitId']),
      );
      final eventCharacterIds = eventType == 'world_bloom'
          ? worldBloomCharactersByEvent[entry.key] ?? const <int>[]
          : bannerCharacterId > 0
          ? [bannerCharacterId]
          : const <int>[];
      final chapters = <StoryChapter>[];
      for (final episode in _mapList(story?['eventStoryEpisodes'])) {
        final scenarioId = '${episode['scenarioId'] ?? ''}';
        if (scenarioId.isEmpty || assetName.isEmpty) continue;
        chapters.add(
          _chapter(
            id: 'event:$assetName:$scenarioId',
            title: _episodeTitle(episode, scenarioId),
            assetName: assetName,
            scenarioId: scenarioId,
            url: source.eventStoryUrl(assetName, scenarioId),
            prefix: 'eventStory',
            source: source,
            characterIds: eventCharacterIds,
          ),
        );
      }
      if (chapters.isNotEmpty) {
        activity.add(
          StoryCollection(
            id: 'event:${entry.key}',
            title: '${metadata['name'] ?? '活动 ${entry.key}'}',
            category: StoryCategory.event,
            chapters: chapters,
            characterIds: eventCharacterIds,
            eventType: eventType,
            artworkBundle:
                '${metadata['assetbundleName'] ?? metadata['assetBundleName'] ?? ''}',
          ),
        );
      }
    }
    int activitySortKey(StoryCollection collection) {
      final eventId = _numericId(collection.id);
      return eventStoryIdsByEventId['$eventId'] ?? eventId;
    }

    activity.sort((a, b) => activitySortKey(a).compareTo(activitySortKey(b)));
    for (var index = 0; index < activity.length; index++) {
      final collection = activity[index];
      final eventId = _numericId(collection.id);
      final indexLabel = '# ${index + 1}';
      final eventIdLabel = eventId > 0 && eventId != index + 1
          ? ' · 活动 ID $eventId'
          : '';
      activity[index] = StoryCollection(
        id: collection.id,
        title: '$indexLabel$eventIdLabel · ${collection.title}',
        category: collection.category,
        chapters: collection.chapters,
        characterIds: collection.characterIds,
        eventType: collection.eventType,
        eventNumber: index + 1,
        artworkBundle: collection.artworkBundle,
      );
    }
    activity.sort((a, b) => activitySortKey(b).compareTo(activitySortKey(a)));

    final specialCollections = <StoryCollection>[];
    for (final story in _mapList(specialStories)) {
      final parentAssetName = '${story['assetbundleName'] ?? ''}';
      final title = '${story['title'] ?? parentAssetName}'.trim();
      final chapters = <StoryChapter>[];
      for (final episode in _mapList(story['episodes'])) {
        final scenarioId = '${episode['scenarioId'] ?? ''}';
        final episodeAssetName = '${episode['assetbundleName'] ?? ''}'.trim();
        final assetName = source.name == StoryDataSource.sekaiBest.name
            ? parentAssetName
            : (episodeAssetName.isEmpty ? parentAssetName : episodeAssetName);
        if (scenarioId.isEmpty || assetName.isEmpty) continue;
        chapters.add(
          _chapter(
            id: 'special:$assetName:$scenarioId',
            title: '${episode['title'] ?? scenarioId}',
            assetName: assetName,
            scenarioId: scenarioId,
            url: source.specialStoryUrl(assetName, scenarioId),
            prefix: 'specialStory',
            source: source,
          ),
        );
      }
      if (chapters.isNotEmpty) {
        final storyId = '${story['id'] ?? parentAssetName}'.trim();
        specialCollections.add(
          StoryCollection(
            id: 'special:$storyId',
            title: title.isEmpty ? storyId : title,
            category: StoryCategory.special,
            chapters: chapters,
          ),
        );
      }
    }
    specialCollections.sort(
      (a, b) => _numericId(a.id).compareTo(_numericId(b.id)),
    );

    final episodesByCardId = <String, List<Map<String, dynamic>>>{};
    for (final episode in _mapList(cardEpisodes)) {
      final cardId = '${episode['cardId'] ?? ''}';
      if (cardId.isNotEmpty) {
        episodesByCardId.putIfAbsent(cardId, () => []).add(episode);
      }
    }
    final cardRows = _mapList(cards);
    cardRows.sort((a, b) => _intValue(a['id']).compareTo(_intValue(b['id'])));
    final characterStories = <StoryCollection>[];
    for (final card in cardRows) {
      if ('${card['assetbundleName'] ?? ''}'.isEmpty) continue;
      final characterId = _canonicalCharacterId(_intValue(card['characterId']));
      final chapters = _cardChapters(
        card: card,
        prefix: 'card',
        episodes: episodesByCardId['${card['id']}'],
        source: source,
      );
      if (characterId > 0 && chapters.isNotEmpty) {
        final cardId = '${card['id'] ?? ''}'.trim();
        characterStories.add(
          StoryCollection(
            id: 'character:$cardId',
            title: _cardStoryTitle(card, characterId),
            category: StoryCategory.character,
            characterIds: [characterId],
            chapters: chapters,
            artworkBundle:
                '${card['assetbundleName'] ?? card['assetBundleName'] ?? ''}',
            hasTrainedArtwork: const [
              'rarity_3',
              'rarity_4',
            ].contains(card['cardRarityType']),
          ),
        );
      }
    }

    final areaNames = <int, String>{};
    final baseAreaIds = <int>{};
    for (final area in _mapList(areas)) {
      final id = _intValue(area['id']);
      final name = '${area['name'] ?? ''}'.trim();
      final subName = '${area['subName'] ?? ''}'.trim();
      if (id > 0 && name.isNotEmpty) {
        areaNames[id] = subName.isEmpty ? name : '$name $subName';
      }
      if (id > 0 && _boolValue(area['isBaseArea'])) {
        baseAreaIds.add(id);
      }
    }
    final character2dToCharacter = <int, int>{
      for (final character2d in _mapList(character2ds))
        if (_intValue(character2d['id']) > 0 &&
            _intValue(character2d['characterId']) > 0)
          _intValue(character2d['id']): _intValue(character2d['characterId']),
    };
    final areaChapters = <StoryChapter>[];
    for (final action in _mapList(actionSets)) {
      final scenarioId = '${action['scenarioId'] ?? ''}';
      final actionId = _intValue(action['id']);
      if (scenarioId.isEmpty || actionId <= 0) continue;
      final areaId = _intValue(action['areaId']);
      if (areas.isNotEmpty && !areaNames.containsKey(areaId)) continue;
      final group = actionId ~/ 100;
      final characters = action['characterIds'] is List
          ? (action['characterIds'] as List)
                .map(_intValue)
                .map((id) => character2dToCharacter[id] ?? id)
                .map(_canonicalCharacterId)
                .toSet()
                .map((id) => _characterNames[id] ?? '角色$id')
                .join('·')
          : '';
      final characterIds = action['characterIds'] is List
          ? (action['characterIds'] as List)
                .map(_intValue)
                .map((id) => character2dToCharacter[id] ?? id)
                .map(_canonicalCharacterId)
                .where((id) => id > 0)
                .toSet()
                .toList()
          : const <int>[];
      final areaLabel = areaNames[areaId] ?? '地图 $areaId';
      areaChapters.add(
        StoryChapter(
          id: 'area:$actionId:$scenarioId',
          title: '$areaLabel · $characters',
          assetName: 'group$group',
          url: source.actionSetUrl('group$group', scenarioId),
          fileName: _storyFileName(
            prefix: 'area_$actionId',
            source: source,
            assetName: 'group$group',
            scenarioId: scenarioId,
          ),
          scenarioId: scenarioId,
          characterIds: characterIds,
          areaId: areaId,
          areaName: areaLabel,
          scriptId: '${action['scriptId'] ?? ''}'.trim(),
          actionSetType: '${action['actionSetType'] ?? ''}'.trim(),
          isNextGrade: _boolValue(action['isNextGrade']),
          isBaseArea: baseAreaIds.contains(areaId),
          archivePublishedAt: _intValue(action['archivePublishedAt']),
          releaseConditionId: _intValue(action['releaseConditionId']),
        ),
      );
    }
    areaChapters.sort((a, b) => _numericId(a.id).compareTo(_numericId(b.id)));

    final greetingsByCharacter = <int, List<StoryChapter>>{};
    final greetingsByTime = <String, _GreetBucket>{};
    for (var index = 0; index < systemLive2ds.length; index++) {
      final item = systemLive2ds[index];
      if (item is! Map) continue;
      final row = Map<String, dynamic>.from(item);
      final characterId = _canonicalCharacterId(_intValue(row['characterId']));
      final serif = '${row['serif'] ?? ''}'.trim();
      final voice = '${row['voice'] ?? ''}'.trim();
      final assetName = '${row['assetbundleName'] ?? ''}'.trim();
      if (characterId <= 0 || serif.isEmpty || voice.isEmpty) continue;
      final rowId = _intValue(row['id']) > 0 ? _intValue(row['id']) : index + 1;
      final encodedVoiceId = 'systemvoice:${source.cacheKey}:$assetName:$voice';
      final content = jsonEncode({
        'Snippets': [
          {'Action': 1, 'ReferenceIndex': 0},
        ],
        'TalkData': [
          {
            'WindowDisplayName': characterLabel(characterId),
            'Body': serif,
            'Voices': [
              {'VoiceId': encodedVoiceId},
            ],
            'WhenFinishCloseWindow': 0,
          },
        ],
      });
      final preview = serif.replaceAll(RegExp(r'\s+'), ' ');
      final shortPreview = preview.length > 32
          ? '${preview.substring(0, 32)}…'
          : preview;
      final publishedAt = _intValue(row['publishedAt']);
      final chapter = StoryChapter(
        id: 'greet:$characterId:$rowId',
        title: '$voice · $shortPreview',
        assetName: assetName,
        scenarioId: voice,
        url: '',
        fileName: _storyFileName(
          prefix: 'greet',
          source: source,
          assetName: '$characterId-$assetName',
          scenarioId: '$rowId-$voice',
        ),
        characterIds: [characterId],
        archivePublishedAt: publishedAt,
        generatedContent: content,
        voiceId: voice,
      );
      greetingsByCharacter.putIfAbsent(characterId, () => []).add(chapter);
      final group = _greetGroupInfo(
        characterId: characterId,
        voice: voice,
        year: _greetYear(row, voice),
      );
      final bucket = greetingsByTime.putIfAbsent(
        group.key,
        () => _GreetBucket(
          key: group.key,
          title: group.title,
          sortKey: publishedAt > 0 ? publishedAt : index,
        ),
      );
      final sortKey = publishedAt > 0 ? publishedAt : index;
      if (sortKey > bucket.sortKey) bucket.sortKey = sortKey;
      bucket.chapters.add(chapter);
    }
    final greetStories = [
      for (final entry in greetingsByCharacter.entries)
        StoryCollection(
          id: 'greet:${entry.key}',
          title: characterLabel(entry.key),
          category: StoryCategory.greet,
          characterIds: [entry.key],
          chapters: entry.value
            ..sort(
              (a, b) => b.archivePublishedAt.compareTo(a.archivePublishedAt),
            ),
        ),
    ]..sort((a, b) => _numericId(a.id).compareTo(_numericId(b.id)));
    final greetTimeStories = greetingsByTime.values.toList()
      ..sort((a, b) => b.sortKey.compareTo(a.sortKey));
    final greetTimeCollections = [
      for (final bucket in greetTimeStories)
        StoryCollection(
          id: 'greet:time:${bucket.key}',
          title: bucket.title,
          category: StoryCategory.greet,
          chapters: bucket.chapters
            ..sort(
              (a, b) => b.archivePublishedAt.compareTo(a.archivePublishedAt),
            ),
        ),
    ];

    return StoryCatalog(
      mainStories: main,
      eventStories: activity,
      characterStories: characterStories,
      areaStories: areaChapters.isEmpty
          ? const []
          : [
              StoryCollection(
                id: 'area:all',
                title: '地图对话',
                category: StoryCategory.area,
                chapters: areaChapters,
              ),
            ],
      greetStories: greetStories,
      greetTimeStories: greetTimeCollections,
      specialStories: specialCollections,
      source: source,
      updatedAt: DateTime.now(),
    );
  }

  static StoryChapter _chapter({
    required String id,
    required String title,
    required String assetName,
    required String scenarioId,
    required String url,
    required String prefix,
    required StoryDataSource source,
    List<int> characterIds = const [],
  }) {
    final fileName = _storyFileName(
      prefix: prefix,
      source: source,
      assetName: assetName,
      scenarioId: scenarioId,
    );
    return StoryChapter(
      id: id,
      title: title,
      assetName: assetName,
      url: url,
      fileName: fileName,
      scenarioId: scenarioId,
      characterIds: characterIds,
    );
  }

  static int _greetYear(Map<String, dynamic> row, String voice) {
    final raw = row['publishedAt'];
    var value = _intValue(raw);
    if (value >= 100000000000) {
      value = DateTime.fromMillisecondsSinceEpoch(
        value,
        isUtc: true,
      ).add(const Duration(hours: 9)).year;
    } else if (value >= 1000000000) {
      value = DateTime.fromMillisecondsSinceEpoch(
        value * 1000,
        isUtc: true,
      ).add(const Duration(hours: 9)).year;
    } else if (value < 1900 || value > 2100) {
      value = 0;
    }
    if (value > 0) return value;
    final parsed = DateTime.tryParse('${raw ?? ''}');
    if (parsed != null) {
      return parsed.toUtc().add(const Duration(hours: 9)).year;
    }
    final match = RegExp(r'(?:19|20)\d{2}').firstMatch(voice);
    return match == null ? 0 : int.tryParse(match.group(0)!) ?? 0;
  }

  static _GreetGroupInfo _greetGroupInfo({
    required int characterId,
    required String voice,
    required int year,
  }) {
    final lower = voice.toLowerCase();
    final suffix = year > 0 ? ' $year' : '';
    const seasons = {
      'spring': '春季语音',
      'summer': '夏季语音',
      'autumn': '秋季语音',
      'winter': '冬季语音',
    };
    for (final entry in seasons.entries) {
      if (lower.contains(entry.key)) {
        return _GreetGroupInfo(
          key: 'season:${entry.key}:$year',
          title: '${entry.value}$suffix',
        );
      }
    }
    const holidays = {
      'newyear': '新年语音',
      'setsubun': '节分语音',
      'valentine': '情人节语音',
      'hinamatsuri': '女儿节语音',
      'whiteday': '白情语音',
      'aprilfool': '愚人节语音',
      'tanabata': '七夕语音',
      'halloween': '万圣节语音',
      'christmas': '圣诞节语音',
      'endofyear': '年末语音',
    };
    for (final entry in holidays.entries) {
      if (lower.contains(entry.key)) {
        return _GreetGroupInfo(
          key: 'holiday:${entry.key}:$year',
          title: '${entry.value}$suffix',
        );
      }
    }
    if (lower.contains('birthday') || lower.contains('anniversary')) {
      final type = lower.contains('birthday') ? 'birthday' : 'anniversary';
      final title = lower.contains('birthday') ? '生日语音' : '纪念日语音';
      return _GreetGroupInfo(
        key: 'celebrate:$type:$characterId:$year',
        title: '${characterLabel(characterId)}·$title$suffix',
      );
    }
    final token = lower
        .split(RegExp(r'[_\-\s]+'))
        .firstWhere((item) => item.isNotEmpty, orElse: () => 'system');
    return _GreetGroupInfo(
      key: 'other:$token:$year',
      title: year > 0 ? '系统语音$suffix' : '系统语音',
    );
  }

  static String _cardStoryTitle(Map<String, dynamic> card, int characterId) {
    final cardId = '${card['id'] ?? ''}'.trim();
    final rarity = switch ('${card['cardRarityType'] ?? ''}') {
      'rarity_1' => '★ 1',
      'rarity_2' => '★ 2',
      'rarity_3' => '★ 3',
      'rarity_4' => '★ 4',
      'rarity_birthday' => '生日卡',
      final value => value.replaceFirst('rarity_', ''),
    };
    final prefix = '${card['prefix'] ?? ''}'.trim();
    return [
      characterLabel(characterId),
      if (cardId.isNotEmpty) '# $cardId',
      if (rarity.isNotEmpty && prefix.isNotEmpty) '$rarity - $prefix',
      if (rarity.isNotEmpty && prefix.isEmpty) rarity,
      if (rarity.isEmpty && prefix.isNotEmpty) prefix,
    ].join(' · ');
  }

  static String _episodeTitle(Map<String, dynamic> episode, String fallback) {
    final title = '${episode['title'] ?? fallback}'.trim();
    final episodeNo = _intValue(episode['episodeNo']);
    return episodeNo > 0 ? '第 $episodeNo 话 · $title' : title;
  }

  static List<StoryChapter> _cardChapters({
    required Map<String, dynamic> card,
    required String prefix,
    required StoryDataSource source,
    List<Map<String, dynamic>>? episodes,
  }) {
    final cardId = '${card['id'] ?? ''}';
    final characterId = _canonicalCharacterId(_intValue(card['characterId']));
    final assetName = '${card['assetbundleName'] ?? ''}';
    if (cardId.isEmpty || characterId <= 0 || assetName.isEmpty) return [];
    final character = _characterNames[characterId] ?? 'character$characterId';
    if (episodes != null && episodes.isNotEmpty) {
      final sortedEpisodes = List<Map<String, dynamic>>.from(episodes)
        ..sort((a, b) => _intValue(a['seq']).compareTo(_intValue(b['seq'])));
      return [
        for (final episode in sortedEpisodes)
          () {
            final scenarioId = '${episode['scenarioId'] ?? ''}'.trim();
            final episodeAsset = '${episode['assetbundleName'] ?? assetName}'
                .trim();
            if (scenarioId.isEmpty || episodeAsset.isEmpty) {
              return null;
            }
            return StoryChapter(
              id: '$prefix:$cardId:$scenarioId',
              title: '${episode['title'] ?? '$character $scenarioId'}',
              assetName: episodeAsset,
              url: source.memberStoryUrl(episodeAsset, scenarioId),
              fileName: _storyFileName(
                prefix: prefix,
                source: source,
                assetName: '$assetName-$cardId-$episodeAsset',
                scenarioId: scenarioId,
              ),
              scenarioId: scenarioId,
              characterIds: [characterId],
              rarity: '${card['cardRarityType'] ?? ''}',
            );
          }(),
      ].whereType<StoryChapter>().toList();
    }
    return const <StoryChapter>[];
  }

  static String _storyFileName({
    required String prefix,
    required StoryDataSource source,
    required String assetName,
    required String scenarioId,
  }) {
    String clean(String value) => value
        .replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    return '${clean(prefix)}_${clean(source.cacheKey)}_${clean(assetName)}_${clean(scenarioId)}.json';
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

  static bool _boolValue(dynamic value) =>
      value == true ||
      value == 1 ||
      '$value'.trim().toLowerCase() == 'true' ||
      '$value'.trim() == '1';

  static int _numericId(String value) {
    final match = RegExp(r':(\d+)').firstMatch(value);
    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }

  static int _canonicalCharacterId(int id) => id >= 27 && id <= 31 ? 21 : id;

  static String characterLabel(int id) =>
      _characterDisplayNames[_canonicalCharacterId(id)] ?? '角色$id';

  static const _unitNames = <String, String>{
    'light_sound': 'Leo/need',
    'idol': 'MORE MORE JUMP！',
    'street': 'Vivid BAD SQUAD',
    'theme_park': 'ワンダーランズ×ショウタイム',
    'school_refusal': '25时、ナイトコードで。',
    'piapro': 'VIRTUAL SINGER',
  };

  static const _characterNames = <int, String>{
    1: 'ichika',
    2: 'saki',
    3: 'honami',
    4: 'shiho',
    5: 'minori',
    6: 'haruka',
    7: 'airi',
    8: 'shizuku',
    9: 'kohane',
    10: 'an',
    11: 'akito',
    12: 'touya',
    13: 'tsukasa',
    14: 'emu',
    15: 'nene',
    16: 'rui',
    17: 'kanade',
    18: 'mafuyu',
    19: 'ena',
    20: 'mizuki',
    21: 'miku',
    22: 'rin',
    23: 'len',
    24: 'luka',
    25: 'meiko',
    26: 'kaito',
  };

  static const _characterDisplayNames = <int, String>{
    1: '星乃一歌',
    2: '天马咲希',
    3: '望月穗波',
    4: '日野森志步',
    5: '花里实乃理',
    6: '桐谷遥',
    7: '桃井爱莉',
    8: '日野森雫',
    9: '小豆泽心羽',
    10: '白石杏',
    11: '东云彰人',
    12: '青柳冬弥',
    13: '天马司',
    14: '凤笑梦',
    15: '草薙宁宁',
    16: '神代类',
    17: '宵崎奏',
    18: '朝比奈真冬',
    19: '东云绘名',
    20: '晓山瑞希',
    21: '初音未来',
    22: '镜音铃',
    23: '镜音连',
    24: '巡音流歌',
    25: 'MEIKO',
    26: 'KAITO',
  };
}

String _safeProjectId(String value) {
  final candidate = value.trim();
  if (RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(candidate)) {
    return candidate;
  }
  return 'project-${DateTime.now().microsecondsSinceEpoch}';
}

class ProjectSnapshot {
  ProjectSnapshot({
    required String id,
    required this.name,
    required this.script,
    required this.updatedAt,
    this.scrollOffset = 0,
  }) : id = _safeProjectId(id);

  final String id;
  final String name;
  final ScriptDocument script;
  final DateTime updatedAt;
  final double scrollOffset;

  factory ProjectSnapshot.create(ScriptDocument script) => ProjectSnapshot(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    name: _projectName(script.name),
    script: script,
    updatedAt: DateTime.now(),
  );

  ProjectSnapshot withScript(
    ScriptDocument nextScript, {
    double? scrollOffset,
  }) => ProjectSnapshot(
    id: id,
    name: name,
    script: nextScript,
    updatedAt: DateTime.now(),
    scrollOffset: scrollOffset ?? this.scrollOffset,
  );

  ProjectSnapshot withScrollOffset(double offset) => ProjectSnapshot(
    id: id,
    name: name,
    script: script,
    updatedAt: DateTime.now(),
    scrollOffset: offset < 0 ? 0 : offset,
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

class ImportedTranslation {
  const ImportedTranslation({required this.speaker, required this.text});

  final String speaker;
  final String text;
}

class TranslationImportReport {
  const TranslationImportReport({
    required this.asReference,
    required this.sourceCount,
    required this.importedCount,
    required this.matchedCount,
    required this.typeMismatchCount,
    required this.missingCount,
    required this.extraCount,
  });

  final bool asReference;
  final int sourceCount;
  final int importedCount;
  final int matchedCount;
  final int typeMismatchCount;
  final int missingCount;
  final int extraCount;

  bool get hasIssues =>
      typeMismatchCount > 0 || missingCount > 0 || extraCount > 0;

  String get summary {
    final kind = asReference ? '校对参考' : '译文';
    final details = <String>[
      '匹配 $matchedCount',
      if (typeMismatchCount > 0) '类型不一致 $typeMismatchCount',
      if (missingCount > 0) '缺失 $missingCount',
      if (extraCount > 0) '多出 $extraCount',
    ];
    return '已加载$kind：原稿 $sourceCount 行，文件 $importedCount 行（${details.join('，')}）';
  }
}

class TranslationDocument {
  static List<String> _splitLines(String content) =>
      const LineSplitter().convert(content);

  static String _withoutBom(String content) =>
      content.startsWith('\uFEFF') ? content.substring(1) : content;

  static final _v2Tag = RegExp(
    r'^[ \t]*@(?:version\b|scenario:|dialog:|banner:|marker:)',
    multiLine: true,
  );

  static bool _looksLikeV2(String content) =>
      _v2Tag.hasMatch(_withoutBom(content));

  static final _entryTag = RegExp(
    r'^@(dialog|banner|marker):([0-9]+)(?:\[(.*)\])?$',
  );
  static final _protectedPrefix = RegExp(r'^[@#\\]');

  static String _normalizeBody(Iterable<String> rawLines) {
    final lines = rawLines.map((line) => line.trim()).toList();
    final start = lines.indexWhere((line) => line.isNotEmpty);
    if (start < 0) return '';
    final end = lines.lastIndexWhere((line) => line.isNotEmpty);
    return lines.sublist(start, end + 1).join('\n');
  }

  static TranslationImportReport _applyV2(
    ScriptDocument script,
    String content,
    bool asReference,
    void Function()? beforeApply,
  ) {
    final unavailable = script.translationV2UnavailableReason;
    if (unavailable != null) throw FormatException(unavailable);

    final source = {
      for (final line in script.lines) line.translationKey!: line,
    };
    final entries = <String, ImportedTranslation>{};
    final body = <String>[];
    var version = false;
    var scenario = false;
    String? key;
    var speaker = '';

    void finishEntry() {
      final current = key;
      if (current == null) return;
      entries[current] = ImportedTranslation(
        speaker: speaker,
        text: _normalizeBody(body),
      );
      body.clear();
    }

    final lines = _splitLines(_withoutBom(content));
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i];
      Never fail(String message) =>
          throw FormatException('TXT v2 第 ${i + 1} 行：$message');

      if (raw.startsWith('#')) continue;
      if (!raw.startsWith('@')) {
        if (key == null) {
          if (raw.trim().isNotEmpty) fail('正文前缺少条目标记');
        } else {
          final line = raw.trim();
          body.add(
            line.startsWith(r'\') &&
                    _protectedPrefix.hasMatch(line.substring(1))
                ? line.substring(1)
                : line,
          );
        }
        continue;
      }
      final tag = raw.replaceFirst(RegExp(r'[ \t]+$'), '');
      if (!version) {
        if (tag != '@version:2') fail('第一条有效行必须是 @version:2');
        version = true;
        continue;
      }
      if (tag.startsWith('@scenario:')) {
        if (scenario) fail('@scenario 重复或位置不合法');
        if (tag.substring(10) != script.scenarioId) {
          fail('剧本标识不匹配，当前剧本为 ${script.scenarioId}');
        }
        scenario = true;
        continue;
      }
      if (!scenario) fail('缺少 @scenario');
      final match = _entryTag.firstMatch(tag);
      if (match == null) fail('未知标签或条目标记格式错误');
      final type = match.group(1)!;
      final number = int.tryParse(match.group(2)!);
      final name = match.group(3);
      if (number == null ||
          number <= 0 ||
          (type == 'dialog') != (name != null)) {
        fail('条目编号或说话人格式错误');
      }
      finishEntry();
      key = '$type:$number';
      if (entries.containsKey(key)) fail('重复条目 @$key');
      if (!source.containsKey(key)) fail('条目 @$key 的类型或编号与原剧本不匹配');
      speaker = name ?? '';
    }
    finishEntry();
    if (!scenario) throw const FormatException('TXT v2 缺少版本或剧本标识');
    final missing = source.keys
        .where((key) => !entries.containsKey(key))
        .firstOrNull;
    if (missing != null) throw FormatException('TXT v2 缺少条目 @$missing');

    beforeApply?.call();
    for (final item in entries.entries) {
      final line = source[item.key]!;
      final value = item.value;
      if (asReference) {
        line.reference = value.text;
        line.referenceSpeaker = value.speaker;
        line.referenceMismatch = false;
      } else {
        line.translation = value.text;
        line.speakerTranslation = value.speaker;
        line.explicitEmptySpeaker = line.isDialogue && value.speaker.isEmpty;
        line.translationMismatch = false;
      }
      line.mismatch = line.translationMismatch || line.referenceMismatch;
      line.proofread =
          !line.mismatch &&
          line.reference.isNotEmpty &&
          line.reference == line.translation &&
          !line.hasReferenceSpeakerDifference;
    }
    (asReference ? script.referenceExtras : script.translationExtras).clear();
    return TranslationImportReport(
      asReference: asReference,
      sourceCount: source.length,
      importedCount: entries.length,
      matchedCount: entries.length,
      typeMismatchCount: 0,
      missingCount: 0,
      extraCount: 0,
    );
  }

  static String exportV2(ScriptDocument script) {
    final unavailable = script.translationV2UnavailableReason;
    if (unavailable != null) throw FormatException(unavailable);
    final output = StringBuffer('@version:2\n@scenario:${script.scenarioId}\n');
    for (final line in script.lines) {
      final key = line.translationKey!.split(':');
      final number = key.last.padLeft(3, '0');
      final name = line.explicitEmptySpeaker ? '' : line.effectiveSpeaker;
      if (line.isDialogue && name.contains(RegExp(r'[\r\n]'))) {
        throw FormatException('对话 $number 的说话人包含换行');
      }
      final speaker = line.isDialogue ? '[$name]' : '';
      output.write('\n@${key.first}:$number$speaker\n');
      final text = _normalizeBody(_splitLines(line.translation));
      if (text.isEmpty) continue;
      for (final part in text.split('\n')) {
        if (_protectedPrefix.hasMatch(part)) output.write(r'\');
        output.writeln(part);
      }
    }
    return output.toString();
  }

  static List<ImportedTranslation> parse(String content) {
    final result = <ImportedTranslation>[];
    final normalizedContent = content.replaceFirst('\uFEFF', '');
    for (var rawLine in const LineSplitter().convert(normalizedContent)) {
      rawLine = rawLine.trimRight();
      if (rawLine.trim().isEmpty || rawLine.trimLeft().startsWith('#')) {
        continue;
      }

      final normalized = rawLine.replaceFirst(':', '：');
      final separator = normalized.indexOf('：');
      final hasSpeaker = separator > 0;
      final speaker = hasSpeaker
          ? normalized.substring(0, separator).trim()
          : '场景';
      final text = hasSpeaker
          ? normalized.substring(separator + 1)
          : normalized;
      result.add(
        ImportedTranslation(
          speaker: speaker,
          text: text.replaceAll(r'\N', '\n').trim(),
        ),
      );
    }
    return result;
  }

  static TranslationImportReport applyTo(
    ScriptDocument script,
    String content, {
    bool asReference = false,
    void Function()? beforeApply,
  }) {
    if (_looksLikeV2(content)) {
      return _applyV2(script, content, asReference, beforeApply);
    }
    final imported = parse(content);
    beforeApply?.call();
    var cursor = 0;
    var matchedCount = 0;
    var typeMismatchCount = 0;
    var missingCount = 0;
    final extras = <String>[];
    for (final line in script.lines) {
      if (asReference) {
        line.referenceMismatch = false;
      } else {
        line.translationMismatch = false;
      }
      line.mismatch = line.translationMismatch || line.referenceMismatch;
    }
    for (final line in script.lines) {
      if (cursor >= imported.length) {
        missingCount++;
        if (asReference) {
          line.reference = '';
          line.referenceSpeaker = '';
          line.referenceMismatch = true;
          line.proofread = false;
        } else {
          line.translation = '';
          line.speakerTranslation = '';
          line.translationMismatch = true;
          line.proofread = false;
        }
        line.mismatch = line.translationMismatch || line.referenceMismatch;
        continue;
      }

      final importedLine = imported[cursor++];
      final kindMatches = line.isDialogue
          ? importedLine.speaker != '场景'
          : importedLine.speaker == '场景';
      if (kindMatches) {
        matchedCount++;
      } else {
        typeMismatchCount++;
      }
      if (asReference) {
        line.reference = importedLine.text;
        line.referenceSpeaker = line.isDialogue ? importedLine.speaker : '';
        line.referenceMismatch = !kindMatches;
        line.mismatch = line.translationMismatch || line.referenceMismatch;
        line.proofread =
            !line.mismatch &&
            line.reference.isNotEmpty &&
            line.reference == line.translation &&
            !line.hasReferenceSpeakerDifference;
      } else {
        line.translation = importedLine.text;
        line.speakerTranslation = line.isDialogue ? importedLine.speaker : '';
        line.translationMismatch = !kindMatches;
        line.mismatch = line.translationMismatch || line.referenceMismatch;
        line.proofread =
            !line.mismatch &&
            line.reference.isNotEmpty &&
            line.reference == line.translation &&
            !line.hasReferenceSpeakerDifference;
      }
    }

    for (final extra in imported.skip(cursor)) {
      extras.add('${extra.speaker}：${extra.text}');
    }
    if (asReference) {
      script.referenceExtras
        ..clear()
        ..addAll(extras);
    } else {
      script.translationExtras
        ..clear()
        ..addAll(extras);
    }
    return TranslationImportReport(
      asReference: asReference,
      sourceCount: script.lines.length,
      importedCount: imported.length,
      matchedCount: matchedCount,
      typeMismatchCount: typeMismatchCount,
      missingCount: missingCount,
      extraCount: extras.length,
    );
  }

  static void adoptReference(StoryLine line) {
    if (line.reference.isEmpty) return;
    line.translation = line.reference;
    line.speakerTranslation = line.referenceSpeaker;
    line.proofread = !line.mismatch && !line.hasReferenceSpeakerDifference;
  }

  static String export(
    ScriptDocument script, {
    bool saveLineBreakMarkers = true,
  }) {
    final buffer = StringBuffer();
    for (final line in script.lines) {
      final text = saveLineBreakMarkers
          ? line.translation.replaceAll('\n', r'\N').trimRight()
          : line.isDialogue
          ? line.translation.replaceAll('\n', '').trimRight()
          : line.translation.trimRight();
      if (line.isDialogue) {
        buffer.writeln('${line.effectiveSpeaker}：$text');
      } else {
        buffer.writeln(text);
      }
    }
    return buffer.toString().trimRight();
  }
}

class LineCheck {
  const LineCheck(this.messages);

  final List<String> messages;

  bool get isValid => messages.isEmpty;
}

LineCheck validateLine(StoryLine line) {
  final messages = <String>[];
  const normalEnd = '、，。？！~♪☆.—…';
  const unusualEnd = '）」』”';
  if (line.isDialogue && line.translation.trim().isEmpty) {
    messages.add('译文为空');
  }
  final parts = line.translationParts;
  if (parts.length > StoryLine.maxTranslationLines) {
    messages.add('译文超过 ${StoryLine.maxTranslationLines} 行');
  }
  if (StoryLine.textLineCount(line.reference) > StoryLine.maxTranslationLines) {
    messages.add('校对参考超过 ${StoryLine.maxTranslationLines} 行');
  }
  for (var index = 0; index < parts.length; index++) {
    final text = parts[index].trim();
    if (text.isEmpty) {
      if (line.isDialogue && !line.isUntranslated) {
        messages.add('第 ${index + 1} 行为空');
      }
      continue;
    }
    if (!line.isDialogue) continue;
    if (text.contains('...')) {
      messages.add('第 ${index + 1} 行建议使用中文省略号“……”');
    }
    if (text.contains('(') || text.contains(')')) {
      messages.add('第 ${index + 1} 行建议使用全角括号“（）”');
    }
    if (text.contains('?') || text.contains('!') || text.contains(',')) {
      messages.add('第 ${index + 1} 行建议使用中文标点');
    }
    if (text.contains('欸')) {
      messages.add('第 ${index + 1} 行建议将“欸”改为“诶”');
    }
    final last = text.substring(text.length - 1);
    if (!normalEnd.contains(last) && !unusualEnd.contains(last)) {
      messages.add('第 ${index + 1} 行句尾缺少标点');
    }
    if (unusualEnd.contains(last) &&
        text.length > 1 &&
        !normalEnd.contains(text[text.length - 2])) {
      messages.add('第 ${index + 1} 行括号/引号前缺少标点');
    }
    if (text.contains('，。') || text.contains('。,')) {
      messages.add('第 ${index + 1} 行标点重复');
    }
    if (text.replaceAll('…', '').length > 30) {
      messages.add('第 ${index + 1} 行超过 30 字');
    }
    if (text.contains('—') && !text.contains('——')) {
      messages.add('第 ${index + 1} 行破折号建议使用“——”');
    }
  }
  return LineCheck(messages);
}
