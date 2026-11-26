import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models.dart';
import '../../../services.dart';
import '../../../shared/widgets/cached_artwork.dart';
import '../../../shared/widgets/workspace_sheet.dart';
import 'voice_preview.dart';

({Color background, Color foreground}) _characterAvatarColors(
  BuildContext context,
  CharacterProfile? character,
) {
  final colors = Theme.of(context).colorScheme;
  return switch (character?.unit) {
    'light_sound' => (
      background: colors.primaryContainer,
      foreground: colors.onPrimaryContainer,
    ),
    'idol' => (
      background: colors.secondaryContainer,
      foreground: colors.onSecondaryContainer,
    ),
    'street' => (
      background: colors.tertiaryContainer,
      foreground: colors.onTertiaryContainer,
    ),
    _ => (
      background: colors.surfaceContainerHighest,
      foreground: colors.onSurfaceVariant,
    ),
  };
}

class _CharacterAvatar extends StatelessWidget {
  const _CharacterAvatar({
    required this.character,
    required this.fallbackText,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final CharacterProfile? character;
  final String fallbackText;
  final Color backgroundColor;
  final Color foregroundColor;
  static const double radius = 16;

  @override
  Widget build(BuildContext context) {
    final uri = character == null
        ? null
        : CharacterImageService.avatarUri(character!);
    final fallback = Center(child: Text(fallbackText));
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      child: uri == null
          ? fallback
          : ClipOval(
              child: SizedBox(
                width: radius * 2,
                height: radius * 2,
                child: CachedArtwork(
                  urls: [uri],
                  fallback: fallback,
                  cacheWidth:
                      (radius * 2 * MediaQuery.devicePixelRatioOf(context))
                          .ceil(),
                ),
              ),
            ),
    );
  }
}

class EditorLineCard extends StatefulWidget {
  const EditorLineCard({
    required this.line,
    required this.character,
    required this.onChanged,
    required this.onFocusChanged,
    required this.onInsertLine,
    required this.onRemoveLine,
    required this.onMergeLine,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onPlayVoice,
    required this.scenarioId,
    required this.onEditStart,
    required this.onSpeakerChanged,
    super.key,
  });

  final StoryLine line;
  final CharacterProfile? character;
  final VoidCallback onChanged;
  final ValueChanged<bool> onFocusChanged;
  final VoidCallback onInsertLine;
  final VoidCallback onRemoveLine;
  final VoidCallback onMergeLine;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final ValueChanged<String> onPlayVoice;
  final String scenarioId;
  final VoidCallback onEditStart;
  final ValueChanged<String> onSpeakerChanged;

  @override
  State<EditorLineCard> createState() => _EditorLineCardState();
}

class _EditorLineCardState extends State<EditorLineCard> {
  late final _translationController = TextEditingController(
    text: widget.line.translation,
  );

