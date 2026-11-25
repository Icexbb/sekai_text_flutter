part of '../models.dart';

class LineCheck {
  const LineCheck(this.messages);

  final List<String> messages;

  bool get isValid => messages.isEmpty;
}

LineCheck validateLine(StoryLine line) {
  final messages = <String>[];
  const normalEnd = '、，。？！~♪☆.—…';
  const unusualEnd = '）」』”';
  if (line.isDialogue && line.translation.trim().isEmpty) {
    messages.add('译文为空');
  }
  final parts = line.translationParts;
  if (parts.length > StoryLine.maxTranslationLines) {
    messages.add('译文超过 ${StoryLine.maxTranslationLines} 行');
  }
  if (StoryLine.textLineCount(line.reference) > StoryLine.maxTranslationLines) {
    messages.add('校对参考超过 ${StoryLine.maxTranslationLines} 行');
  }
  for (var index = 0; index < parts.length; index++) {
    final text = parts[index].trim();
    if (text.isEmpty) {
      if (line.isDialogue && !line.isUntranslated) {
        messages.add('第 ${index + 1} 行为空');
      }
      continue;
    }
    if (!line.isDialogue) continue;
    if (text.contains('...')) {
      messages.add('第 ${index + 1} 行建议使用中文省略号“……”');
    }
    if (text.contains('(') || text.contains(')')) {
      messages.add('第 ${index + 1} 行建议使用全角括号“（）”');
    }
    if (text.contains('?') || text.contains('!') || text.contains(',')) {
      messages.add('第 ${index + 1} 行建议使用中文标点');
    }
    if (text.contains('欸')) {
      messages.add('第 ${index + 1} 行建议将“欸”改为“诶”');
    }
    final last = text.substring(text.length - 1);
    if (!normalEnd.contains(last) && !unusualEnd.contains(last)) {
      messages.add('第 ${index + 1} 行句尾缺少标点');
    }
    if (unusualEnd.contains(last) &&
        text.length > 1 &&
        !normalEnd.contains(text[text.length - 2])) {
      messages.add('第 ${index + 1} 行括号/引号前缺少标点');
    }
    if (text.contains('，。') || text.contains('。,')) {
      messages.add('第 ${index + 1} 行标点重复');
    }
    if (text.replaceAll('…', '').length > 30) {
      messages.add('第 ${index + 1} 行超过 30 字');
    }
    if (text.contains('—') && !text.contains('——')) {
      messages.add('第 ${index + 1} 行破折号建议使用“——”');
    }
  }
  return LineCheck(messages);
}
