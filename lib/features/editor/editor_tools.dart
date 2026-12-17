part of 'editor_page.dart';

extension _EditorTools on _EditorPageState {
  Future<void> _showEditorFilters(ScriptDocument script) async {
    final hasFlashbacks = script.lines.any(
      (line) => _flashbacks?.originsOf(line).isNotEmpty ?? false,
    );
    await showWorkspaceSheet<void>(
      context,
      title: UiText.editorPage20,
      children: [
        StatefulBuilder(
          builder: (sheetContext, refreshSheet) {
            void update(VoidCallback change) {
              if (!mounted || widget.script != script) return;
              _update(change);
              refreshSheet(() {});
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final mode in _EditorMode.values)
                      ChoiceChip(
                        label: Text(mode.label),
                        selected: _editorMode == mode,
                        onSelected: (_) => update(() => _editorMode = mode),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(UiText.editorTools1),
                  value: _onlyUntranslated,
                  onChanged: (value) => update(() => _onlyUntranslated = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(UiText.editorTools2),
                  value: _onlyProblems,
                  onChanged: (value) => update(() => _onlyProblems = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(UiText.editorTools3),
                  value: _onlyDiff,
                  onChanged: (value) => update(() => _onlyDiff = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(UiText.editorTools4),
                  value: _sceneOnly,
                  onChanged: (value) => update(() {
                    _sceneOnly = value;
                    if (value) _speakerFilter = null;
                  }),
                ),
                if (hasFlashbacks)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(UiText.editorTools5),
                    value: _onlyFlashbacks,
                    onChanged: (value) => update(() => _onlyFlashbacks = value),
                  ),
                DropdownButtonFormField<String>(
                  key: ValueKey(_speakerFilter),
                  initialValue: _speakerFilter ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: UiText.catalogFilters2,
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text(UiText.catalogFilters3),
                    ),
                    for (final name in _speakers(script))
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  onChanged: (value) => update(() {
                    _speakerFilter = value == null || value.isEmpty
                        ? null
                        : value;
                    if (_speakerFilter != null) _sceneOnly = false;
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () =>
                          update(() => _resetLineFilters(clearSearch: false)),
                      child: const Text(UiText.editorTools6),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text(UiText.editorReview45),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _showImportActions() async {
    await showWorkspaceActions(
      context,
      title: UiText.editorPage12,
      actions: [
        (Icons.folder_open, UiText.editorTools7, _pickScript),
        (
          Icons.translate,
          UiText.editorTools8,
          () => _pickTranslation(reference: false),
        ),
        (
          Icons.compare_arrows,
          UiText.editorTools9,
          () => _pickTranslation(reference: true),
        ),
      ],
    );
  }

  void _setTranslationSync(TranslationSyncOptions options) {
    _translationSync = options;
    widget.onTranslationSyncChanged?.call(options);
  }

  Future<void> _showInputOptions() => showWorkspaceSheet<void>(
    context,
    title: UiText.editorTools10,
    children: [
      StatefulBuilder(
        builder: (context, refresh) {
          void update(VoidCallback change) {
            if (!mounted) return;
            _update(change);
            _saveTranslationWorkspace();
            refresh(() {});
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<double>(
                initialValue: _editorTextScale,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: UiText.editorTools11,
                ),
                items: [
                  for (final scale in {
                    ...[1.0, 1.15, 1.3, 1.5],
                    _editorTextScale,
                  })
                    DropdownMenuItem(
                      value: scale,
                      child: Text('${(scale * 100).round()}%'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) update(() => _editorTextScale = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<EditorNewlineMarker>(
                initialValue: _newlineMarker,
                decoration: const InputDecoration(
                  labelText: UiText.editorTools12,
                ),
                items: [
                  for (final marker in EditorNewlineMarker.values)
                    DropdownMenuItem(value: marker, child: Text(marker.label)),
                ],
                onChanged: (value) {
                  if (value != null) update(() => _newlineMarker = value);
                },
              ),
            ],
          );
        },
      ),
    ],
  );

  Future<void> _showComparisonOptions() async {
    await showWorkspaceSheet<void>(
      context,
      title: UiText.editorTools13,
      children: [
        StatefulBuilder(
          builder: (context, refresh) {
            void update(VoidCallback change) {
              if (!mounted) return;
              _update(change);
              refresh(() {});
              _saveTranslationWorkspace();
            }

            return Column(
              children: [
                SwitchListTile(
                  title: const Text(UiText.editorTools14),
                  value: _translationSync.scenes,
                  onChanged: (value) => update(
                    () => _setTranslationSync((
                      scenes: value,
                      speakers: _translationSync.speakers,
                    )),
                  ),
                ),
                SwitchListTile(
                  title: const Text(UiText.editorTools15),
                  value: _translationSync.speakers,
                  onChanged: (value) => update(
                    () => _setTranslationSync((
                      scenes: _translationSync.scenes,
                      speakers: value,
                    )),
                  ),
                ),
                SwitchListTile(
                  title: const Text(UiText.editorTools16),
                  value: _autoNormalize,
                  onChanged: (value) => update(() => _autoNormalize = value),
                ),
                SwitchListTile(
                  title: const Text(UiText.editorTools17),
                  value: _showReference,
                  onChanged: (value) => update(() => _showReference = value),
                ),
                SwitchListTile(
                  title: const Text(UiText.editorTools18),
                  secondary: Icon(
                    Icons.horizontal_rule,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                  value: _highlightReference,
                  onChanged: _showReference
                      ? (value) => update(() => _highlightReference = value)
                      : null,
                ),
                SwitchListTile(
                  title: const Text(UiText.editorTools19),
                  value: _showLoadedTranslation,
                  onChanged: (value) =>
                      update(() => _showLoadedTranslation = value),
                ),
                SwitchListTile(
                  title: const Text(UiText.editorTools20),
                  secondary: Icon(
                    Icons.horizontal_rule,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  value: _highlightModified,
                  onChanged: (value) =>
                      update(() => _highlightModified = value),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _showSaveActions() => showWorkspaceActions(
    context,
    title: UiText.editorTools21,
    actions: [
      if (widget.onSaveProject case final save?)
        (Icons.save_outlined, UiText.editorTools22, save),
      (Icons.ios_share, UiText.editorFiles14, () => _export()),
      (Icons.share_outlined, UiText.editorFiles13, () => _export(share: true)),
      (Icons.description_outlined, UiText.editorTools23, _exportIssueReport),
    ],
  );

  Future<void> _showEditorTools(ScriptDocument script) async {
    await showWorkspaceActions(
      context,
      title: UiText.editorPage11,
      actions: [
        (
          Icons.visibility_outlined,
          UiText.editorTools13,
          _showComparisonOptions,
        ),
        (Icons.text_fields, UiText.editorTools10, _showInputOptions),
        (Icons.fact_check_outlined, UiText.editorTools24, _showIssues),
        (Icons.rule, UiText.editorTools25, _showTranslationRules),
        (
          Icons.bar_chart,
          UiText.editorReview46,
          () => _showSpeakerStats(script),
        ),
        (Icons.find_replace, UiText.editorReview1, _showReplaceDialog),
        (Icons.language, UiText.editorTools26, _fillSourceTranslations),
        (
          Icons.auto_fix_high_outlined,
          UiText.editorTools27,
          _normalizeTranslations,
        ),
        if (script.lines.length >= 2)
          (
            Icons.reorder,
            UiText.editorTools28,
            () => _showBatchReorder(script),
          ),
        if (script.lines.any(
              (line) =>
                  line.hasReferenceBody ||
                  line.referenceSpeaker.isNotEmpty ||
                  line.referenceMismatch,
            ) ||
            script.referenceExtras.isNotEmpty)
          (Icons.clear_outlined, UiText.editorTools29, _clearReference),
        (Icons.delete_outline, UiText.editorTools30, _clearTranslations),
      ],
    );
  }
}
