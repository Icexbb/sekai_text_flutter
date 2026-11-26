part of 'editor_page.dart';

extension _EditorRules on _EditorPageState {
  Future<void> _showTranslationRules() async {
    final script = widget.script;
    await showWorkspaceSheet<void>(
      context,
      title: '翻译检查与替换规则',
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
                  title: const Text('内置标点和用词检查'),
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
                  title: const Text('内置规范替换'),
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
                      '${rule.kind == TranslationRuleKind.check ? '检查' : '替换'} · ${rule.value}',
                    ),
                    onTap: () async {
                      final replacement = await _editTranslationRule(rule);
                      if (replacement != null) updateEntry(rule, replacement);
                    },
                    trailing: IconButton(
                      tooltip: '删除规则',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => updateEntry(rule, null),
                    ),
                  ),
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('添加规则'),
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
          title: Text(original == null ? '添加翻译规则' : '编辑翻译规则'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<TranslationRuleKind>(
                initialValue: kind,
                decoration: const InputDecoration(labelText: '规则类型'),
                items: const [
                  DropdownMenuItem(
                    value: TranslationRuleKind.check,
                    child: Text('匹配时提示'),
                  ),
                  DropdownMenuItem(
                    value: TranslationRuleKind.replace,
                    child: Text('匹配时替换'),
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
                  labelText: '正则表达式',
                  errorText: error,
                ),
                onChanged: (text) => pattern = text,
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: value,
                decoration: InputDecoration(
                  labelText: kind == TranslationRuleKind.check
                      ? '提示文字'
                      : '替换文字',
                  helperText: kind == TranslationRuleKind.replace
                      ? r'可用 $1 引用捕获组'
                      : null,
                ),
                onChanged: (text) => value = text,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('匹配整条译文'),
                value: wholeText,
                onChanged: (value) => refresh(() => wholeText = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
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
                  refresh(() => error = '检查正则表达式和必填内容');
                }
              },
              child: const Text('保存规则'),
            ),
          ],
        ),
      ),
    );
  }
}
