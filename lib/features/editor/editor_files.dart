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
        throw const FormatException('文件没有可载入的剧本事件');
      }
      await widget.onScriptChanged(script);
      _update(() => _message = '已加载 ${script.lines.length} 个剧本事件');
    } on ProjectSwitchBlocked {
      // The current project's recovery dialog already handled the failure.
    } catch (error) {
      if (mounted) _update(() => _message = '读取剧本失败：$error');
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
      _update(() => _message = '请先加载剧本 JSON');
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
                ? '没有可载入的翻译条目'
                : '翻译条目与剧本不匹配（原稿 ${preview.sourceCount} 行，'
                      '文件 ${preview.importedCount} 行，'
                      '类型不一致 ${preview.typeMismatchCount} 行）',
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
    } catch (error) {
      if (mounted) _update(() => _message = '读取翻译文件失败：$error');
    } finally {
      if (mounted) _update(() => _busy = false);
    }
  }

  Future<bool> _confirmReplaceTranslation(bool reference) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reference ? '替换校对参考？' : '替换当前译文？'),
        content: Text(
          reference ? '当前校对参考、参考角色名和多余行将被新文件替换。' : '当前译文、角色译名和多余行将被新文件替换。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('继续'),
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
      if (unavailable == null) TranslationExportFormat.v2: 'TXT v2（推荐）',
      TranslationExportFormat.legacy: r'旧 TXT（保留 \N）',
      TranslationExportFormat.legacyWithoutMarkers: r'旧 TXT（不保存 \N）',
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
    final base =
        '${script.name.replaceFirst(RegExp(r'\.(?:json|asset)$', caseSensitive: false), '')}_zh';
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
          title: Text(share ? '分享译文' : '导出译文'),
          scrollable: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('未译回退 $untranslated 条 · 有意留空 $empty 条'),
              Text('有提示 $problems 条${extras == 0 ? '' : ' · 多余条目 $extras 条'}'),
              if (format != TranslationExportFormat.v2 && empty > 0)
                const Text('旧 TXT 会将有意留空的正文回退为原文。'),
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
                  for (final tag in const ['', '翻译', '校对', '合意'])
                    ChoiceChip(
                      label: Text(tag.isEmpty ? '无标签' : tag),
                      selected: tag == label,
                      onSelected: (_) => refresh(() => label = tag),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  labelText: '导出标题',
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
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(share ? '继续分享' : '继续导出'),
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
        if (mounted) _update(() => _message = '已打开系统分享面板');
      } else {
        final path = await FileService.saveTextFile(
          fileName: fileName(),
          content: content,
        );
        if (mounted) {
          _update(() => _message = path == null ? '已取消导出' : '已导出译文 TXT');
        }
      }
    } catch (error) {
      if (mounted) _update(() => _message = '${share ? '分享' : '导出'}失败：$error');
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
      _update(() => _message = '请先加载剧本 JSON');
      return;
    }
    final issues = script.lines.where((line) {
      return !validateLine(line, rules: _translationRules).isValid ||
          line.mismatch ||
          line.hasReferenceDifference;
    }).toList();
    final buffer = StringBuffer()
      ..writeln('Sekai Text 校对问题报告')
      ..writeln('剧本：${script.name}')
      ..writeln('问题行：${issues.length}')
      ..writeln('参考文件多出：${script.referenceExtras.length} 行')
      ..writeln('当前译文多出：${script.translationExtras.length} 行')
      ..writeln();
    for (final line in issues) {
      final check = validateLine(line, rules: _translationRules);
      buffer
        ..writeln('第 ${line.sourceIndex + 1} 行 · ${line.label}')
        ..writeln('原文：${line.sourceText.replaceAll('\n', r'\N')}')
        ..writeln('译文：${line.translation.replaceAll('\n', r'\N')}')
        ..writeln('参考：${line.reference.replaceAll('\n', r'\N')}')
        ..writeln(
          '问题：${[...check.messages, if (line.mismatch) '角色/顺序不一致', if (line.hasReferenceDifference) '与参考译文不同'].join('；')}',
        )
        ..writeln();
    }
    if (script.referenceExtras.isNotEmpty) {
      buffer
        ..writeln('校对文件多余行：')
        ..writeln(script.referenceExtras.join('\n'))
        ..writeln();
    }
    if (script.translationExtras.isNotEmpty) {
      buffer
        ..writeln('当前译文多余行：')
        ..writeln(script.translationExtras.join('\n'))
        ..writeln();
    }
    final path = await FileService.saveTextFile(
      fileName:
          '${script.name.replaceAll(RegExp(r'\.json$'), '')}_proofread_report.txt',
      content: buffer.toString().trimRight(),
      dialogTitle: '导出校对问题报告',
    );
    if (mounted) {
      _update(() => _message = path == null ? '已取消导出' : '已导出校对问题报告');
    }
  }
}
