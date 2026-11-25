import 'package:flutter/material.dart';

import '../../../services.dart';
import '../../../shared/widgets/workspace_sheet.dart';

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
