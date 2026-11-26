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
          ? '请输入正整数 TalkId，可加 S 前缀'
          : '请输入正整数 ID';
    }
    if (first != null && last != null) {
      if (first.special != last.special) return 'TalkId 范围两端须同为普通或特殊编号';
      if (first.number > last.number) return '起始编号不能大于结束编号';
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