  @override
  void didUpdateWidget(covariant EditorLineCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = widget.line.translation;
    if (_translationController.text != text) {
      _translationController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  Future<void> _editSpeaker() async {
    final line = widget.line;
    var name = line.speakerTranslation;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('角色译名 · ${line.speaker}'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: '应用到该角色的所有对话'),
          onChanged: (value) => name = value,
          onFieldSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, name),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (!mounted || widget.line != line || value == null) return;
    if (value.trim() == line.speakerTranslation && !line.explicitEmptySpeaker) {
      return;
    }
    widget.onEditStart();
    widget.onSpeakerChanged(value);
  }

  @override
  void dispose() {
    _translationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.line;
    final character = widget.character;
    final onChanged = widget.onChanged;
    final onInsertLine = widget.onInsertLine;
    final onRemoveLine = widget.onRemoveLine;
    final onMergeLine = widget.onMergeLine;
    final onMoveUp = widget.onMoveUp;
    final onMoveDown = widget.onMoveDown;
    final onPlayVoice = widget.onPlayVoice;
    final onEditStart = widget.onEditStart;
    final check = validateLine(line);
    final isDifferent = line.hasReferenceDifference;
    final colorScheme = Theme.of(context).colorScheme;
    final background = colorScheme.surfaceContainerLow;
    final avatarColors = _characterAvatarColors(context, character);
    final avatarText =
        character?.avatarLabel ??
        (line.speaker.trim().isEmpty
            ? '?'
            : line.speaker.trim().substring(0, 1));

    return Focus(
      onFocusChange: widget.onFocusChanged,
      child: Card(
        color: background,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CharacterAvatar(
                    character: character,
                    fallbackText: avatarText,
                    backgroundColor: avatarColors.background,
                    foregroundColor: avatarColors.foreground,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${line.sourceIndex + 1} · ${line.isDialogue ? line.effectiveSpeaker : line.label}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  if (line.voiceIds.isNotEmpty)
                    VoiceButton(
                      id: '${widget.scenarioId}\n${line.voiceIds.first}',
                      onPressed: () => onPlayVoice(line.voiceIds.first),
                    ),
                  IconButton(
                    tooltip: '事件操作',
                    icon: const Icon(Icons.more_horiz),
                    onPressed: () => showWorkspaceActions(
                      context,
                      title: '第 ${line.sourceIndex + 1} 个事件',
                      actions: [
                        if (line.isDialogue)
                          (Icons.badge_outlined, '修改角色译名', _editSpeaker),
                        (Icons.arrow_upward, '移动到上一事件', onMoveUp),
                        (Icons.arrow_downward, '移动到下一事件', onMoveDown),
                        (Icons.add, '在下方新增对话', onInsertLine),
                        (Icons.merge, '与下一事件合并', onMergeLine),
                        (Icons.delete_outline, '删除此事件', onRemoveLine),
                      ],
                    ),
                  ),
                ],
              ),
              if (isDifferent ||
                  line.mismatch ||
                  line.inserted ||
                  line.closeWindow ||
                  line.shake ||
                  line.proofread ||
                  !line.isDialogue)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    [
                      if (line.inserted) '新增事件',
                      if (line.effectType == 8) '地点横幅',
                      if (line.effectType == 18) '地点角标',
                      if (line.mismatch) '顺序不一致',
                      if (isDifferent) '与参考有差异',
                      if (line.hasReferenceSpeakerDifference) '参考角色名不同',
                      if (line.closeWindow) '结束对话框',
                      if (line.shake) '震动',
                      if (line.proofread) '已确认',
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: line.mismatch
                          ? colorScheme.error
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (line.sourceText.isNotEmpty) ...[
                Text(
                  line.sourceText,
                  locale: const Locale('ja'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _translationController,
                minLines: 2,
                maxLines: StoryLine.maxTranslationLines,
                keyboardType: TextInputType.multiline,
                onTap: onEditStart,
                inputFormatters: [
                  TextInputFormatter.withFunction((previous, next) {
                    if (!next.composing.isCollapsed) return next;
                    final lines = StoryLine.textLineCount(next.text);
                    if (lines <= StoryLine.maxTranslationLines ||
                        lines <= StoryLine.textLineCount(line.translation)) {
                      return next;
                    }
                    if (previous.text == line.translation) return previous;
                    return TextEditingValue(
                      text: line.translation,
                      selection: TextSelection.collapsed(
                        offset: line.translation.length,
                      ),
                    );
                  }),
                ],
                onChanged: (text) {
                  if (StoryLine.textLineCount(text) >
                          StoryLine.maxTranslationLines &&
                      StoryLine.textLineCount(text) >
                          StoryLine.textLineCount(line.translation)) {
                    return;
                  }
                  line.translation = text;
                  onChanged();
                },
                decoration: InputDecoration(
                  labelText: line.isDialogue ? '译文' : '场景译文',
                  helperText: '最多 ${StoryLine.maxTranslationLines} 行',
                ),
              ),
              if (line.reference.isNotEmpty) ...[
                const Divider(),
                Text(
                  '参考${line.referenceSpeaker.isEmpty ? '' : '（${line.referenceSpeaker}）'}\n${line.reference}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed:
                          StoryLine.textLineCount(line.reference) >
                              StoryLine.maxTranslationLines
                          ? null
                          : () {
                              onEditStart();
                              TranslationDocument.adoptReference(line);
                              onChanged();
                            },
                      icon: const Icon(Icons.content_copy_outlined),
                      label: const Text('采用参考'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        onEditStart();
                        line.proofread = !line.proofread;
                        onChanged();
                      },
                      icon: Icon(
                        line.proofread
                            ? Icons.verified
                            : Icons.check_circle_outline,
                      ),
                      label: Text(line.proofread ? '取消确认' : '确认此行'),
                    ),
                  ],
                ),
              ],
              if (!check.isValid)
                Text(
                  check.messages.join(' · '),
                  style: TextStyle(color: colorScheme.onSurface),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
