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
        title: const Text(UiText.editorReview1),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: findController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: UiText.editorReview2,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: replaceController,
              decoration: const InputDecoration(
                labelText: UiText.editorReview3,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, [
              findController.text,
              replaceController.text,
            ]),
            child: const Text(UiText.downloadPage9),
          ),
        ],
      ),
    );
    findController.dispose();
    replaceController.dispose();
    if (result == null || result.isEmpty || !mounted) return;
    final find = result[0];
    if (find.isEmpty) {
      _update(() => _message = UiText.editorReview4);
      return;
    }
    _recordHistory();
    final count = script.replaceTranslations(find, result[1]);
    widget.onEdited?.call(script);
    _update(
      () => _message = count == 0
          ? UiText.editorReview5
          : uiMessages.editorReview6('$count'),
    );
  }

  Future<void> _clearTranslations() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(UiText.editorReview7),
        content: const Text(UiText.editorReview8),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(UiText.editorReview9),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.clearTranslations();
    widget.onEdited?.call(script);
    _update(
      () => _message = count == 0
          ? UiText.editorReview10
          : uiMessages.editorReview11('$count'),
    );
  }

  Future<void> _clearReference() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(UiText.editorReview12),
        content: const Text(UiText.editorReview13),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(UiText.editorReview14),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.clearReferences();
    widget.onEdited?.call(script);
    _update(
      () => _message = count == 0
          ? UiText.editorReview15
          : uiMessages.editorReview16('$count'),
    );
  }

  Future<void> _fillSourceTranslations() async {
    final script = widget.script;
    if (script == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(UiText.editorReview17),
        content: const Text(UiText.editorReview18),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(UiText.editorReview19),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    final count = script.fillSourceTranslations();
    widget.onEdited?.call(script);
    _update(
      () => _message = count == 0
          ? UiText.editorReview20
          : uiMessages.editorReview21('$count'),
    );
  }

  void _normalizeTranslations() {
    final script = widget.script;
    if (script == null) return;
    _recordHistory();
    final count = script.normalizeTranslations(rules: _translationRules);
    widget.onEdited?.call(script);
    _update(
      () => _message = count == 0
          ? UiText.editorReview22
          : uiMessages.editorReview23('$count'),
    );
  }

  Future<void> _showIssues() async {
    final script = widget.script;
    if (script == null) return;
    final issues = <MapEntry<StoryLine, List<String>>>[];
    for (final line in script.lines) {
      final check = validateLine(line, rules: _translationRules);
      final messages = [
        ...check.messages,
        if (line.mismatch) UiText.editorFiles40,
        if (line.hasReferenceDifference) UiText.editorFiles41,
      ];
      if (messages.isNotEmpty) issues.add(MapEntry(line, messages));
    }
    final extraGroups = {
      if (script.translationExtras.isNotEmpty)
        UiText.editorReview24: script.translationExtras,
      if (script.referenceExtras.isNotEmpty)
        UiText.editorReview25: script.referenceExtras,
    }.entries.toList();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(uiMessages.editorReview26('${issues.length}')),
        content: SizedBox(
          width: 520,
          height: MediaQuery.sizeOf(context).height * 0.58,
          child: issues.isEmpty && extraGroups.isEmpty
              ? const Center(child: Text(UiText.editorReview27))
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
                        uiMessages.editorFiles35(
                          '${entry.key.sourceIndex + 1}',
                          entry.key.label,
                        ),
                      ),
                      subtitle: Text(entry.value.join('；')),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(UiText.projectSnapshot1),
          ),
        ],
      ),
    );
  }

  List<StoryLine> _visibleLines(ScriptDocument script) {
    final query = _search.trim().toLowerCase();
    final number = int.tryParse(query.replaceFirst(RegExp(r'^#'), ''));
    final hasReference = script.lines.any(
      (line) => line.hasReferenceBody || line.referenceSpeaker.isNotEmpty,
    );
    return script.lines.where((line) {
      if (identical(line, _editingLine)) return true;
      final matchesQuery =
          query.isEmpty ||
          number == line.sourceIndex + 1 ||
          '${line.label} ${line.speakerTranslation} ${line.reference} '
                  '${line.sourceText} ${line.translation}'
              .toLowerCase()
              .contains(query);
      final differs = !_onlyDiff || line.needsReview;
      final problem =
          !_onlyProblems ||
          !validateLine(line, rules: _translationRules).isValid ||
          line.needsReview;
      final untranslated = !_onlyUntranslated || line.isUntranslated;
      final scene = !_sceneOnly || !line.isDialogue;
      final flashback =
          !_onlyFlashbacks ||
          (_flashbacks?.originsOf(line).isNotEmpty ?? false);
      final speaker =
          _speakerFilter == null ||
          (line.isDialogue && line.label == _speakerFilter);
      final mode = switch (_editorMode) {
        _EditorMode.translate => true,
        _EditorMode.proofread => !hasReference || line.isReviewCandidate,
      };
      return matchesQuery &&
          differs &&
          problem &&
          untranslated &&
          scene &&
          flashback &&
          speaker &&
          mode;
    }).toList();
  }

  List<String> _speakers(ScriptDocument script) {
    final names = <String>{
      for (final line in script.lines)
        if (line.isDialogue) line.label,
    }.toList()..sort();
    return names;
  }

  void _insertLineAfter(StoryLine line) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    script.insertDialogueAfter(index);
    widget.onEdited?.call(script);
    _update(() => _message = uiMessages.editorReview28('${index + 1}'));
  }

  Future<void> _removeLine(StoryLine line) async {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(UiText.editorReview29),
        content: Text(uiMessages.editorReview30('${index + 1}', line.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(UiText.appShell14),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(UiText.downloadFileActions23),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _recordHistory();
    script.removeLineAt(index);
    widget.onEdited?.call(script);
    _update(() => _message = UiText.editorReview31);
  }

  void _mergeLine(StoryLine line) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    if (!script.mergeLineWithNext(index)) {
      _update(() => _message = UiText.editorReview32);
      return;
    }
    widget.onEdited?.call(script);
    _update(() => _message = UiText.editorReview33);
  }

  void _moveLine(StoryLine line, int offset) {
    final script = widget.script;
    if (script == null) return;
    final index = script.lines.indexOf(line);
    _recordHistory();
    if (!script.moveLine(index, offset)) {
      _update(
        () => _message = offset < 0
            ? UiText.editorReview34
            : UiText.editorReview35,
      );
      return;
    }
    widget.onEdited?.call(script);
    _update(
      () =>
          _message = offset < 0 ? UiText.editorReview36 : UiText.editorReview37,
    );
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
                () => _message = offset < 0
                    ? UiText.editorReview38
                    : UiText.editorReview39,
              );
              return;
            }
            widget.onEdited?.call(script);
            dialogSetState(() {});
            _update(
              () => _message = offset < 0
                  ? UiText.editorReview40
                  : UiText.editorReview41,
            );
          }

          return AlertDialog(
            title: Text(uiMessages.editorReview42('${selected.length}')),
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
                child: const Text(UiText.editorReview43),
              ),
              TextButton(
                onPressed: selected.isEmpty ? null : () => moveSelected(1),
                child: const Text(UiText.editorReview44),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(UiText.editorReview45),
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
      final stat = stats.putIfAbsent(line.label, _SpeakerStat.new);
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
        title: const Text(UiText.editorReview46),
        content: SizedBox(
          width: 420,
          child: rows.isEmpty
              ? const Text(UiText.editorReview47)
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
                        uiMessages.editorReview48(
                          '${stat.translated}',
                          '${stat.lines}',
                          '${stat.characters}',
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(UiText.projectSnapshot1),
          ),
        ],
      ),
    );
  }
}
