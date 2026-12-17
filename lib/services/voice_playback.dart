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
    if (clean.isEmpty) throw FormatException(UiText.voicePlayback1);
    if (clean.startsWith('systemvoice:')) {
      final parts = clean.split(':');
      if (parts.length != 4 || parts.skip(1).any((part) => part.isEmpty)) {
        throw FormatException(UiText.voicePlayback2);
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
        _ => throw FormatException(UiText.voicePlayback3),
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
        _ => throw FormatException(UiText.voicePlayback4),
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

enum VoicePrefetchPhase {
  caching,
  paused,
  waitingForWifi,
  complete,
  incomplete,
}

typedef VoicePrefetch = ({
  ScriptDocument script,
  VoicePrefetchPhase phase,
  int cached,
  int total,
});

class VoicePlaybackService {
  static final state = ValueNotifier<VoicePreview?>(null);
  static final prefetchState = ValueNotifier<VoicePrefetch?>(null);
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
  static StreamSubscription<List<ConnectivityResult>>? _wifiWait;

  static Future<void> prefetchScript(ScriptDocument script, {int startAt = 0}) {
    final revision = ++_prefetchRevision;
    unawaited(_wifiWait?.cancel());
    _wifiWait = null;
    final start = startAt.clamp(0, script.lines.length);
    final ids = {
      for (final line in [
        ...script.lines.skip(start),
        ...script.lines.take(start),
      ])
        for (final id in line.voiceIds)
          if (id.trim().isNotEmpty) id.trim(),
    };
    if (ids.isEmpty) {
      prefetchState.value = null;
      return _prefetchQueue;
    }
    void report(VoicePrefetchPhase phase, int cached) {
      if (revision == _prefetchRevision) {
        prefetchState.value = (
          script: script,
          phase: phase,
          cached: cached,
          total: ids.length,
        );
      }
    }

    final previous = prefetchState.value;
    report(
      VoicePrefetchPhase.caching,
      identical(previous?.script, script) ? previous!.cached : 0,
    );
    _prefetchQueue = _prefetchQueue.then((_) async {
      if (revision != _prefetchRevision) return;
      final wifiOnly = await SettingsService.loadVoiceWifiOnly();
      final cachedUrls = <Uri>[];
      var consecutiveFailures = 0;
      var waitingForWifi = false;
      for (final id in ids) {
        if (revision != _prefetchRevision) return;
        final canDownload = !wifiOnly || await _onWifi();
        if (revision != _prefetchRevision) return;
        var cached = false;
        try {
          await for (final uri in _voiceUrls(
            id,
            script.scenarioId,
            script.name,
            cacheOnly: !canDownload,
          )) {
            if (revision != _prefetchRevision) return;
            try {
              if (!await MediaStore.cache.contains(uri, extension: 'mp3')) {
                if (revision != _prefetchRevision) return;
                if (!canDownload || (wifiOnly && !await _onWifi())) break;
                if (revision != _prefetchRevision) return;
                final lease = await MediaStore._load(uri, 'mp3');
                await lease.close();
              }
              cachedUrls.add(uri);
              cached = true;
              report(VoicePrefetchPhase.caching, cachedUrls.length);
              break;
            } catch (_) {
              // Try the next source, just as on-demand playback does.
            }
          }
        } catch (_) {
          // Prefetch is optional and must not interfere with editing offline.
        }
        if (canDownload) {
          consecutiveFailures = cached ? 0 : consecutiveFailures + 1;
          if (consecutiveFailures >= 3) break;
        } else if (!cached) {
          waitingForWifi = true;
        }
      }
      // Capacity eviction may remove earlier files while a long script loads.
      var available = 0;
      for (final uri in cachedUrls) {
        if (revision != _prefetchRevision) return;
        try {
          if (await MediaStore.cache.contains(uri, extension: 'mp3')) {
            available++;
          }
        } catch (_) {
          // A lost cache file is counted as unavailable.
        }
      }
      if (revision != _prefetchRevision) return;
      if (waitingForWifi ||
          (wifiOnly && available < ids.length && !await _onWifi())) {
        if (revision != _prefetchRevision) return;
        report(VoicePrefetchPhase.waitingForWifi, available);
        _wifiWait = Connectivity().onConnectivityChanged.listen((results) {
          if (results.contains(ConnectivityResult.wifi) &&
              revision == _prefetchRevision) {
            unawaited(prefetchScript(script, startAt: start));
          }
        }, onError: (Object _) {});
        if (await _onWifi() && revision == _prefetchRevision) {
          unawaited(prefetchScript(script, startAt: start));
        }
      } else {
        report(
          available == ids.length
              ? VoicePrefetchPhase.complete
              : VoicePrefetchPhase.incomplete,
          available,
        );
      }
    });
    return _prefetchQueue;
  }

  static Future<bool> _onWifi() async {
    try {
      return (await Connectivity().checkConnectivity()).contains(
        ConnectivityResult.wifi,
      );
    } catch (_) {
      return false;
    }
  }

  static Future<void> pausePrefetch({bool resetProgress = false}) {
    final progress = prefetchState.value;
    final pending = _stopPrefetch();
    if (progress == null) return pending;
    prefetchState.value = (
      script: progress.script,
      phase: VoicePrefetchPhase.paused,
      cached: resetProgress ? 0 : progress.cached,
      total: progress.total,
    );
    return pending;
  }

  static Future<void> cancelPrefetch() {
    final pending = _stopPrefetch();
    final revision = _prefetchRevision;
    scheduleMicrotask(() {
      if (revision == _prefetchRevision) prefetchState.value = null;
    });
    return pending;
  }

  static Future<void> _stopPrefetch() {
    _prefetchRevision++;
    unawaited(_wifiWait?.cancel());
    _wifiWait = null;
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
            HandshakeException() => UiText.voicePlayback5,
            SocketException() => UiText.voicePlayback6,
            TimeoutException() => UiText.voicePlayback7,
            _ => '$error',
          };
          failures.add('${url.host}：$reason');
        }
      }
      if (_revision == revision) {
        _set(
          id,
          VoicePreviewPhase.failed,
          failures.isEmpty ? UiText.voicePlayback8 : failures.join('\n'),
        );
      }
    } catch (error, stackTrace) {
      if (revision == _revision) {
        unawaited(
          ErrorLogService.record(error, stackTrace, operation: 'voice.play'),
        );
        _set(id, VoicePreviewPhase.failed, '$error');
      }
    }
  }

  static Stream<Uri> _voiceUrls(
    String voiceId,
    String scenarioId,
    String scriptName, {
    bool cacheOnly = false,
  }) async* {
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
    if (cacheOnly) return;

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
