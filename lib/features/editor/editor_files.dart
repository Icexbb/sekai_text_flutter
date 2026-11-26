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
                      line.reference.isNotEmpty ||
                      line.referenceSpeaker.isNotEmpty,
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
    final format = await showDialog<_TranslationExportFormat>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(share ? '分享译文' : '导出译文'),
        children: [
          if (unavailable == null)
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(context, _TranslationExportFormat.v2),
              child: const Text('TXT v2（推荐）'),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(unavailable),
            ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, _TranslationExportFormat.legacy),
            child: const Text(r'旧 TXT（保留 \N）'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(
              context,
              _TranslationExportFormat.legacyWithoutMarkers,
            ),
            child: const Text(r'旧 TXT（不保存 \N）'),
          ),
        ],
      ),
    );
    if (!mounted || format == null || widget.script != script || _busy) return;
    _update(() => _busy = true);
    try {
      final content = format == _TranslationExportFormat.v2
          ? TranslationDocument.exportV2(script)
          : TranslationDocument.export(
              script,
              saveLineBreakMarkers: format == _TranslationExportFormat.legacy,
            );
      final fileName =
          '${script.name.replaceFirst(RegExp(r'\.json$'), '')}_zh.txt';
      if (share) {
        await FileService.shareTextFile(fileName: fileName, content: content);
        if (mounted) _update(() => _message = '已打开系统分享面板');
      } else {
        final path = await FileService.saveTextFile(
          fileName: fileName,
          content: content,
        );
        if (mounted) {
          _update(() => _message = path == null ? '已取消导出' : '已导出翻译文件');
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
      return !validateLine(line).isValid ||
          line.mismatch ||
          line.hasReferenceDifference ||
          (line.reference.isNotEmpty && !line.proofread);
    }).toList();
    final buffer = StringBuffer()
      ..writeln('Sekai Text 校对问题报告')
      ..writeln('剧本：${script.name}')
      ..writeln('问题行：${issues.length}')
      ..writeln('参考文件多出：${script.referenceExtras.length} 行')
      ..writeln('当前译文多出：${script.translationExtras.length} 行')
      ..writeln();
    for (final line in issues) {
      final check = validateLine(line);
      buffer
        ..writeln('第 ${line.sourceIndex + 1} 行 · ${line.label}')
        ..writeln('原文：${line.sourceText.replaceAll('\n', r'\N')}')
        ..writeln('译文：${line.translation.replaceAll('\n', r'\N')}')
        ..writeln('参考：${line.reference.replaceAll('\n', r'\N')}')
        ..writeln(
          '问题：${[...check.messages, if (line.mismatch) '角色/顺序不一致', if (line.hasReferenceDifference) '与参考译文不同', if (line.reference.isNotEmpty && !line.proofread) '尚未确认'].join('；')}',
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
