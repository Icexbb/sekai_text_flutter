part of 'editor_page.dart';

extension _EditorTools on _EditorPageState {
  Future<void> _showEditorFilters(ScriptDocument script) async {
    final hasFlashbacks = script.lines.any(
      (line) => _flashbacks?.originsOf(line).isNotEmpty ?? false,
    );
    await showWorkspaceSheet<void>(
      context,
      title: '筛选与工作模式',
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
                    FilterChip(
                      label: const Text('逐卡编辑'),
                      selected: _cardLayout,
                      onSelected: (value) {
                        if (!mounted || widget.script != script) return;
                        _setCardLayout(script, value);
                        refreshSheet(() {});
                      },
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看未翻译'),
                  value: _onlyUntranslated,
                  onChanged: (value) => update(() => _onlyUntranslated = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看问题'),
                  value: _onlyProblems,
                  onChanged: (value) => update(() => _onlyProblems = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看差异'),
                  value: _onlyDiff,
                  onChanged: (value) => update(() => _onlyDiff = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('只看场景'),
                  value: _sceneOnly,
                  onChanged: (value) => update(() {
                    _sceneOnly = value;
                    if (value) _speakerFilter = null;
                  }),
                ),
                if (hasFlashbacks)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('只看疑似闪回'),
                    value: _onlyFlashbacks,
                    onChanged: (value) => update(() => _onlyFlashbacks = value),
                  ),
                DropdownButtonFormField<String>(
                  key: ValueKey(_speakerFilter),
                  initialValue: _speakerFilter ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '角色'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('全部角色')),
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
                      child: const Text('重置'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('完成'),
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
      title: '导入',
      actions: [
        (Icons.folder_open, '打开其他剧本', _pickScript),
        (Icons.translate, '导入译文', () => _pickTranslation(reference: false)),
        (
          Icons.compare_arrows,
          '导入校对文件',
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
    title: '字号与录入',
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
                decoration: const InputDecoration(labelText: '编辑区字号'),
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
                decoration: const InputDecoration(labelText: '正文换行标记'),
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
      title: '显示与比较',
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
                  title: const Text('同步相同场景译文'),
                  value: _translationSync.scenes,
                  onChanged: (value) => update(
                    () => _setTranslationSync((
                      scenes: value,
                      speakers: _translationSync.speakers,
                    )),
                  ),
                ),
                SwitchListTile(
                  title: const Text('同步相同说话人译名'),
                  value: _translationSync.speakers,
                  onChanged: (value) => update(
                    () => _setTranslationSync((
                      scenes: _translationSync.scenes,
                      speakers: value,
                    )),
                  ),
                ),
                SwitchListTile(
                  title: const Text('自动规范标点和用词'),
                  value: _autoNormalize,
                  onChanged: (value) => update(() => _autoNormalize = value),
                ),
                SwitchListTile(
                  title: const Text('显示参考译文'),
                  value: _showReference,
                  onChanged: (value) => update(() => _showReference = value),
                ),
                SwitchListTile(
                  title: const Text('高亮参考差异'),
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
                  title: const Text('高亮载入后的修改'),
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
    title: '保存与导出',
    actions: [
      if (widget.onSaveProject case final save?)
        (Icons.save_outlined, '保存到项目', save),
      (Icons.ios_share, '导出译文', () => _export()),
      (Icons.share_outlined, '分享译文', () => _export(share: true)),
      (Icons.description_outlined, '导出问题报告', _exportIssueReport),
    ],
  );

  Future<void> _showEditorTools(ScriptDocument script) async {
    await showWorkspaceActions(
      context,
      title: '编辑工具',
      actions: [
        (Icons.file_open_outlined, '导入', _showImportActions),
        (Icons.visibility_outlined, '显示与比较', _showComparisonOptions),
        (Icons.text_fields, '字号与录入', _showInputOptions),
        (Icons.fact_check_outlined, '检查问题', _showIssues),
        (Icons.rule, '检查与替换规则', _showTranslationRules),
        (Icons.bar_chart, '角色统计', () => _showSpeakerStats(script)),
        (Icons.find_replace, '批量替换译文', _showReplaceDialog),
        (Icons.language, '填充原文', _fillSourceTranslations),
        (Icons.auto_fix_high_outlined, '规范标点', _normalizeTranslations),
        if (script.lines.length >= 2)
          (Icons.reorder, '批量重排', () => _showBatchReorder(script)),
        if (script.lines.any(
              (line) =>
                  line.hasReferenceBody ||
                  line.referenceSpeaker.isNotEmpty ||
                  line.referenceMismatch,
            ) ||
            script.referenceExtras.isNotEmpty)
          (Icons.clear_outlined, '清除校对参考', _clearReference),
        (Icons.delete_outline, '清空译文', _clearTranslations),
      ],
    );
  }
}
