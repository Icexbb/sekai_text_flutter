part of 'editor_page.dart';

extension _EditorFiles on _EditorPageState {
  Future<void> _pickScript() => _loadScript(FileService.pickTextFile);

  Future<void> _loadScript(
    Future<PickedTextFile?> Function() read, {
    bool requireEvents = false,
  }) async {
    if (_busy) return;
    _update(() => _busy = true);
    try {
      final picked = await read();
      if (!mounted || picked == null) return;
      final script = ScriptDocument.fromJsonText(picked.name, picked.content);
      if (requireEvents && script.lines.isEmpty) {
        throw FormatException(UiText.editorFiles1);
      }
      await widget.onScriptChanged(script);
      _update(
        () => _message = uiMessages.editorFiles2('${script.lines.length}'),
      );
    } on ProjectSwitchBlocked {
      // The current project's recovery dialog already handled the failure.
    } catch (error, stackTrace) {
      unawaited(
        ErrorLogService.record(error, stackTrace, operation: 'script.open'),
      );
      if (mounted) _update(() => _message = uiMessages.editorFiles3('$error'));
    } finally {
      if (mounted) _update(() => _busy = false);
    }
  }

  Future<void> _pickTranslation({required bool reference}) =>
      _loadTranslation(FileService.pickTextFile, reference: reference);

  Future<void> _loadTranslation(
    Future<PickedTextFile?> Function() read, {
    required bool reference,
    bool requireMatch = false,
  }) async {
    if (_busy) return;
    final script = widget.script;
    if (script == null) {
      _update(() => _message = UiText.editorFiles4);
      return;
    }
    _update(() => _busy = true);
    try {
      final picked = await read();
      if (!mounted || picked == null || widget.script != script) return;
      if (requireMatch) {
        final preview = TranslationDocument.applyTo(
          script.copy(),
          picked.content,
          asReference: reference,
        );
        if (preview.importedCount == 0 || preview.hasIssues) {
          throw FormatException(
            preview.importedCount == 0
                ? UiText.editorFiles5
                : uiMessages.editorFiles6(
                    '${preview.sourceCount}',
                    '${preview.importedCount}',
                    '${preview.typeMismatchCount}',
                  ),
          );
        }
      }
      final hasExisting = reference
          ? script.lines.any(
                  (line) =>
                      line.hasReferenceBody || line.referenceSpeaker.isNotEmpty,
                ) ||
                script.referenceExtras.isNotEmpty
          : script.lines.any(
                  (line) =>
                      line.translation.isNotEmpty ||
                      line.speakerTranslation.isNotEmpty,
                ) ||
                script.translationExtras.isNotEmpty;
      if (hasExisting && !await _confirmReplaceTranslation(reference)) return;
      if (!mounted || widget.script != script) return;
      final report = TranslationDocument.applyTo(
        script,
        picked.content,
        asReference: reference,
        beforeApply: _recordHistory,
      );
      if (!reference) {
        _captureLoadedTranslation(imported: true);
        _saveTranslationWorkspace();
      }
      widget.onEdited?.call(script);
      _update(() => _message = report.summary);
    } catch (error, stackTrace) {
      unawaited(
        ErrorLogService.record(
          error,
          stackTrace,
          operation: 'translation.import',
        ),
      );
      if (mounted) _update(() => _message = uiMessages.editorFiles7('$error'));
    } finally {
      if (mounted) _update(() => _busy = false);
    }
  }

