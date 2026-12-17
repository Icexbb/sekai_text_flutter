import '../../../l10n/ui_text.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models.dart';
import '../../../models/text_difference.dart';
import '../../../services.dart';
import '../../../shared/widgets/cached_artwork.dart';
import '../../../shared/widgets/workspace_sheet.dart';
import 'translation_comparison.dart';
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
    watchLanguage(context);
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
    required this.flashbackOrigins,
    required this.showReference,
    required this.highlightReference,
    required this.showLoadedTranslation,
    required this.highlightModified,
    required this.autoNormalize,
    required this.rules,
    required this.editorTextScale,
    required this.newlineMarker,
    this.loadedTranslation,
    this.loadedSpeaker,
    required this.character,
    required this.onChanged,
    required this.onFocusChanged,
    required this.onInsertLine,
    required this.onRemoveLine,
    required this.onMergeLine,
    required this.onShowContext,
    required this.highlighted,
    this.fixedFrame = false,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onPlayVoice,
    required this.scenarioId,
    required this.onEditStart,
    required this.onSpeakerChanged,
    super.key,
  });

  final StoryLine line;
  final Map<String, String> flashbackOrigins;
  final bool showReference;
  final bool highlightReference;
  final bool showLoadedTranslation;
  final bool highlightModified;
  final bool autoNormalize;
  final TranslationRules rules;
  final double editorTextScale;
  final EditorNewlineMarker newlineMarker;
  final String? loadedTranslation;
  final String? loadedSpeaker;
  final CharacterProfile? character;
  final VoidCallback onChanged;
  final ValueChanged<bool> onFocusChanged;
  final VoidCallback onInsertLine;
  final VoidCallback onRemoveLine;
  final VoidCallback onMergeLine;
  final VoidCallback onShowContext;
  final bool highlighted;
  final bool fixedFrame;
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
  late final _translationController = TranslationComparisonController(
    text: widget.line.translation,
  );

  late final _speakerController = TranslationComparisonController(
    text: widget.line.speakerTranslation,
  );
  bool _speakerEditStarted = false;
  bool _translationEdited = false;
  bool _lineLimitRejected = false;
  final _translationFocus = FocusNode();
  final _translationScroll = ScrollController();
  final _speakerScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _translationFocus.addListener(_finishTranslationEdit);
  }

  void _finishTranslationEdit() {
    if (_translationFocus.hasFocus || !mounted) return;
    final edited = _translationEdited;
    _translationEdited = false;
    if (_lineLimitRejected) setState(() => _lineLimitRejected = false);
    if (edited &&
        widget.autoNormalize &&
        ScriptDocument.normalizeTranslation(widget.line, rules: widget.rules)) {
      widget.onChanged();
    }
  }

  @override
  void didUpdateWidget(covariant EditorLineCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final speaker = widget.line.speakerTranslation;
    if (_speakerController.text != speaker &&
        _speakerController.text.trim() != speaker) {
      _speakerController.value = TextEditingValue(
        text: speaker,
        selection: TextSelection.collapsed(offset: speaker.length),
      );
    }
    final text = widget.line.translation;
    if (_translationController.text != text) {
      _translationController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  Future<void> _showSpecialCharacters() => showWorkspaceActions(
    context,
    title: UiText.editorLineCard1,
    actions: [
      for (final character in const [
        translationEllipsis,
        '——',
        '「」',
        '『』',
        '♪',
        '☆',
      ])
        (Icons.text_fields, character, () => _insertCharacter(character)),
    ],
  );

  static final _brackets = RegExp(r'([「『（“‘【(])|[」』）”’】)]');

  Future<void> _showBracketOptions() => showWorkspaceActions(
    context,
    title: UiText.editorLineCard2,
    actions: [
      for (final pair in const ['「」', '『』', '（）', '“”', '‘’'])
        (
          Icons.format_quote,
          uiMessages.editorLineCard3(pair),
          () => _convertBrackets(pair),
        ),
    ],
  );

  void _convertBrackets(String pair) {
    if (!mounted) return;
    final line = widget.line;
    final converted = line.translation.replaceAllMapped(
      _brackets,
      (match) => match[1] != null ? pair[0] : pair[1],
    );
    if (converted == line.translation) return;
    widget.onEditStart();
    line.translation = converted;
    _translationController.value = _translationController.value.copyWith(
      text: converted,
      composing: TextRange.empty,
    );
    widget.onChanged();
  }

  void _insertCharacter(String character) {
    if (!mounted) return;
    final line = widget.line;
    final value = _translationController.value;
    final selection = value.selection;
    final canReplace =
        selection.isValid && selection.end <= line.translation.length;
    final start = canReplace ? selection.start : line.translation.length;
    final end = canReplace ? selection.end : start;
    widget.onEditStart();
    line.translation = line.translation.replaceRange(start, end, character);
    _translationController.value = TextEditingValue(
      text: line.translation,
      selection: TextSelection.collapsed(offset: start + character.length),
    );
    widget.onChanged();
  }

  @override
  void dispose() {
    _translationFocus.dispose();
    _translationScroll.dispose();
    _speakerScroll.dispose();
    _speakerController.dispose();
    _translationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final line = widget.line;
    final character = line.isNarration ? null : widget.character;
    final onChanged = widget.onChanged;
    final onInsertLine = widget.onInsertLine;
    final onRemoveLine = widget.onRemoveLine;
    final onMergeLine = widget.onMergeLine;
    final onMoveUp = widget.onMoveUp;
    final onMoveDown = widget.onMoveDown;
    final onPlayVoice = widget.onPlayVoice;
    final onEditStart = widget.onEditStart;
    final check = validateLine(line, rules: widget.rules);
    final longest = longestTranslationLine(line)
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    final lineLimit = line.translationLineLimit;
    final singleLineField =
        lineLimit == 1 && StoryLine.textLineCount(line.translation) == 1;
    final isDifferent = line.hasReferenceDifference;
    final colorScheme = Theme.of(context).colorScheme;
    final bodyStyle = Theme.of(context).textTheme.bodyMedium!;
    final editorStyle = bodyStyle.copyWith(
      fontSize: (bodyStyle.fontSize ?? 14) * widget.editorTextScale,
    );
    InputDecoration editDecoration(String label, {String? errorText}) {
      final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Color.alphaBlend(
            colorScheme.primary.withValues(alpha: 0.45),
            colorScheme.outlineVariant,
          ),
        ),
      );
      return InputDecoration(
        labelText: label,
        errorText: errorText,
        contentPadding: widget.fixedFrame
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 12)
            : null,
        filled: true,
        fillColor: Color.alphaBlend(
          colorScheme.primary.withValues(alpha: 0.05),
          colorScheme.surfaceContainerLow,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        floatingLabelStyle: TextStyle(
          color: errorText == null ? colorScheme.primary : colorScheme.error,
          fontWeight: FontWeight.w600,
        ),
        enabledBorder: border,
        border: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      );
    }

    final compareReference = widget.showReference && widget.highlightReference;
    final loaded = widget.loadedTranslation;
    _translationController
      ..reference = compareReference && line.hasReferenceBody
          ? line.reference
          : null
      ..baseline = widget.highlightModified ? loaded : null;
    _speakerController
      ..reference = compareReference && line.referenceSpeaker.isNotEmpty
          ? line.referenceSpeaker
          : null
      ..baseline = widget.highlightModified ? widget.loadedSpeaker : null;
    final referenceDiff = _translationController.reference == null
        ? null
        : compareTranslationText(line.translation, line.reference);
    final modifiedDiff = _translationController.baseline == null
        ? null
        : compareTranslationText(line.translation, loaded!);
    final speakerReference = _speakerController.reference;
    final speakerBaseline = _speakerController.baseline;
    final canEditSpeaker = line.isDialogue && !line.isNarration;
    final showReferenceSpeaker =
        canEditSpeaker && line.referenceSpeaker.trim().isNotEmpty;
    final background = widget.highlighted
        ? colorScheme.secondaryContainer
        : colorScheme.surfaceContainerLow;
    final avatarColors = _characterAvatarColors(context, character);
    final avatarText =
        character?.avatarLabel ?? line.label.trim().substring(0, 1);

    final content = Padding(
      padding: widget.fixedFrame
          ? const EdgeInsets.fromLTRB(10, 8, 10, 8)
          : const EdgeInsets.fromLTRB(14, 8, 14, 14),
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
                  '${line.sourceIndex + 1} · ${line.label}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (line.voiceIds.isNotEmpty)
                VoiceButton(
                  id: '${widget.scenarioId}\n${line.voiceIds.first}',
                  onPressed: () => onPlayVoice(line.voiceIds.first),
                ),
              IconButton(
                tooltip: UiText.editorLineCard4,
                icon: const Icon(Icons.more_horiz),
                onPressed: () => showWorkspaceActions(
                  context,
                  title: uiMessages.editorLineCard5('${line.sourceIndex + 1}'),
                  actions: [
                    (
                      Icons.text_fields,
                      UiText.editorLineCard1,
                      _showSpecialCharacters,
                    ),
                    if (_brackets.hasMatch(line.translation))
                      (
                        Icons.format_quote,
                        UiText.editorLineCard6,
                        _showBracketOptions,
                      ),
                    for (final state in [
                      TranslationBodyState.untranslated,
                      TranslationBodyState.intentionallyEmpty,
                      TranslationBodyState.original,
                    ])
                      if (line.bodyState != state)
                        (
                          Icons.subject,
                          state.label,
                          () {
                            onEditStart();
                            line.setBodyState(state);
                            onChanged();
                          },
                        ),
                    (
                      Icons.view_agenda_outlined,
                      UiText.editorLineCard7,
                      widget.onShowContext,
                    ),
                    (Icons.arrow_upward, UiText.editorLineCard8, onMoveUp),
                    (Icons.arrow_downward, UiText.editorLineCard9, onMoveDown),
                    (Icons.add, UiText.editorLineCard10, onInsertLine),
                    (Icons.merge, UiText.editorLineCard11, onMergeLine),
                    (
                      Icons.delete_outline,
                      UiText.editorLineCard12,
                      onRemoveLine,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isDifferent ||
              line.mismatch ||
              line.inserted ||
              line.bodyState == TranslationBodyState.intentionallyEmpty ||
              line.bodyState == TranslationBodyState.original ||
              line.closeWindow ||
              line.shake ||
              !line.isDialogue)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                [
                  if (line.inserted) UiText.editorLineCard13,
                  if (line.bodyState ==
                          TranslationBodyState.intentionallyEmpty ||
                      line.bodyState == TranslationBodyState.original)
                    line.bodyState.label,
                  if (line.effectType == 8) UiText.editorLineCard14,
                  if (line.effectType == 18) UiText.editorLineCard15,
                  if (line.mismatch) UiText.editorLineCard16,
                  if (isDifferent) UiText.editorLineCard17,
                  if (canEditSpeaker && line.hasReferenceSpeakerDifference)
                    UiText.editorLineCard18,
                  if (line.closeWindow) UiText.editorLineCard19,
                  if (line.shake) UiText.editorLineCard20,
                ].join(' · '),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: line.mismatch
                      ? colorScheme.error
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (widget.flashbackOrigins.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.history),
                label: Text(
                  uiMessages.editorLineCard21(
                    widget.flashbackOrigins.values.join('；'),
                  ),
                ),
                onPressed: () => showWorkspaceSheet<void>(
                  context,
                  title: UiText.editorLineCard22,
                  children: [
                    for (final entry in widget.flashbackOrigins.entries)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(entry.value),
                        subtitle: SelectableText(entry.key),
                      ),
                    if (line.voiceIds.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(UiText.editorLineCard23),
                        subtitle: SelectableText(line.voiceIds.join('\n')),
                      ),
                  ],
                ),
              ),
            ),
          if (widget.flashbackOrigins.isNotEmpty && line.sourceText.isNotEmpty)
            const SizedBox(height: 8),
          if (line.sourceText.isNotEmpty) ...[
            _ReadingSection(
              title: UiText.editorLineCard24,
              compact: widget.fixedFrame,
              background: colorScheme.surfaceContainer,
              foreground: colorScheme.onSurfaceVariant,
              icon: Icons.format_quote_outlined,
              children: [
                Text(
                  line.sourceText,
                  locale: const Locale('ja'),
                  style: editorStyle,
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          if (widget.showReference &&
              (line.hasReferenceBody || showReferenceSpeaker)) ...[
            _ReadingSection(
              title: UiText.editorLineCard25,
              compact: widget.fixedFrame,
              background: Color.alphaBlend(
                colorScheme.tertiary.withValues(alpha: 0.09),
                colorScheme.surfaceContainerLow,
              ),
              foreground: colorScheme.tertiary,
              icon: Icons.compare_arrows,
              actions: [
                if (line.hasReferenceBody)
                  TextButton(
                    onPressed:
                        StoryLine.textLineCount(line.reference) > lineLimit
                        ? null
                        : () {
                            onEditStart();
                            TranslationDocument.adoptReference(
                              line,
                              adoptSpeaker: false,
                            );
                            onChanged();
                          },
                    child: Text(UiText.editorLineCard26),
                  ),
                if (showReferenceSpeaker)
                  TextButton(
                    onPressed: () {
                      onEditStart();
                      widget.onSpeakerChanged(line.referenceSpeaker);
                    },
                    child: Text(UiText.editorLineCard27),
                  ),
              ],
              children: [
                if (showReferenceSpeaker) ...[
                  Text(
                    line.referenceSpeaker,
                    style: editorStyle.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (line.hasReferenceBody) const SizedBox(height: 4),
                ],
                if (line.hasReferenceBody)
                  TranslationGapMarkers(
                    reference: referenceDiff?.baselineGaps ?? const [],
                    child: Text.rich(
                      translationComparisonSpan(
                        line.hasEmptyReference
                            ? UiText.storyLine2
                            : line.reference,
                        colors: colorScheme,
                        reference: referenceDiff?.baseline ?? const [],
                      ),
                      style: editorStyle,
                    ),
                  ),
              ],
            ),
            SizedBox(height: widget.fixedFrame ? 12 : 16),
          ],
          if (widget.showLoadedTranslation &&
              loaded != null &&
              loaded.isNotEmpty &&
              loaded != line.translation) ...[
            _ReadingSection(
              title: UiText.editorLineCard28,
              compact: widget.fixedFrame,
              background: Color.lerp(
                colorScheme.surfaceContainerLow,
                colorScheme.secondaryContainer,
                0.45,
              )!,
              foreground: colorScheme.onSurfaceVariant,
              icon: Icons.history,
              children: [
                TranslationGapMarkers(
                  modified: modifiedDiff?.baselineGaps ?? const [],
                  child: Text.rich(
                    translationComparisonSpan(
                      loaded,
                      colors: colorScheme,
                      modified: modifiedDiff?.baseline ?? const [],
                    ),
                    style: editorStyle,
                  ),
                ),
              ],
            ),
            SizedBox(height: widget.fixedFrame ? 12 : 16),
          ],
          if (canEditSpeaker) ...[
            Focus(
              skipTraversal: true,
              onFocusChange: (focused) {
                if (!focused) _speakerEditStarted = false;
              },
              child: TranslationGapMarkers(
                reference: speakerReference == null
                    ? const []
                    : compareTranslationText(
                        line.speakerTranslation,
                        speakerReference,
                      ).currentGaps,
                modified: speakerBaseline == null
                    ? const []
                    : compareTranslationText(
                        line.speakerTranslation,
                        speakerBaseline,
                      ).currentGaps,
                scrollController: _speakerScroll,
                child: TextFormField(
                  scrollController: _speakerScroll,
                  controller: _speakerController,
                  style: editorStyle,
                  textInputAction: TextInputAction.next,
                  decoration: editDecoration(UiText.editorLineCard29),
                  onChanged: (value) {
                    if (!_speakerEditStarted) {
                      onEditStart();
                      _speakerEditStarted = true;
                    }
                    widget.onSpeakerChanged(value);
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          TranslationGapMarkers(
            reference: referenceDiff?.currentGaps ?? const [],
            modified: modifiedDiff?.currentGaps ?? const [],
            scrollController: _translationScroll,
            newlineSymbol: widget.newlineMarker.symbol,
            newlineOffsets: widget.newlineMarker == EditorNewlineMarker.hidden
                ? const []
                : RegExp(r'\r\n|[\r\n]')
                      .allMatches(line.translation)
                      .map((match) => match.start)
                      .toList(),
            child: TextFormField(
              scrollController: _translationScroll,
              controller: _translationController,
              style: editorStyle,
              focusNode: _translationFocus,
              minLines: line.isDialogue && !widget.fixedFrame ? 2 : 1,
              // Wrapped display lines can exceed the explicit newline limit.
              maxLines: singleLineField
                  ? 1
                  : widget.fixedFrame
                  ? null
                  : StoryLine.maxTranslationLines,
              keyboardType: line.isDialogue
                  ? TextInputType.multiline
                  : TextInputType.text,
              inputFormatters: [
                TextInputFormatter.withFunction((previous, next) {
                  if (!next.composing.isCollapsed) return next;
                  final lines = StoryLine.textLineCount(next.text);
                  if (lines <= lineLimit ||
                      lines <= StoryLine.textLineCount(line.translation)) {
                    return next;
                  }
                  if (!_lineLimitRejected) {
                    setState(() => _lineLimitRejected = true);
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
                if (StoryLine.textLineCount(text) > lineLimit &&
                    StoryLine.textLineCount(text) >
                        StoryLine.textLineCount(line.translation)) {
                  return;
                }
                if (!_translationEdited) {
                  onEditStart();
                  _translationEdited = true;
                }
                if (_lineLimitRejected) {
                  setState(() => _lineLimitRejected = false);
                }
                line.translation = text;
                onChanged();
              },
              decoration: editDecoration(
                line.isDialogue
                    ? UiText.translationDocument2
                    : UiText.editorLineCard30,
                errorText: _lineLimitRejected
                    ? uiMessages.editorLineCard31('$lineLimit')
                    : null,
              ),
            ),
          ),
          if (line.translation.isNotEmpty || !check.isValid)
            const SizedBox(height: 8),
          if (line.translation.isNotEmpty)
            Text(
              uiMessages.editorLineCard32(
                longest,
                '${line.translation.characters.length}',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (!check.isValid)
            Text(
              check.messages.join(' · '),
              style: TextStyle(color: colorScheme.onSurface),
            ),
        ],
      ),
    );
    final card = Card(
      color: background,
      margin: widget.fixedFrame
          ? EdgeInsets.zero
          : const EdgeInsets.only(bottom: 12),
      clipBehavior: widget.fixedFrame ? Clip.antiAlias : Clip.none,
      child: widget.fixedFrame
          ? SingleChildScrollView(
              primary: false,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: content,
            )
          : content,
    );
    return Focus(
      onFocusChange: widget.onFocusChanged,
      child: widget.fixedFrame
          ? card
          : Builder(
              builder: (context) => TapRegion(
                onTapOutside: (_) {
                  final focus = Focus.of(context);
                  if (focus.hasFocus) focus.unfocus();
                },
                child: card,
              ),
            ),
    );
  }
}

class _ReadingSection extends StatelessWidget {
  const _ReadingSection({
    required this.title,
    required this.compact,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final bool compact;
  final Color background;
  final Color foreground;
  final IconData icon;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final hasActions = actions.isNotEmpty;
    final horizontalPadding = compact ? 8.0 : 12.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        hasActions ? 0 : 10,
        horizontalPadding,
        10,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasActions)
                Expanded(
                  flex: 2,
                  child: TextButtonTheme(
                    data: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (final action in actions) Flexible(child: action),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (!hasActions) const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}
