part of '../services.dart';

class MediaStore {
  static const mib = 1024 * 1024;
  static const defaultLimitMiB = 256;
  static const limitsMiB = [64, 128, 256, 512, 1024];
  static final cache = MediaCache(
    directory: () async {
      final directory = await StorageRoot.directory();
      return Directory('${directory.path}/media-cache');
    },
    limitBytes: () async => (await SettingsService.loadMediaLimitMiB()) * mib,
  );

  static Future<MediaLease> _load(Uri uri, String extension) => cache.acquire(
    uri,
    extension: extension,
    fetch: () => FileService._fetchBytes(uri.toString(), maxBytes: 24 * mib),
  );

  static Future<void> maintainCache() async {
    try {
      await cache.trim();
    } catch (_) {
      // Cache maintenance is optional when application storage is unavailable.
    }
  }

  static Future<({Uint8List bytes, bool saved})> cardImage(
    String bundle,
    bool trained,
    List<Uri> urls,
  ) async {
    final file = await FileService.artworkFile(bundle, trained);
    try {
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        if (_isImage(bytes)) return (bytes: bytes, saved: true);
      }
    } on FileSystemException {
      // If a saved image was moved, try the cache and then the network.
    }
    return (bytes: await image(urls), saved: false);
  }

  static Future<Uint8List> image(List<Uri> urls) async {
    Object? error;
    for (final url in urls.toSet()) {
      MediaLease? lease;
      try {
        lease = await _load(url, 'img');
        final bytes = await lease.file.readAsBytes();
        if (!_isImage(bytes)) throw const FormatException(UiText.mediaStore1);
        await lease.close();
        return bytes;
      } catch (failure) {
        error = failure;
        await lease?.close(discard: true);
      }
    }
    throw error ?? const FormatException(UiText.mediaStore2);
  }

  static bool _isImage(List<int> bytes) =>
      bytes.length >= 12 &&
      ((bytes[0] == 0x89 &&
              bytes[1] == 0x50 &&
              bytes[2] == 0x4e &&
              bytes[3] == 0x47) ||
          (bytes[0] == 0xff && bytes[1] == 0xd8) ||
          (bytes[0] == 0x52 &&
              bytes[1] == 0x49 &&
              bytes[8] == 0x57 &&
              bytes[9] == 0x45));
}
