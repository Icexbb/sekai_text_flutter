part of '../models.dart';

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
