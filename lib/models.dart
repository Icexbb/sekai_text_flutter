import 'dart:convert';

enum StoryLineKind { dialogue, scene }

class StoryLine {
  StoryLine({
    required this.sourceIndex,
    required this.kind,
    required this.speaker,
    required this.sourceText,
    this.translation = '',
    this.reference = '',
    this.mismatch = false,
  });

  final int sourceIndex;
  final StoryLineKind kind;
  final String speaker;
  final String sourceText;
  String translation;
  String reference;
  bool mismatch;

  bool get isDialogue => kind == StoryLineKind.dialogue;

  String get label => isDialogue ? speaker : '场景';
}

class ScriptDocument {
  ScriptDocument({required this.name, required this.lines});

  final String name;
  final List<StoryLine> lines;

  factory ScriptDocument.fromJsonText(String name, String content) {
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('剧本 JSON 顶层必须是对象');
    }

    final snippets = _mapList(decoded['Snippets']);
    final talks = _mapList(decoded['TalkData']);
    final effects = _mapList(decoded['SpecialEffectData']);
    var talkIndex = 0;
    var effectIndex = 0;
    var sourceIndex = 0;
    final lines = <StoryLine>[];

    for (final snippet in snippets) {
      final action = _intValue(snippet['Action']);
      final referenceIndex = _intValue(snippet['ReferenceIndex']);
      if (action == 1) {
        final talk = referenceIndex >= 0 && referenceIndex < talks.length
            ? talks[referenceIndex]
            : (talkIndex < talks.length ? talks[talkIndex] : null);
        talkIndex++;
        if (talk == null) continue;
        final displayName = '${talk['WindowDisplayName'] ?? ''}'.trim();
        final speaker = displayName.split('_').first.trim();
        lines.add(
          StoryLine(
            sourceIndex: sourceIndex++,
            kind: StoryLineKind.dialogue,
            speaker: speaker.isEmpty ? '未知角色' : speaker,
            sourceText: '${talk['Body'] ?? ''}'.trimRight(),
          ),
        );
      } else if (action == 6) {
        final effect = referenceIndex >= 0 && referenceIndex < effects.length
            ? effects[referenceIndex]
            : (effectIndex < effects.length ? effects[effectIndex] : null);
        effectIndex++;
        if (effect == null) continue;
        final effectType = _intValue(effect['EffectType']);
        if (effectType == 8 || effectType == 18) {
          lines.add(
            StoryLine(
              sourceIndex: sourceIndex++,
              kind: StoryLineKind.scene,
              speaker: '场景',
              sourceText: '${effect['StringVal'] ?? ''}'.trim(),
            ),
          );
        }
      }
    }

    return ScriptDocument(name: name, lines: lines);
  }

  static List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return <Map<String, dynamic>>[];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static int _intValue(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }
}

class ImportedTranslation {
  const ImportedTranslation({required this.speaker, required this.text});

  final String speaker;
  final String text;
}

class TranslationDocument {
  static List<ImportedTranslation> parse(String content) {
    final result = <ImportedTranslation>[];
    for (var rawLine in const LineSplitter().convert(content)) {
      rawLine = rawLine.trimRight();
      if (rawLine.trim().isEmpty || rawLine.trimLeft().startsWith('#')) {
        continue;
      }

      final normalized = rawLine.replaceFirst(':', '：');
      final separator = normalized.indexOf('：');
      final hasSpeaker = separator > 0;
      final speaker = hasSpeaker
          ? normalized.substring(0, separator).trim()
          : '场景';
      final text = hasSpeaker
          ? normalized.substring(separator + 1)
          : normalized;
      result.add(
        ImportedTranslation(
          speaker: speaker,
          text: text.replaceAll(r'\N', '\n').trim(),
        ),
      );
    }
    return result;
  }

  static void applyTo(
    ScriptDocument script,
    String content, {
    bool asReference = false,
  }) {
    final imported = parse(content);
    var cursor = 0;
    for (final line in script.lines) {
      var found = -1;
      for (var i = cursor; i < imported.length; i++) {
        if (imported[i].speaker == line.speaker ||
            (!line.isDialogue && imported[i].speaker == '场景')) {
          found = i;
          break;
        }
      }
      if (found < 0 && cursor < imported.length) found = cursor;

      final value = found >= 0 ? imported[found].text : '';
      if (asReference) {
        line.reference = value;
      } else {
        line.translation = value;
      }
      line.mismatch = found >= 0 && imported[found].speaker != line.speaker;
      if (found >= 0) cursor = found + 1;
    }
  }

  static String export(ScriptDocument script) {
    final buffer = StringBuffer();
    for (final line in script.lines) {
      final text = line.translation.replaceAll('\n', r'\N').trimRight();
      if (line.isDialogue) {
        buffer.writeln('${line.speaker}：$text');
      } else {
        buffer.writeln(text);
      }
    }
    return buffer.toString().trimRight();
  }
}

class LineCheck {
  const LineCheck(this.messages);

  final List<String> messages;

  bool get isValid => messages.isEmpty;
}

LineCheck validateLine(StoryLine line) {
  if (!line.isDialogue || line.translation.trim().isEmpty) {
    return line.isDialogue && line.translation.trim().isEmpty
        ? const LineCheck(['译文为空'])
        : const LineCheck([]);
  }

  final messages = <String>[];
  final text = line.translation.trim();
  final last = text.substring(text.length - 1);
  const normalEnd = '、，。？！~♪☆.—';
  const unusualEnd = '）」』”';
  if (!normalEnd.contains(last) && !unusualEnd.contains(last)) {
    messages.add('句尾缺少标点');
  }
  if (unusualEnd.contains(last) &&
      text.length > 1 &&
      !normalEnd.contains(text[text.length - 2])) {
    messages.add('括号/引号前缺少标点');
  }
  if (text.contains('，。') || text.contains('。,')) {
    messages.add('省略号或标点重复');
  }
  if (text.replaceAll('…', '').length > 30) {
    messages.add('单行超过 30 字');
  }
  if (text.contains('—') && !text.contains('——')) {
    messages.add('破折号建议使用“——”');
  }
  return LineCheck(messages);
}
