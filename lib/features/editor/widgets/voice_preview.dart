import 'dart:async';

import 'package:flutter/material.dart';

import '../../../models.dart';
import '../../../services.dart';
import '../../../shared/widgets/workspace_sheet.dart';

class VoiceCacheControl extends StatelessWidget {
  const VoiceCacheControl({
    super.key,
    required this.script,
    required this.startAt,
  });

  final ScriptDocument script;
  final int Function() startAt;

  String _label(VoicePrefetch progress) {
    final status = switch (progress.phase) {
      VoicePrefetchPhase.caching => '缓存中',
      VoicePrefetchPhase.paused => '已暂停',
      VoicePrefetchPhase.waitingForWifi => '等待 Wi-Fi',
      VoicePrefetchPhase.complete => '已缓存',
      VoicePrefetchPhase.incomplete => '缓存未完成',
    };
    return '$status ${progress.cached} / ${progress.total}';
  }

  void _restart() {
    unawaited(VoicePlaybackService.prefetchScript(script, startAt: startAt()));
  }

  Future<void> _manage(BuildContext context) async {
    var wifiOnly = await SettingsService.loadVoiceWifiOnly();
    var savingSetting = false;
    if (!context.mounted) return;
    await showWorkspaceSheet<void>(
      context,
      title: '剧情语音缓存',
      children: [
        ValueListenableBuilder<VoicePrefetch?>(
          valueListenable: VoicePlaybackService.prefetchState,
          builder: (context, progress, _) {
            if (progress == null || !identical(progress.script, script)) {
              return const SizedBox.shrink();
            }
            final caching = progress.phase == VoicePrefetchPhase.caching;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_label(progress)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress.cached / progress.total,
                ),
                const SizedBox(height: 8),
                if (progress.phase != VoicePrefetchPhase.complete)
                  OutlinedButton.icon(
                    onPressed: caching
                        ? VoicePlaybackService.pausePrefetch
                        : _restart,
                    icon: Icon(caching ? Icons.pause : Icons.refresh),
                    label: Text(caching ? '暂停预缓存' : '重新检查并缓存'),
                  ),
              ],
            );
          },
        ),
        StatefulBuilder(
          builder: (context, setState) => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('仅在 Wi-Fi 下自动缓存'),
            subtitle: const Text('手动试听仍可使用当前网络'),
            value: wifiOnly,
            onChanged: savingSetting
                ? null
                : (value) async {
                    setState(() => savingSetting = true);
                    try {
                      await SettingsService.saveVoiceWifiOnly(value);
                      if (!context.mounted) return;
                      setState(() => wifiOnly = value);
                      final progress = VoicePlaybackService.prefetchState.value;
                      if (identical(progress?.script, script) &&
                          progress?.phase != VoicePrefetchPhase.paused &&
                          progress?.phase != VoicePrefetchPhase.complete) {
                        _restart();
                      }
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('无法保存语音缓存设置')),
                        );
                      }
                    } finally {
                      if (context.mounted) {
                        setState(() => savingSetting = false);
                      }
                    }
                  },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<VoicePrefetch?>(
    valueListenable: VoicePlaybackService.prefetchState,
    builder: (context, progress, _) {
      if (progress == null || !identical(progress.script, script)) {
        return const SizedBox.shrink();
      }
      return Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextButton.icon(
            onPressed: () => _manage(context),
            icon: const Icon(Icons.cloud_download_outlined),
            label: Text('语音 · ${_label(progress)}'),
          ),
        ),
      );
    },
  );
}

class VoiceButton extends StatelessWidget {
  const VoiceButton({super.key, required this.id, required this.onPressed});
  final String id;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<VoicePreview?>(
    valueListenable: VoicePlaybackService.state,
    builder: (context, preview, _) {
      final phase = preview?.id == id ? preview?.phase : null;
      return IconButton(
        tooltip: switch (phase) {
          VoicePreviewPhase.loading => '取消加载语音',
          VoicePreviewPhase.playing => '暂停语音',
          VoicePreviewPhase.paused => '继续语音',
          VoicePreviewPhase.failed => '重试语音',
          null => '播放语音',
        },
        icon: Icon(switch (phase) {
          VoicePreviewPhase.loading => Icons.hourglass_top,
          VoicePreviewPhase.playing => Icons.pause_circle_outline,
          VoicePreviewPhase.failed => Icons.refresh,
          _ => Icons.play_circle_outline,
        }),
        onPressed: onPressed,
      );
    },
  );
}

class VoiceStrip extends StatelessWidget {
  const VoiceStrip({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<VoicePreview?>(
    valueListenable: VoicePlaybackService.state,
    builder: (context, preview, _) {
      if (preview == null) return const SizedBox.shrink();
      final scheme = Theme.of(context).colorScheme;
      final phase = preview.phase;
      return Material(
        color: scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 6, 3),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.graphic_eq, color: scheme.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      switch (phase) {
                        VoicePreviewPhase.loading => '正在加载原声',
                        VoicePreviewPhase.playing => '播放原声',
                        VoicePreviewPhase.paused => '原声已暂停',
                        VoicePreviewPhase.failed => '原声播放失败',
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                  if (phase == VoicePreviewPhase.playing ||
                      phase == VoicePreviewPhase.paused)
                    IconButton(
                      tooltip: phase == VoicePreviewPhase.playing
                          ? '暂停原声'
                          : '继续原声',
                      icon: Icon(
                        phase == VoicePreviewPhase.playing
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      onPressed: VoicePlaybackService.toggleCurrent,
                    ),
                  if (preview.error != null)
                    IconButton(
                      tooltip: '查看播放错误',
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => showWorkspaceSheet<void>(
                        context,
                        title: '播放失败',
                        children: [SelectableText(preview.error!)],
                      ),
                    ),
                  IconButton(
                    tooltip: '关闭播放器',
                    icon: const Icon(Icons.close),
                    onPressed: VoicePlaybackService.stop,
                  ),
                ],
              ),
              if (phase == VoicePreviewPhase.loading)
                const LinearProgressIndicator()
              else if (phase != VoicePreviewPhase.failed)
                StreamBuilder<Duration>(
                  stream: VoicePlaybackService.position,
                  builder: (context, position) {
                    final total =
                        VoicePlaybackService.duration?.inMilliseconds ?? 0;
                    final elapsed = position.data?.inMilliseconds ?? 0;
                    return LinearProgressIndicator(
                      value: total <= 0
                          ? 0
                          : (elapsed / total).clamp(0, 1).toDouble(),
                      semanticsLabel: '语音播放进度',
                    );
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
