import 'dart:async';

import 'package:flutter/material.dart';

import '../../../services.dart';
import '../../../shared/widgets/workspace_sheet.dart';

class MediaCacheSetting extends StatefulWidget {
  const MediaCacheSetting({super.key});

  @override
  State<MediaCacheSetting> createState() => _MediaCacheSettingState();
}

class _MediaCacheSettingState extends State<MediaCacheSetting> {
  int _limit = MediaStore.defaultLimitMiB;
  int? _bytes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      final limit = await SettingsService.loadMediaLimitMiB();
      final bytes = await MediaStore.cache.sizeBytes();
      if (mounted) {
        setState(() {
          _limit = limit;
          _bytes = bytes;
        });
      }
    } catch (_) {
      // Storage can be unavailable while the app is starting.
    }
  }

  Future<void> _manage() async {
    final action = await showWorkspaceSheet<int>(
      context,
      title: '图片和语音缓存',
      children: [
        const ListTile(
          title: Text('按最近使用自动清理'),
          subtitle: Text(
            '打开剧情后会在后台缓存语音。语音下载满 30 天自动清理，'
            '达到容量上限时优先清理最久未使用的资源。正在试听的文件会保留到停止播放。',
          ),
        ),
        for (final limit in MediaStore.limitsMiB)
          Builder(
            builder: (context) => ListTile(
              title: Text('$limit MiB'),
              selected: _limit == limit,
              trailing: _limit == limit ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, limit),
            ),
          ),
        const Divider(),
        Builder(
          builder: (context) => ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('立即清理图片和语音'),
            onTap: () => Navigator.pop(context, 0),
          ),
        ),
      ],
    );
    if (action == null || !mounted) return;
    setState(() => _busy = true);
    try {
      if (action == 0) {
        final prefetchStopped = VoicePlaybackService.pausePrefetch(
          resetProgress: true,
        );
        await VoicePlaybackService.stop();
        await prefetchStopped;
        await MediaStore.cache.trim(clear: true);
      } else {
        await SettingsService.saveMediaLimitMiB(action);
      }
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('无法管理媒体缓存：$error')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final used = _bytes == null
        ? '正在读取'
        : '${(_bytes! / MediaStore.mib).toStringAsFixed(1)} MiB';
    return ListTile(
      leading: const Icon(Icons.storage_outlined),
      title: const Text('图片和语音缓存'),
      subtitle: Text('$used / $_limit MiB'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _busy ? null : _manage,
    );
  }
}
