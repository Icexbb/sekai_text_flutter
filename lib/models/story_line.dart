part of '../models.dart';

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

  int get translationLineLimit => isDialogue ? maxTranslationLines : 1;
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