  Future<bool> _confirmReplaceTranslation(bool reference) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reference ? UiText.appShell19 : UiText.appShell20),
        content: Text(reference ? UiText.editorFiles8 : UiText.editorFiles9),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(UiText.appShell23),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _export({bool share = false}) async {
    final script = widget.script;
    if (script == null || _busy) return;
    final unavailable = script.translationV2UnavailableReason;
    var format =
        unavailable != null && _exportFormat == TranslationExportFormat.v2
        ? TranslationExportFormat.legacy
        : _exportFormat;
    final formats = {
      if (unavailable == null) TranslationExportFormat.v2: UiText.editorFiles10,
      TranslationExportFormat.legacy: UiText.editorFiles11,
      TranslationExportFormat.legacyWithoutMarkers: UiText.editorFiles12,
    };
    final untranslated = script.lines
        .where((line) => line.isUntranslated)
        .length;
    final empty = script.lines
        .where(
          (line) => line.bodyState == TranslationBodyState.intentionallyEmpty,
        )
        .length;
    final problems = script.lines
        .where(
          (line) =>
              !validateLine(line, rules: _translationRules).isValid ||
              line.needsReview,
        )
        .length;
    final extras =
        script.translationExtras.length + script.referenceExtras.length;
    final base = '${script.exportStem}_zh';
    final existing = RegExp(r'^【([^】]+)】').firstMatch(base);
    final stem = existing == null ? base : base.substring(existing.end);
    var label = existing?.group(1) ?? '';
    var title = '';
    String fileName() {
      final custom = title.trim().replaceFirst(
        RegExp(r'(?:\.txt|[. ])+$', caseSensitive: false),
        '',
      );
      final prefix = label.isEmpty ? '' : '【$label】';
      return FileService.sanitizeFileName(
        '$prefix${custom.isEmpty ? stem : custom}.txt',
      );
    }

    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(share ? UiText.editorFiles13 : UiText.editorFiles14),
          scrollable: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(uiMessages.editorFiles15('$untranslated', '$empty')),
              Text(
                uiMessages.editorFiles16(
                  '$problems',
                  extras == 0 ? '' : uiMessages.editorFiles17('$extras'),
                ),
              ),
              if (format != TranslationExportFormat.v2 && empty > 0)
                Text(UiText.editorFiles18),
              if (unavailable != null) Text(unavailable),
              for (final option in formats.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.value),
                  selected: format == option.key,
                  trailing: format == option.key
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => refresh(() => format = option.key),
                ),
              Wrap(
                spacing: 6,
                children: [
                  for (final tag in [
                    '',
                    SourceText.editorFiles19,
                    SourceText.editorFiles20,
                    SourceText.editorFiles21,
                  ])
                    ChoiceChip(
                      label: Text(
                        tag.isEmpty ? UiText.editorFiles22 : localizeLabel(tag),
                      ),
                      selected: tag == label,
                      onSelected: (_) => refresh(() => label = tag),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  labelText: UiText.editorFiles23,
                  hintText: stem,
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                ),
                textInputAction: TextInputAction.done,
                onChanged: (value) => refresh(() => title = value),
              ),
              const SizedBox(height: 8),
              Text(fileName()),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(UiText.appShell14),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(share ? UiText.editorFiles24 : UiText.editorFiles25),
            ),
          ],
        ),
      ),
    );
    if (!mounted || accepted != true || widget.script != script || _busy) {
      return;
    }
    _exportFormat = format;
    _saveTranslationWorkspace();
    _update(() => _busy = true);
    try {
      final content = format == TranslationExportFormat.v2
          ? TranslationDocument.exportV2(script)
          : TranslationDocument.export(
              script,
              saveLineBreakMarkers: format == TranslationExportFormat.legacy,
            );
      if (share) {
        await FileService.shareTextFile(fileName: fileName(), content: content);
        if (mounted) _update(() => _message = UiText.editorFiles26);
      } else {
        final path = await FileService.saveTextFile(
          fileName: fileName(),
          content: content,
        );
        if (mounted) {
          _update(
            () => _message = path == null
                ? UiText.appShell32
                : UiText.editorFiles27,
          );
        }
      }
    } catch (error, stackTrace) {
      unawaited(
        ErrorLogService.record(
          error,
          stackTrace,
          operation: share ? 'translation.share' : 'translation.export',
        ),
      );
      if (mounted) {
        _update(
          () => _message = uiMessages.downloadFileActions26(
            share ? UiText.editorFiles28 : UiText.editorFiles29,
            '$error',
          ),
        );
      }
    } finally {
      if (mounted) _update(() => _busy = false);
    }
  }

  Future<void> _playVoice(String voiceId, double volume) async {
    final script = widget.script;
    if (script == null) return;
    await VoicePlaybackService.toggle(
      voiceId,
      scenarioId: script.scenarioId,
      scriptName: script.name,
      volume: volume,
    );
  }

  Future<void> _exportIssueReport() async {
    final script = widget.script;
    if (script == null) {
      _update(() => _message = UiText.editorFiles4);
      return;
    }
    final issues = script.lines.where((line) {
      return !validateLine(line, rules: _translationRules).isValid ||
          line.mismatch ||
          line.hasReferenceDifference;
    }).toList();
    final buffer = StringBuffer()
      ..writeln(UiText.editorFiles30)
      ..writeln(uiMessages.editorFiles31(script.name))
      ..writeln(uiMessages.editorFiles32('${issues.length}'))
      ..writeln(uiMessages.editorFiles33('${script.referenceExtras.length}'))
      ..writeln(uiMessages.editorFiles34('${script.translationExtras.length}'))
      ..writeln();
    for (final line in issues) {
      final check = validateLine(line, rules: _translationRules);
      buffer
        ..writeln(
          uiMessages.editorFiles35('${line.sourceIndex + 1}', line.label),
        )
        ..writeln(
          uiMessages.editorFiles36(line.sourceText.replaceAll('\n', r'\N')),
        )
        ..writeln(
          uiMessages.editorFiles37(line.translation.replaceAll('\n', r'\N')),
        )
        ..writeln(
          uiMessages.editorFiles38(line.reference.replaceAll('\n', r'\N')),
        )
        ..writeln(
          uiMessages.editorFiles39(
            [
              ...check.messages,
              if (line.mismatch) UiText.editorFiles40,
              if (line.hasReferenceDifference) UiText.editorFiles41,
            ].join('；'),
          ),
        )
        ..writeln();
    }
    if (script.referenceExtras.isNotEmpty) {
      buffer
        ..writeln(UiText.editorFiles42)
        ..writeln(script.referenceExtras.join('\n'))
        ..writeln();
    }
    if (script.translationExtras.isNotEmpty) {
      buffer
        ..writeln(UiText.editorFiles43)
        ..writeln(script.translationExtras.join('\n'))
        ..writeln();
    }
    final path = await FileService.saveTextFile(
      fileName: '${script.exportStem}_proofread_report.txt',
      content: buffer.toString().trimRight(),
      dialogTitle: UiText.editorFiles44,
    );
    if (mounted) {
      _update(
        () =>
            _message = path == null ? UiText.appShell32 : UiText.editorFiles45,
      );
    }
  }
}
