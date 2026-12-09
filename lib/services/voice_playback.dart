part of '../services.dart';

class VoiceAssetService {
  static const voiceBaseUrl =
      'https://storage.sekai.best/sekai-jp-assets/sound/scenario/voice';

  static String urlFor(
    String voiceId, {
    String scenarioId = '',
    StoryDataSource? source,
  }) {
    final clean = voiceId.trim();
    if (clean.isEmpty) throw const FormatException('语音 ID 为空');
    if (clean.startsWith('systemvoice:')) {
      final parts = clean.split(':');
      if (parts.length != 4 || parts.skip(1).any((part) => part.isEmpty)) {
        throw const FormatException('系统语音 ID 格式无效');
      }
      final origin =
          source ??
          StoryDataSource.presets
              .where((item) => item.cacheKey == parts[1])
              .firstOrNull ??
          StoryDataSource.sekaiBest;
      return origin.systemVoiceUrl(
        Uri.encodeComponent(parts[2]),
        Uri.encodeComponent(parts[3]),
      );
    }
    final root = (source ?? StoryDataSource.sekaiBest).storageBaseUrl;
    final asset = Uri.encodeComponent(
      clean.endsWith('.mp3') ? clean : '$clean.mp3',
    );
    if (clean.startsWith('partvoice_')) {
      final parts = clean.replaceFirst(RegExp(r'\.mp3$'), '').split('_');
      final character = switch (parts.elementAtOrNull(2)) {
        '021' => '21miku',
        '022' => '22rin',
        '023' => '23len',
        '024' => '24luka',
        '025' => '25meiko',
        '026' => '26kaito',
        _ => throw const FormatException('无法识别短语音角色'),
      };
      final group = switch (character == '21miku'
          ? parts.skip(3).join('_')
          : '') {
        '' || 'piapro' => 'piapro',
        'band' || 'light_sound' => 'light_sound',
        'idol' => 'idol',
        'street' => 'street',
        'wonder' || 'theme_park' => 'theme_park',
        'night' || 'school_refusal' => 'school_refusal',
        _ => throw const FormatException('无法识别短语音组合'),
      };
      return '${root}sound/scenario/part_voice/${character}_$group/$asset';
    }
    final scenario = scenarioId.trim();
    final folder = scenario.isEmpty ? '' : '${Uri.encodeComponent(scenario)}/';
    return '${root}sound/scenario/voice/$folder$asset';
  }
}

enum VoicePreviewPhase { loading, playing, paused, failed }

typedef VoicePreview = ({String id, VoicePreviewPhase phase, String? error});

class VoicePlaybackService {
  static final state = ValueNotifier<VoicePreview?>(null);
  static AudioPlayer? _backend;
  static AudioPlayer get _player {
    final existing = _backend;
    if (existing != null) return existing;
    final audio = AudioPlayer();
    _backend = audio;
    audio.playerStateStream.listen((event) {
      if (event.processingState == ProcessingState.completed &&
          state.value?.phase == VoicePreviewPhase.playing) {
        unawaited(stop());
      }
    });
    return audio;
  }

  static Stream<Duration>? get position => _backend?.positionStream;
  static Duration? get duration => _backend?.duration;
  static MediaLease? _lease;
  static int _revision = 0;
  static Future<void> _playerQueue = Future.value();
  static int _prefetchRevision = 0;
  static Future<void> _prefetchQueue = Future.value();

  static Future<void> prefetchScript(ScriptDocument script) {
    final revision = ++_prefetchRevision;
    final ids = {
      for (final line in script.lines)
        for (final id in line.voiceIds)
          if (id.trim().isNotEmpty) id.trim(),
    };
    if (ids.isEmpty) return _prefetchQueue;
    _prefetchQueue = _prefetchQueue.then((_) async {
      var consecutiveFailures = 0;
      for (final id in ids) {
        if (revision != _prefetchRevision) return;
        var cached = false;
        try {
          await for (final uri in _voiceUrls(
            id,
            script.scenarioId,
            script.name,
          )) {
            if (revision != _prefetchRevision) return;
            try {
              if (!await MediaStore.cache.contains(uri, extension: 'mp3')) {
                if (revision != _prefetchRevision) return;
                final lease = await MediaStore._load(uri, 'mp3');
                await lease.close();
              }
              cached = true;
              break;
            } catch (_) {
              // Try the next source, just as on-demand playback does.
            }
          }
        } catch (_) {
          // Prefetch is optional and must not interfere with editing offline.
        }
        consecutiveFailures = cached ? 0 : consecutiveFailures + 1;
        if (consecutiveFailures >= 3) return;
      }
    });
    return _prefetchQueue;
  }

  static Future<void> cancelPrefetch() {
    _prefetchRevision++;
    return _prefetchQueue;
  }

