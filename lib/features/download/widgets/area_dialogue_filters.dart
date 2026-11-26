import 'package:flutter/material.dart';

import '../../../models.dart';

class AreaDialogueFilters extends StatelessWidget {
  const AreaDialogueFilters({
    required this.characters,
    required this.places,
    required this.options,
    required this.character,
    required this.place,
    required this.mode,
    required this.option,
    required this.onCharacter,
    required this.onPlace,
    required this.onMode,
    required this.onOption,
    required this.range,
    required this.onRange,
    super.key,
  });

  final List<int> characters;
  final Map<int, String> places;
  final Map<String, String> options;
  final int character;
  final int place;
  final AreaDialogueFilter mode;
  final String option;
  final ValueChanged<int> onCharacter;
  final ValueChanged<int> onPlace;
  final ValueChanged<AreaDialogueFilter> onMode;
  final ValueChanged<String> onOption;
  final AreaDialogueRange range;
  final ValueChanged<AreaDialogueRange> onRange;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: _field('角色', character, {
              0: '全部角色',
              for (final id in characters) id: StoryCatalog.characterLabel(id),
            }, onCharacter),
          ),
          const SizedBox(width: 8),
          Expanded(child: _field('地点', place, {0: '全部地点', ...places}, onPlace)),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: _field('筛选方式', mode, {
              for (final mode in AreaDialogueFilter.values) mode: mode.label,
            }, onMode),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _field('筛选条件', option, {'': '全部', ...options}, onOption),
          ),
        ],
      ),
      ExpansionTile(
        title: const Text('编号范围'),
        subtitle: range.isActive
            ? Text(
                range.error ??
                    '${range.start.isEmpty ? '不限' : range.start} 至 ${range.end.isEmpty ? '不限' : range.end}',
              )
            : null,
        children: [
          _field(
            '编号类型',
            range.field,
            const {
              AreaDialogueNumber.actionId: 'ID',
              AreaDialogueNumber.talkId: 'TalkId',
            },
            (field) => onRange(
              AreaDialogueRange(
                field: field,
                start: range.start,
                end: range.end,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _rangeField(
                  '起始编号',
                  range.start,
                  (value) => onRange(
                    AreaDialogueRange(
                      field: range.field,
                      start: value,
                      end: range.end,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _rangeField(
                  '结束编号',
                  range.end,
                  (value) => onRange(
                    AreaDialogueRange(
                      field: range.field,
                      start: range.start,
                      end: value,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (range.error case final error?)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (range.isActive)
            TextButton(
              onPressed: () => onRange(AreaDialogueRange(field: range.field)),
              child: const Text('清除范围'),
            ),
        ],
      ),
    ],
  );

  Widget _rangeField(
    String label,
    String value,
    ValueChanged<String> onChanged,
  ) => _AreaRangeField(
    label: label,
    value: value,
    numeric: range.field == AreaDialogueNumber.actionId,
    onChanged: onChanged,
  );

  Widget _field<T>(
    String label,
    T value,
    Map<T, String> choices,
    ValueChanged<T> onChanged,
  ) => DropdownButtonFormField<T>(
    key: ValueKey((label, value, mode)),
    initialValue: choices.containsKey(value) ? value : choices.keys.first,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final item in choices.entries)
        DropdownMenuItem(
          value: item.key,
          child: Text(item.value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );
}

class _AreaRangeField extends StatefulWidget {
  const _AreaRangeField({
    required this.label,
    required this.value,
    required this.numeric,
    required this.onChanged,
  });

  final String label;
  final String value;
  final bool numeric;
  final ValueChanged<String> onChanged;

  @override
  State<_AreaRangeField> createState() => _AreaRangeFieldState();
}

class _AreaRangeFieldState extends State<_AreaRangeField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant _AreaRangeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    keyboardType: widget.numeric ? TextInputType.number : TextInputType.text,
    textCapitalization: TextCapitalization.characters,
    onChanged: widget.onChanged,
    decoration: InputDecoration(labelText: widget.label),
  );
}
