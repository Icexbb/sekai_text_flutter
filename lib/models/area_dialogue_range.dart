part of '../models.dart';

enum AreaDialogueNumber { actionId, talkId }

class AreaDialogueRange {
  const AreaDialogueRange({
    this.field = AreaDialogueNumber.actionId,
    this.start = '',
    this.end = '',
  });

  final AreaDialogueNumber field;
  final String start;
  final String end;

  ({int number, bool special})? _parse(String value) {
    final normalized = value.trim().toUpperCase();
    final match = RegExp(
      field == AreaDialogueNumber.talkId ? r'^(S?)([0-9]+)$' : r'^()([0-9]+)$',
    ).firstMatch(normalized);
    final number = int.tryParse(match?.group(2) ?? '');
    if (number == null || number <= 0) return null;
    return (number: number, special: match!.group(1) == 'S');
  }

  bool get isActive => start.trim().isNotEmpty || end.trim().isNotEmpty;

  String? get error {
    final first = _parse(start);
    final last = _parse(end);
    if ((start.trim().isNotEmpty && first == null) ||
        (end.trim().isNotEmpty && last == null)) {
      return field == AreaDialogueNumber.talkId
          ? SourceText.areaDialogueRange1
          : SourceText.areaDialogueRange2;
    }
    if (first != null && last != null) {
      if (first.special != last.special) return SourceText.areaDialogueRange3;
      if (first.number > last.number) return SourceText.areaDialogueRange4;
    }
    return null;
  }

  bool matches(AreaDialogue dialogue) {
    if (!isActive) return true;
    if (error != null) return false;
    final first = _parse(start);
    final last = _parse(end);
    final value = field == AreaDialogueNumber.actionId
        ? (number: dialogue.actionId, special: false)
        : _parse(dialogue.talkId ?? '');
    final special = first?.special ?? last?.special ?? false;
    return value != null &&
        value.special == special &&
        value.number >= (first?.number ?? 1) &&
        (last == null || value.number <= last.number);
  }
}
