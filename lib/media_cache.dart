import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

class MediaCache {
  MediaCache({required this.directory, required this.limitBytes});

  final Future<Directory> Function() directory;
  final Future<int> Function() limitBytes;
  final _leases = <String, int>{};
  final _downloads = <String, Future<File>>{};
  Future<void> _diskQueue = Future.value();

  Future<bool> contains(Uri uri, {required String extension}) async {
    final file = await _fileFor(uri, extension);
    return await file.exists() && await file.length() > 0;
  }

  Future<File> _fileFor(Uri uri, String extension) async {
    if (extension != 'mp3' && extension != 'img') {
      throw ArgumentError.value(extension, 'extension');
    }
    final key = '${sha256.convert(utf8.encode(uri.toString()))}.$extension';
    final root = await directory();
    return File('${root.path}/$key');
  }

  Future<T> _onDisk<T>(Future<T> Function() action) {
    final result = _diskQueue.then((_) => action());
    _diskQueue = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  Future<MediaLease> acquire(
    Uri uri, {
    required String extension,
    required Future<List<int>> Function() fetch,
  }) async {
    final file = await _fileFor(uri, extension);
    final key = file.uri.pathSegments.last;
    _leases.update(key, (count) => count + 1, ifAbsent: () => 1);
    try {
      final existing = await _onDisk(() async {
        if (!await file.exists() || await file.length() == 0) return false;
        await file.setLastModified(DateTime.now());
        return true;
      });
      if (!existing) {
        await _downloads.putIfAbsent(key, () async {
          try {
            final bytes = await fetch();
            if (bytes.isEmpty) throw const FormatException('媒体资源为空');
            return await _onDisk(() async {
              await file.parent.create(recursive: true);
              final temporary = File('${file.path}.part');
              try {
                await temporary.writeAsBytes(bytes, flush: true);
                return await temporary.rename(file.path);
              } finally {
                if (await temporary.exists()) await temporary.delete();
              }
            });
          } finally {
            _downloads.remove(key);
          }
        });
      }
      await trim();
      return MediaLease(
        file,
        (discard) => _release(key, file, discard: discard),
      );
    } catch (_) {
      await _release(key, file);
      rethrow;
    }
  }

  Future<void> _release(String key, File file, {bool discard = false}) async {
    final count = _leases[key] ?? 0;
    if (count <= 1) {
      _leases.remove(key);
      if (discard) {
        await _onDisk(() async {
          if (_leases.containsKey(key)) return;
          try {
            await file.delete();
          } on FileSystemException {
            // Another caller may already have removed the failed resource.
          }
        });
      }
    } else {
      _leases[key] = count - 1;
    }
    await trim();
  }

  Future<int> sizeBytes() async =>
      (await _entries()).fold<int>(0, (total, item) => total + item.stat.size);

  Future<List<({File file, String key, FileStat stat})>> _entries() async {
    final root = await directory();
    final result = <({File file, String key, FileStat stat})>[];
    if (!await root.exists()) return result;
    await for (final entry in root.list(followLinks: false)) {
      if (entry is! File) continue;
      final key = entry.uri.pathSegments.last;
      if (!RegExp(r'^[0-9a-f]{64}\.(mp3|img)(\.part)?$').hasMatch(key)) {
        continue;
      }
      final stat = await entry.stat();
      if (stat.type == FileSystemEntityType.file) {
        result.add((file: entry, key: key, stat: stat));
      }
    }
    return result;
  }

  Future<void> trim({bool clear = false}) => _onDisk(() async {
    final limit = clear ? 0 : await limitBytes();
    final entries = await _entries();
    entries.sort((a, b) => a.stat.modified.compareTo(b.stat.modified));
    var total = entries.fold(0, (sum, entry) => sum + entry.stat.size);
    for (final entry in entries) {
      final partial = entry.key.endsWith('.part');
      if (!partial && total <= limit && !clear) continue;
      if (_leases.containsKey(entry.key)) continue;
      try {
        await entry.file.delete();
        total -= entry.stat.size;
      } on FileSystemException {
        // An OS file handle can briefly retain an entry after playback stops.
      }
    }
  });
}

class MediaLease {
  MediaLease(this.file, this._release);

  final File file;
  final Future<void> Function(bool discard) _release;
  bool _closed = false;

  Future<void> close({bool discard = false}) async {
    if (_closed) return;
    _closed = true;
    await _release(discard);
  }
}
