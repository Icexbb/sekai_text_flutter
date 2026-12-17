import '../../../l10n/ui_text.dart';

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
      title: UiText.mediaCacheSetting1,
      children: [
        ListTile(
          title: Text(UiText.mediaCacheSetting2),
          subtitle: Text(UiText.mediaCacheSetting3),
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
            title: Text(UiText.mediaCacheSetting4),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(uiMessages.mediaCacheSetting5('$error'))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final used = _bytes == null
        ? UiText.mediaCacheSetting6
        : '${(_bytes! / MediaStore.mib).toStringAsFixed(1)} MiB';
    return ListTile(
      leading: const Icon(Icons.storage_outlined),
      title: Text(UiText.mediaCacheSetting1),
      subtitle: Text('$used / $_limit MiB'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _busy ? null : _manage,
    );
  }
}
