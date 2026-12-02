part of '../models.dart';

const translationEllipsis = '......';
final _translationEllipsisPattern = RegExp(r'[.…．]{2,}|…');

class LineCheck {
  const LineCheck(this.messages);

  final List<String> messages;

  bool get isValid => messages.isEmpty;
}

int translationLineWeight(String text) {
  var weight = 0;
  for (final code in text.trim().codeUnits) {
    weight += code == 46 ? 2 : (code < 128 ? 3 : 6);
  }
  return weight;
}

double longestTranslationLine(StoryLine line) =>
    line.translationParts
        .map(translationLineWeight)
        .fold(0, (longest, weight) => weight > longest ? weight : longest) /
    6;

LineCheck validateLine(
  StoryLine line, {
  TranslationRules rules = const TranslationRules(),
}) {
  final messages = <String>[];
  const normalEnd = '、，。？！~♪☆.—…';
  const unusualEnd = '）」』”';
  if (line.isDialogue && line.isUntranslated) {
    messages.add('译文为空');
  }
  final parts = line.translationParts;
  if (parts.length > line.translationLineLimit) {
    messages.add('译文超过 ${line.translationLineLimit} 行');
  }
  if (StoryLine.textLineCount(line.reference) > line.translationLineLimit) {
    messages.add('校对参考超过 ${line.translationLineLimit} 行');
  }
  for (final rule in rules.entries) {
    if (rule.kind != TranslationRuleKind.check) continue;
    if (rule.wholeText) {
      if (rule.expression.hasMatch(line.translation)) messages.add(rule.value);
    } else {
      for (final (index, text) in parts.indexed) {
        if (rule.expression.hasMatch(text.trim())) {
          messages.add('第 ${index + 1} 行：${rule.value}');
        }
      }
    }
  }
  for (var index = 0; index < parts.length; index++) {
    final text = parts[index].trim();
    if (text.isEmpty) {
      if (line.isDialogue && !line.isUntranslated) {
        messages.add('第 ${index + 1} 行为空');
      }
      continue;
    }
    if (!line.isDialogue || !rules.defaultChecks) continue;
    if (_translationEllipsisPattern
        .allMatches(text)
        .any((match) => match[0] != translationEllipsis)) {
      messages.add('第 ${index + 1} 行省略号应使用六个半角句号“$translationEllipsis”');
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
    final limit = StoryLine.textLineCount(line.sourceText) >= 3 ? 45 : 37;
    if (translationLineWeight(text) > limit * 6) {
      messages.add('第 ${index + 1} 行加权长度超过 $limit');
    }
    if (text.contains('—') && !text.contains('——')) {
      messages.add('第 ${index + 1} 行破折号建议使用“——”');
    }
  }
  return LineCheck(messages);
}
