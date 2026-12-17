import '../../../l10n/ui_text.dart';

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
      VoicePrefetchPhase.caching => UiText.voicePreview1,
      VoicePrefetchPhase.paused => UiText.downloadFileActions15,
      VoicePrefetchPhase.waitingForWifi => UiText.voicePreview2,
      VoicePrefetchPhase.complete => UiText.voicePreview3,
      VoicePrefetchPhase.incomplete => UiText.voicePreview4,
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
      title: UiText.voicePreview5,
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
                    label: Text(
                      caching ? UiText.voicePreview6 : UiText.voicePreview7,
                    ),
                  ),
              ],
            );
          },
        ),
        StatefulBuilder(
          builder: (context, setState) => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(UiText.voicePreview8),
            subtitle: Text(UiText.voicePreview9),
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
                          SnackBar(content: Text(UiText.voicePreview10)),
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
  Widget build(BuildContext context) {
    watchLanguage(context);
    return ValueListenableBuilder<VoicePrefetch?>(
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
              label: Text(uiMessages.voicePreview11(_label(progress))),
            ),
          ),
        );
      },
    );
  }
}

class VoiceButton extends StatelessWidget {
  const VoiceButton({super.key, required this.id, required this.onPressed});
  final String id;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return ValueListenableBuilder<VoicePreview?>(
      valueListenable: VoicePlaybackService.state,
      builder: (context, preview, _) {
        final phase = preview?.id == id ? preview?.phase : null;
        return IconButton(
          tooltip: switch (phase) {
            VoicePreviewPhase.loading => UiText.voicePreview12,
            VoicePreviewPhase.playing => UiText.voicePreview13,
            VoicePreviewPhase.paused => UiText.voicePreview14,
            VoicePreviewPhase.failed => UiText.voicePreview15,
            null => UiText.voicePreview16,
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
}

class VoiceStrip extends StatelessWidget {
  const VoiceStrip({super.key});

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return ValueListenableBuilder<VoicePreview?>(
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
                          VoicePreviewPhase.loading => UiText.voicePreview17,
                          VoicePreviewPhase.playing => UiText.voicePreview18,
                          VoicePreviewPhase.paused => UiText.voicePreview19,
                          VoicePreviewPhase.failed => UiText.voicePreview20,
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
                            ? UiText.voicePreview21
                            : UiText.voicePreview22,
                        icon: Icon(
                          phase == VoicePreviewPhase.playing
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                        onPressed: VoicePlaybackService.toggleCurrent,
                      ),
                    if (preview.error != null)
                      IconButton(
                        tooltip: UiText.voicePreview23,
                        icon: const Icon(Icons.info_outline),
                        onPressed: () => showWorkspaceSheet<void>(
                          context,
                          title: UiText.voicePreview24,
                          children: [SelectableText(preview.error!)],
                        ),
                      ),
                    IconButton(
                      tooltip: UiText.voicePreview25,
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
                        semanticsLabel: UiText.voicePreview26,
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
}
