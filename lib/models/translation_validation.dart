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
    messages.add(UiText.translationValidation1);
  }
  final parts = line.translationParts;
  if (parts.length > line.translationLineLimit) {
    messages.add(
      uiMessages.translationValidation2('${line.translationLineLimit}'),
    );
  }
  if (StoryLine.textLineCount(line.reference) > line.translationLineLimit) {
    messages.add(
      uiMessages.translationValidation3('${line.translationLineLimit}'),
    );
  }
  for (final rule in rules.entries) {
    if (rule.kind != TranslationRuleKind.check) continue;
    if (rule.wholeText) {
      if (rule.expression.hasMatch(line.translation)) messages.add(rule.value);
    } else {
      for (final (index, text) in parts.indexed) {
        if (rule.expression.hasMatch(text.trim())) {
          messages.add(
            uiMessages.translationValidation4('${index + 1}', rule.value),
          );
        }
      }
    }
  }
  for (var index = 0; index < parts.length; index++) {
    final text = parts[index].trim();
    if (text.isEmpty) {
      if (line.isDialogue && !line.isUntranslated) {
        messages.add(uiMessages.translationValidation5('${index + 1}'));
      }
      continue;
    }
    if (!line.isDialogue || !rules.defaultChecks) continue;
    if (_translationEllipsisPattern
        .allMatches(text)
        .any((match) => match[0] != translationEllipsis)) {
      messages.add(
        uiMessages.translationValidation6('${index + 1}', translationEllipsis),
      );
    }
    if (text.contains('(') || text.contains(')')) {
      messages.add(uiMessages.translationValidation7('${index + 1}'));
    }
    if (text.contains('?') || text.contains('!') || text.contains(',')) {
      messages.add(uiMessages.translationValidation8('${index + 1}'));
    }
    if (text.contains('欸')) {
      messages.add(uiMessages.translationValidation9('${index + 1}'));
    }
    final last = text.substring(text.length - 1);
    if (!normalEnd.contains(last) && !unusualEnd.contains(last)) {
      messages.add(uiMessages.translationValidation10('${index + 1}'));
    }
    if (unusualEnd.contains(last) &&
        text.length > 1 &&
        !normalEnd.contains(text[text.length - 2])) {
      messages.add(uiMessages.translationValidation11('${index + 1}'));
    }
    if (text.contains('，。') || text.contains('。,')) {
      messages.add(uiMessages.translationValidation12('${index + 1}'));
    }
    final limit = StoryLine.textLineCount(line.sourceText) >= 3 ? 45 : 37;
    if (translationLineWeight(text) > limit * 6) {
      messages.add(
        uiMessages.translationValidation13('${index + 1}', '$limit'),
      );
    }
    if (text.contains('—') && !text.contains('——')) {
      messages.add(uiMessages.translationValidation14('${index + 1}'));
    }
  }
  return LineCheck(messages);
}
