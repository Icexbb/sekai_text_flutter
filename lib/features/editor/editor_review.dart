part of 'editor_page.dart';

extension _EditorReview on _EditorPageState {
  Future<void> _showReplaceDialog() async {
    final script = widget.script;
    if (script == null) return;
    final findController = TextEditingController();
    final replaceController = TextEditingController();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('批量替换译文'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: findController,
              autofocus: true,
              decoration: const InputDecoration(labelText: '查找内容'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: replaceController,
              decoration: const InputDecoration(labelText: '替换为'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, [
              findController.text,
              replaceController.text,
            ]),
            child: const Text('替换'),
          ),
        ],
      ),
    );
    findController.dispose();
    replaceController.dispose();
    if (result == null || result.isEmpty || !mounted) return;
    final find = result[0];
    if (find.isEmpty) {
      _update(() => _message = '查找内容不能为空');
      return;
    }
    _recordHistory();
    final count = script.replaceTranslations(find, result[1]);
    widget.onEdited?.call(script);
    _update(() => _message = count == 0 ? '没有找到匹配译文' : '已替换 $count 处译文');
  }

  Future<void> _clearTranslations() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空全部译文？'),
        content: const Text('此操作会清空当前项目的全部译文，但可以使用撤销恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.clearTranslations();
    widget.onEdited?.call(script);
    _update(() => _message = count == 0 ? '当前没有译文' : '已清空 $count 行译文');
  }

  Future<void> _clearReference() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除校对参考？'),
        content: const Text('会移除参考译文、参考角色名和多余参考行；当前译文不会改变。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.clearReferences();
    widget.onEdited?.call(script);
    _update(() => _message = count == 0 ? '当前没有校对参考' : '已清除 $count 条校对参考');
  }

  Future<void> _fillSourceTranslations() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('用原文填充译文？'),
        content: const Text('会覆盖当前译文和角色译名，填充后的内容可以使用撤销恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('填充'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.fillSourceTranslations();
    widget.onEdited?.call(script);
    _update(() => _message = count == 0 ? '原文已经填充' : '已用原文填充 $count 行');
  }

  void _normalizeTranslations() {
    final script = widget.script;
    if (script == null) return;
    _recordHistory();
    final count = script.normalizeTranslations();
    widget.onEdited?.call(script);
    _update(() => _message = count == 0 ? '没有需要规范的对白标点' : '已规范 $count 行对白');
  }

  bool _needsReview(StoryLine line) =>
      line.mismatch ||
      line.hasReferenceDifference ||
      (line.reference.isNotEmpty && !line.proofread);

  Future<void> _showIssues() async {
    final script = widget.script;
    if (script == null) return;
    final issues = <MapEntry<StoryLine, List<String>>>[];
    for (final line in script.lines) {
      final check = validateLine(line);
      final messages = [
        ...check.messages,
        if (line.mismatch) '角色/顺序不一致',
        if (line.hasReferenceDifference) '与参考译文不同',
        if (line.reference.isNotEmpty && !line.proofread) '尚未确认',
      ];
      if (messages.isNotEmpty) issues.add(MapEntry(line, messages));
    }
    final extraGroups = {
      if (script.translationExtras.isNotEmpty)
        '译文多出条目': script.translationExtras,
      if (script.referenceExtras.isNotEmpty) '校对文件多出条目': script.referenceExtras,
    }.entries.toList();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('检查结果（${issues.length} 行）'),
        content: SizedBox(
          width: 520,
          height: MediaQuery.sizeOf(context).height * 0.58,
          child: issues.isEmpty && extraGroups.isEmpty
              ? const Center(child: Text('没有发现问题'))
              : ListView.builder(
                  itemCount: issues.length + extraGroups.length,
                  itemBuilder: (context, index) {
                    if (index < extraGroups.length) {
                      final group = extraGroups[index];
                      return ExpansionTile(
                        title: Text('${group.key} · ${group.value.length}'),
                        children: [
                          for (final text in group.value)
                            ListTile(title: Text(text)),
                        ],
                      );
                    }
                    final entry = issues[index - extraGroups.length];
                    return ListTile(
                      dense: true,
                      title: Text(
                        '第 ${entry.key.sourceIndex + 1} 行 · ${entry.key.label}',
                      ),
                      subtitle: Text(entry.value.join('；')),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  List<StoryLine> _visibleLines(ScriptDocument script) {
    final query = _search.trim().toLowerCase();
    final hasReference = script.lines.any((line) => line.reference.isNotEmpty);
    return script.lines.where((line) {
      if (identical(line, _editingLine)) return true;
      final matchesQuery =
          query.isEmpty ||
          '${line.speaker} ${line.speakerTranslation} ${line.reference} '
                  '${line.sourceText} ${line.translation}'
              .toLowerCase()
              .contains(query);
      final differs = !_onlyDiff || _needsReview(line);
      final problem =
          !_onlyProblems || !validateLine(line).isValid || _needsReview(line);
      final untranslated = !_onlyUntranslated || line.isUntranslated;
      final scene = !_sceneOnly || !line.isDialogue;
      final speaker = _speakerFilter == null || line.speaker == _speakerFilter;
      final mode = switch (_editorMode) {
        _EditorMode.translate => true,
        _EditorMode.proofread =>
          !hasReference ||
              line.reference.isNotEmpty ||
              line.mismatch ||
              line.hasReferenceDifference,
        _EditorMode.agreement => !hasReference || _needsReview(line),
      };
      return matchesQuery &&
          differs &&
          problem &&
          untranslated &&
          scene &&
          speaker &&
          mode;
    }).toList();
  }

  List<String> _speakers(ScriptDocument script) {
    final names = <String>{
      for (final line in script.lines)
        if (line.isDialogue) line.speaker,
    }.toList()..sort();
    return names;
  }

  void _confirmAllReference() {
    final script = widget.script;
    if (script == null) return;
    final pending = script.lines
        .where((line) => line.reference.isNotEmpty && !line.proofread)
        .toList();
    if (pending.isNotEmpty) _recordHistory();
    var count = 0;
    for (final line in pending) {
      line.proofread = true;
      count++;
    }
    widget.onEdited?.call(script);
    _update(() => _message = count == 0 ? '没有待确认的参考行' : '已确认 $count 行');
  }

  void _insertLineAfter(StoryLine line) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    script.insertDialogueAfter(index);
    widget.onEdited?.call(script);
    _update(() => _message = '已在第 ${index + 1} 行后新增对话');
  }

  Future<void> _removeLine(StoryLine line) async {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除事件？'),
        content: Text('将删除第 ${index + 1} 行“${line.label}”及其当前译文。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    script.removeLineAt(index);
    widget.onEdited?.call(script);
    _update(() => _message = '已删除事件');
  }

  void _mergeLine(StoryLine line) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    if (!script.mergeLineWithNext(index)) {
      _update(() => _message = '只能合并相邻且角色相同的事件');
      return;
    }
    widget.onEdited?.call(script);
    _update(() => _message = '已合并当前事件与下一事件');
  }

  void _moveLine(StoryLine line, int offset) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    if (!script.moveLine(index, offset)) {
      _update(() => _message = offset < 0 ? '已经是第一行' : '已经是最后一行');
      return;
    }
    widget.onEdited?.call(script);
    _update(() => _message = offset < 0 ? '已上移当前事件' : '已下移当前事件');
  }

  Future<void> _showBatchReorder(ScriptDocument script) async {
    final selected = <StoryLine>{};
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, dialogSetState) {
          void moveSelected(int offset) {
            if (!script.moveLines(selected, offset)) {
              _update(
                () => _message = offset < 0 ? '所选事件无法继续上移' : '所选事件无法继续下移',
              );
              return;
            }
            widget.onEdited?.call(script);
            dialogSetState(() {});
            _update(() => _message = offset < 0 ? '已批量上移所选事件' : '已批量下移所选事件');
          }

          return AlertDialog(
            title: Text('批量重排（已选 ${selected.length} 行）'),
            content: SizedBox(
              width: 460,
              height: MediaQuery.sizeOf(context).height * 0.58,
              child: ListView.builder(
                itemCount: script.lines.length,
                itemBuilder: (context, index) {
                  final line = script.lines[index];
                  return CheckboxListTile(
                    key: ObjectKey(line),
                    dense: true,
                    value: selected.contains(line),
                    onChanged: (value) {
                      if (value == true) {
                        selected.add(line);
                      } else {
                        selected.remove(line);
                      }
                      dialogSetState(() {});
                    },
                    secondary: Text('${index + 1}'),
                    title: Text('${line.label} · ${line.sourceText}'),
                    subtitle: line.translation.isEmpty
                        ? null
                        : Text(line.translation),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: selected.isEmpty ? null : () => moveSelected(-1),
                child: const Text('上移所选'),
              ),
              TextButton(
                onPressed: selected.isEmpty ? null : () => moveSelected(1),
                child: const Text('下移所选'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('完成'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showSpeakerStats(ScriptDocument script) async {
    final stats = <String, _SpeakerStat>{};
    for (final line in script.lines.where((line) => line.isDialogue)) {
      final stat = stats.putIfAbsent(line.speaker, _SpeakerStat.new);
      stat.lines++;
      stat.translated += line.translation.trim().isEmpty ? 0 : 1;
      stat.characters += line.translation.replaceAll('\n', '').length;
    }
    final rows = stats.entries.toList()
      ..sort((a, b) => b.value.characters.compareTo(a.value.characters));
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('角色统计'),
        content: SizedBox(
          width: 420,
          child: rows.isEmpty
              ? const Text('暂无角色对话')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final entry = rows[index];
                    final stat = entry.value;
                    return ListTile(
                      dense: true,
                      title: Text(entry.key),
                      subtitle: Text(
                        '${stat.translated}/${stat.lines} 行已翻译 · ${stat.characters} 字',
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}