  static Future<void> _withPlayer(Future<void> Function() action) {
    final operation = _playerQueue.then((_) => action());
    _playerQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  static void _set(String id, VoicePreviewPhase phase, [String? error]) =>
      state.value = (id: id, phase: phase, error: error);

  static Future<void> toggle(
    String voiceId, {
    required String scenarioId,
    required String scriptName,
    double volume = 1,
  }) async {
    final id = '$scenarioId\n$voiceId';
    final current = state.value;
    if (current?.id == id) {
      if (current?.phase == VoicePreviewPhase.loading) {
        await stop();
        return;
      }
      if (current?.phase == VoicePreviewPhase.playing ||
          current?.phase == VoicePreviewPhase.paused) {
        await toggleCurrent();
        return;
      }
    }

    final revision = ++_revision;
    _set(id, VoicePreviewPhase.loading);
    try {
      await _withPlayer(_releasePlayer);
      final failures = <String>[];
      await for (final url in _voiceUrls(voiceId, scenarioId, scriptName)) {
        if (_revision != revision) return;
        MediaLease? lease;
        try {
          try {
            lease = await MediaStore._load(url, 'mp3');
          } on HandshakeException catch (error) {
            if (!error.message.contains(
              'Connection terminated during handshake',
            )) {
              rethrow;
            }
            if (_revision != revision) return;
            lease = await MediaStore._load(url, 'mp3');
          }
          final loaded = lease;
          await _withPlayer(() async {
            if (revision != _revision) {
              await loaded.close();
              return;
            }
            await _player.setFilePath(loaded.file.path);
            await _player.setVolume(volume);
            if (revision != _revision) {
              await _backend?.stop();
              await loaded.close();
              return;
            }
            _lease = loaded;
            _set(id, VoicePreviewPhase.playing);
            _play(id, revision);
          });
          return;
        } catch (error) {
          await lease?.close(discard: true);
          if (_revision != revision) return;
          final reason = switch (error) {
            HandshakeException() => '无法建立安全连接（TLS 握手失败）',
            SocketException() => '无法连接到服务器',
            TimeoutException() => '连接或读取超时',
            _ => '$error',
          };
          failures.add('${url.host}：$reason');
        }
      }
      if (_revision == revision) {
        _set(
          id,
          VoicePreviewPhase.failed,
          failures.isEmpty ? '没有可用的语音资源地址' : failures.join('\n'),
        );
      }
    } catch (error) {
      if (revision == _revision) _set(id, VoicePreviewPhase.failed, '$error');
    }
  }

  static Stream<Uri> _voiceUrls(
    String voiceId,
    String scenarioId,
    String scriptName,
  ) async* {
    final systemKey = voiceId.startsWith('systemvoice:')
        ? voiceId.split(':').elementAtOrNull(1)
        : null;
    final selected =
        await SettingsService.loadDataSourceName() ?? StoryDataSource.automatic;
    final automatic = selected == StoryDataSource.automatic;
    final cached = await DownloadSourceService.cached();
    final known = automatic || systemKey != null
        ? cached
        : cached.where((source) => source.name == selected);
    bool matchesOrigin(StoryDataSource source) =>
        source.cacheKey == systemKey ||
        scriptName.contains('_${source.cacheKey}_');
    Uri uri(StoryDataSource source) => Uri.parse(
      VoiceAssetService.urlFor(voiceId, scenarioId: scenarioId, source: source),
    );

    final yielded = <Uri>{};
    final quick = [...known.where(matchesOrigin), ...known].map(uri).toSet();
    for (final url in quick) {
      if (await MediaStore.cache.contains(url, extension: 'mp3') &&
          yielded.add(url)) {
        yield url;
      }
    }

    final sources = systemKey == null
        ? await DownloadSourceService.ordered()
        : await DownloadSourceService.available();
    for (final source in [...sources.where(matchesOrigin), ...sources]) {
      final url = uri(source);
      if (yielded.add(url)) yield url;
    }
  }

  static Future<void> toggleCurrent() async {
    final current = state.value;
    if (current == null) return;
    final revision = _revision;
    try {
      await _withPlayer(() async {
        if (revision != _revision) return;
        if (state.value?.phase == VoicePreviewPhase.playing) {
          await _player.pause();
          if (revision == _revision) _set(current.id, VoicePreviewPhase.paused);
        } else if (state.value?.phase == VoicePreviewPhase.paused) {
          _set(current.id, VoicePreviewPhase.playing);
          _play(current.id, revision);
        }
      });
    } catch (error) {
      if (revision == _revision) {
        _set(current.id, VoicePreviewPhase.failed, '$error');
      }
    }
  }

  static void _play(String id, int revision) {
    unawaited(
      _player.play().catchError((Object error) async {
        if (revision != _revision) return;
        _set(id, VoicePreviewPhase.failed, '$error');
        await _withPlayer(() => _releasePlayer(discard: true));
      }),
    );
  }

  static Future<void> _releasePlayer({bool discard = false}) async {
    final lease = _lease;
    _lease = null;
    try {
      await _backend?.stop();
    } finally {
      await lease?.close(discard: discard);
    }
  }

  static Future<void> stop() {
    ++_revision;
    state.value = null;
    return _withPlayer(_releasePlayer);
  }
}
