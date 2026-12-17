part of 'editor_page.dart';

extension _EditorRules on _EditorPageState {
  Future<void> _showTranslationRules() async {
    final script = widget.script;
    await showWorkspaceSheet<void>(
      context,
      title: UiText.editorRules1,
      children: [
        StatefulBuilder(
          builder: (sheetContext, refresh) {
            void update(TranslationRules rules) {
              if (!mounted ||
                  !sheetContext.mounted ||
                  script != widget.script) {
                return;
              }
              _update(() => _translationRules = rules);
              _saveTranslationWorkspace();
              refresh(() {});
            }

            void updateEntry(
              TranslationRule? original,
              TranslationRule? replacement,
            ) {
              final rules = _translationRules;
              update(
                TranslationRules(
                  defaultChecks: rules.defaultChecks,
                  defaultReplacements: rules.defaultReplacements,
                  entries: [
                    for (final rule in rules.entries)
                      if (!identical(original, rule)) rule else ?replacement,
                    if (original == null) ?replacement,
                  ],
                ),
              );
            }

            final rules = _translationRules;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  title: const Text(UiText.editorRules2),
                  value: rules.defaultChecks,
                  onChanged: (value) => update(
                    TranslationRules(
                      defaultChecks: value,
                      defaultReplacements: rules.defaultReplacements,
                      entries: rules.entries,
                    ),
                  ),
                ),
                SwitchListTile(
                  title: const Text(UiText.editorRules3),
                  value: rules.defaultReplacements,
                  onChanged: (value) => update(
                    TranslationRules(
                      defaultChecks: rules.defaultChecks,
                      defaultReplacements: value,
                      entries: rules.entries,
                    ),
                  ),
                ),
                for (final rule in rules.entries)
                  ListTile(
                    title: Text(rule.pattern),
                    subtitle: Text(
                      uiMessages.editorRules4(
                        rule.kind == TranslationRuleKind.check
                            ? UiText.editorRules5
                            : UiText.downloadPage9,
                        rule.value,
                      ),
                    ),
                    onTap: () async {
                      final replacement = await _editTranslationRule(rule);
                      if (replacement != null) updateEntry(rule, replacement);
                    },
                    trailing: IconButton(
                      tooltip: UiText.editorRules6,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => updateEntry(rule, null),
                    ),
                  ),
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text(UiText.editorRules7),
                  onPressed: () async {
                    final rule = await _editTranslationRule(null);
                    if (rule != null) updateEntry(null, rule);
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<TranslationRule?> _editTranslationRule(TranslationRule? original) {
    var kind = original?.kind ?? TranslationRuleKind.check;
    var pattern = original?.pattern ?? '';
    var value = original?.value ?? '';
    var wholeText = original?.wholeText ?? false;
    String? error;
    return showDialog<TranslationRule>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(
            original == null ? UiText.editorRules8 : UiText.editorRules9,
          ),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<TranslationRuleKind>(
                initialValue: kind,
                decoration: const InputDecoration(
                  labelText: UiText.editorRules10,
                ),
                items: const [
                  DropdownMenuItem(
                    value: TranslationRuleKind.check,
                    child: Text(UiText.editorRules11),
                  ),
                  DropdownMenuItem(
                    value: TranslationRuleKind.replace,
                    child: Text(UiText.editorRules12),
                  ),
                ],
                onChanged: (next) {
                  if (next != null) refresh(() => kind = next);
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: pattern,
                decoration: InputDecoration(
                  labelText: UiText.editorRules13,
                  errorText: error,
                ),
                onChanged: (text) => pattern = text,
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: value,
                decoration: InputDecoration(
                  labelText: kind == TranslationRuleKind.check
                      ? UiText.editorRules14
                      : UiText.editorRules15,
                  helperText: kind == TranslationRuleKind.replace
                      ? UiText.editorRules16
                      : null,
                ),
                onChanged: (text) => value = text,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(UiText.editorRules17),
                value: wholeText,
                onChanged: (value) => refresh(() => wholeText = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(UiText.appShell14),
            ),
            FilledButton(
              onPressed: () {
                try {
                  Navigator.pop(
                    context,
                    TranslationRule(
                      kind: kind,
                      pattern: pattern,
                      value: value,
                      wholeText: wholeText,
                    ),
                  );
                } on FormatException {
                  refresh(() => error = UiText.editorRules18);
                }
              },
              child: const Text(UiText.editorRules19),
            ),
          ],
        ),
      ),
    );
  }
}
