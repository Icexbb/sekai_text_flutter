part of '../services.dart';

class CharacterDirectoryService {
  static Future<CharacterDirectory> load({bool refresh = false}) async {
    Object? lastError;
    for (final source in await DownloadSourceService.ordered()) {
      try {
        return await _load(source, refresh: refresh);
      } catch (error) {
        lastError = error;
      }
    }
    throw lastError ?? const FormatException(UiText.characters1);
  }

  static Future<CharacterDirectory> _load(
    StoryDataSource source, {
    required bool refresh,
  }) async {
    final gameCharacters = await CatalogService.loadRaw(
      name: 'gameCharacters.json',
      url: source.indexUrl('gameCharacters'),
      refresh: refresh,
      cacheKey: source.cacheKey,
    );
    final character2ds = await CatalogService.loadRaw(
      name: 'character2ds.json',
      url: source.indexUrl('character2ds'),
      refresh: refresh,
      cacheKey: source.cacheKey,
    );
    final gameDecoded = jsonDecode(gameCharacters);
    final character2dDecoded = jsonDecode(character2ds);
    if (gameDecoded is! List || character2dDecoded is! List) {
      throw const FormatException(UiText.characters2);
    }
    return CharacterDirectory.fromJson(
      gameCharacters: gameDecoded,
      character2ds: character2dDecoded,
    );
  }
}

class CharacterImageService {
  const CharacterImageService._();

  static const imageBaseUrl =
      'https://raw.githubusercontent.com/Sekai-World/sekai-viewer/dev/src/assets/chara_icons';

  static Uri? avatarUri(CharacterProfile profile) => avatarUriForId(profile.id);

  static Uri? avatarUriForId(int id) {
    if (id < 1 || id > 26) return null;
    return Uri.parse('$imageBaseUrl/chr_ts_$id.png');
  }
}
