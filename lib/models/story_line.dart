part of '../models.dart';

enum StoryLineKind { dialogue, scene }

enum TranslationBodyState {
  untranslated(SourceText.storyLine1),
  intentionallyEmpty(SourceText.storyLine2),
  original(SourceText.storyLine3),
  translated(SourceText.storyLine4);

  const TranslationBodyState(this._label);

  final String _label;
  String get label => localizeLabel(_label);
}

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
    this._translation = '',
    this._bodyState,
    this._speakerTranslation = '',
    this.explicitEmptySpeaker = false,
    this.reference = '',
    this.hasEmptyReference = false,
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

  String get editorWorkspaceKey =>
      translationKey ??
      jsonEncode([sourceIndex, kind.name, speaker, sourceText]);

  String _translation;
  TranslationBodyState? _bodyState;

  String get translation => _translation;
  set translation(String value) {
    _translation = value;
    _bodyState = null;
  }

  TranslationBodyState get bodyState =>
      _bodyState ??
      (translation.trim().isEmpty
          ? TranslationBodyState.untranslated
          : TranslationBodyState.translated);

  void setBodyState(TranslationBodyState state) {
    if (state == TranslationBodyState.translated) return;
    _translation = state == TranslationBodyState.original ? sourceText : '';
    _bodyState = state;
    proofread = false;
  }

  String get exportBody => isUntranslated ? sourceText : translation;

  bool hasEmptyReference;
  bool get hasReferenceBody => hasEmptyReference || reference.isNotEmpty;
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

  bool get isUntranslated => bodyState == TranslationBodyState.untranslated;

  // Imported scripts and saved projects can use a placeholder for a blank name.
  bool get isNarration =>
      isDialogue &&
      (speaker.trim().isEmpty ||
          (speaker == '未知角色' &&
              windowDisplayName.split('_').first.trim().isEmpty));

  String get label => switch (kind) {
    StoryLineKind.dialogue => isNarration ? UiText.storyLine5 : speaker,
    StoryLineKind.scene => UiText.scriptDocument4,
  };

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

  int get translationLineLimit => isDialogue ? maxTranslationLines : 1;
  static final _lineBreak = RegExp(r'\r\n|[\r\n]');

  static int textLineCount(String text) =>
      _lineBreak.allMatches(text).length + 1;

  List<String> get translationParts => translation.split(_lineBreak);

  bool get hasReferenceDifference =>
      (hasReferenceBody &&
          (reference != translation ||
              (hasEmptyReference && isUntranslated))) ||
      hasReferenceSpeakerDifference;

  bool get needsReview => mismatch || hasReferenceDifference;

  bool get isReviewCandidate =>
      needsReview || hasReferenceBody || referenceSpeaker.isNotEmpty;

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
    'bodyState': bodyState.name,
    'speakerTranslation': speakerTranslation,
    'explicitEmptySpeaker': explicitEmptySpeaker,
    'reference': reference,
    'hasEmptyReference': hasEmptyReference,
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
    bodyState: TranslationBodyState.values
        .where((state) => state.name == json['bodyState'])
        .firstOrNull,
    speakerTranslation: '${json['speakerTranslation'] ?? ''}',
    explicitEmptySpeaker: json['explicitEmptySpeaker'] == true,
    reference: '${json['reference'] ?? ''}',
    hasEmptyReference: json['hasEmptyReference'] == true,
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
