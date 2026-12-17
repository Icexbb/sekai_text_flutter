import '../../../l10n/ui_text.dart';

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
  Widget build(BuildContext context) {
    watchLanguage(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _field(UiText.catalogFilters2, character, {
                0: UiText.catalogFilters3,
                for (final id in characters)
                  id: StoryCatalog.characterLabel(id),
              }, onCharacter),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _field(UiText.areaDialogueFilters1, place, {
                0: UiText.areaDialogueFilters2,
                ...places,
              }, onPlace),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _field(UiText.areaDialogueFilters3, mode, {
                for (final mode in AreaDialogueFilter.values) mode: mode.label,
              }, onMode),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _field(UiText.areaDialogueFilters4, option, {
                '': UiText.catalogPreviews17,
                ...options,
              }, onOption),
            ),
          ],
        ),
        ExpansionTile(
          title: Text(UiText.areaDialogueFilters5),
          subtitle: range.isActive
              ? Text(
                  range.error ??
                      uiMessages.areaDialogueFilters6(
                        range.start.isEmpty
                            ? UiText.areaDialogueFilters7
                            : range.start,
                        range.end.isEmpty
                            ? UiText.areaDialogueFilters7
                            : range.end,
                      ),
                )
              : null,
          children: [
            _field(
              UiText.areaDialogueFilters8,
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
                    UiText.areaDialogueFilters9,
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
                    UiText.areaDialogueFilters10,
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
                child: Text(UiText.areaDialogueFilters11),
              ),
          ],
        ),
      ],
    );
  }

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
  Widget build(BuildContext context) {
    watchLanguage(context);
    return TextField(
      controller: _controller,
      keyboardType: widget.numeric ? TextInputType.number : TextInputType.text,
      textCapitalization: TextCapitalization.characters,
      onChanged: widget.onChanged,
      decoration: InputDecoration(labelText: widget.label),
    );
  }
}
