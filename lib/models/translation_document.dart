part of '../models.dart';

class ImportedTranslation {
  const ImportedTranslation({required this.speaker, required this.text});

  final String speaker;
  final String text;
}

class TranslationImportReport {
  const TranslationImportReport({
    required this.asReference,
    required this.sourceCount,
    required this.importedCount,
    required this.matchedCount,
    required this.typeMismatchCount,
    required this.missingCount,
    required this.extraCount,
  });

  final bool asReference;
  final int sourceCount;
  final int importedCount;
  final int matchedCount;
  final int typeMismatchCount;
  final int missingCount;
  final int extraCount;

  bool get hasIssues =>
      typeMismatchCount > 0 || missingCount > 0 || extraCount > 0;

  String get summary {
    final kind = asReference ? '校对参考' : '译文';
    final details = <String>[
      '匹配 $matchedCount',
      if (typeMismatchCount > 0) '类型不一致 $typeMismatchCount',
      if (missingCount > 0) '缺失 $missingCount',
      if (extraCount > 0) '多出 $extraCount',
    ];
    return '已加载$kind：原稿 $sourceCount 行，文件 $importedCount 行（${details.join('，')}）';
  }
}

class TranslationDocument {
  static List<String> _splitLines(String content) =>
      const LineSplitter().convert(content);

  static String _withoutBom(String content) =>
      content.startsWith('\uFEFF') ? content.substring(1) : content;

  static final _v2Tag = RegExp(
    r'^[ \t]*@(?:version\b|scenario:|dialog:|banner:|marker:)',
    multiLine: true,
  );

  static bool _looksLikeV2(String content) =>
      _v2Tag.hasMatch(_withoutBom(content));

  static final _entryTag = RegExp(
    r'^@(dialog|banner|marker):([0-9]+)(?:\[(.*)\])?$',
  );
  static final _protectedPrefix = RegExp(r'^[@#\\]');

  static String _normalizeBody(Iterable<String> rawLines) {
    final lines = rawLines.map((line) => line.trim()).toList();
    final start = lines.indexWhere((line) => line.isNotEmpty);
    if (start < 0) return '';
    final end = lines.lastIndexWhere((line) => line.isNotEmpty);
    return lines.sublist(start, end + 1).join('\n');
  }

  static TranslationImportReport _applyV2(
    ScriptDocument script,
    String content,
    bool asReference,
    void Function()? beforeApply,
  ) {
    final unavailable = script.translationV2UnavailableReason;
    if (unavailable != null) throw FormatException(unavailable);

    final source = {
      for (final line in script.lines) line.translationKey!: line,
    };
    final entries = <String, ImportedTranslation>{};
    final body = <String>[];
    var version = false;
    var scenario = false;
    String? key;
    var speaker = '';

    void finishEntry() {
      final current = key;
      if (current == null) return;
      entries[current] = ImportedTranslation(
        speaker: speaker,
        text: _normalizeBody(body),
      );
      body.clear();
    }

    final lines = _splitLines(_withoutBom(content));
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i];
      Never fail(String message) =>
          throw FormatException('TXT v2 第 ${i + 1} 行：$message');

      if (raw.startsWith('#')) continue;
      if (!raw.startsWith('@')) {
        if (key == null) {
          if (raw.trim().isNotEmpty) fail('正文前缺少条目标记');
        } else {
          final line = raw.trim();
          body.add(
            line.startsWith(r'\') &&
                    _protectedPrefix.hasMatch(line.substring(1))
                ? line.substring(1)
                : line,
          );
        }
        continue;
      }
      final tag = raw.replaceFirst(RegExp(r'[ \t]+$'), '');
      if (!version) {
        if (tag != '@version:2') fail('第一条有效行必须是 @version:2');
        version = true;
        continue;
      }
      if (tag.startsWith('@scenario:')) {
        if (scenario) fail('@scenario 重复或位置不合法');
        if (tag.substring(10) != script.scenarioId) {
          fail('剧本标识不匹配，当前剧本为 ${script.scenarioId}');
        }
        scenario = true;
        continue;
      }
      if (!scenario) fail('缺少 @scenario');
      final match = _entryTag.firstMatch(tag);
      if (match == null) fail('未知标签或条目标记格式错误');
      final type = match.group(1)!;
      final number = int.tryParse(match.group(2)!);
      final name = match.group(3);
      if (number == null ||
          number <= 0 ||
          (type == 'dialog') != (name != null)) {
        fail('条目编号或说话人格式错误');
      }
      finishEntry();
      key = '$type:$number';
      if (entries.containsKey(key)) fail('重复条目 @$key');
      if (!source.containsKey(key)) fail('条目 @$key 的类型或编号与原剧本不匹配');
      speaker = name ?? '';
    }
    finishEntry();
    if (!scenario) throw const FormatException('TXT v2 缺少版本或剧本标识');
    final missing = source.keys
        .where((key) => !entries.containsKey(key))
        .firstOrNull;
    if (missing != null) throw FormatException('TXT v2 缺少条目 @$missing');

    beforeApply?.call();
    for (final item in entries.entries) {
      final line = source[item.key]!;
      final value = item.value;
      if (asReference) {
        line.reference = value.text;
        line.hasEmptyReference = value.text.isEmpty;
        line.referenceSpeaker = value.speaker;
        line.referenceMismatch = false;
      } else {
        line.translation = value.text;
        if (value.text.isEmpty) {
          line.setBodyState(TranslationBodyState.intentionallyEmpty);
        }
        line.speakerTranslation = value.speaker;
        line.explicitEmptySpeaker = line.isDialogue && value.speaker.isEmpty;
        line.translationMismatch = false;
      }
      line.mismatch = line.translationMismatch || line.referenceMismatch;
      line.proofread =
          !line.mismatch &&
          line.reference.isNotEmpty &&
          line.reference == line.translation &&
          !line.hasReferenceSpeakerDifference;
    }
    (asReference ? script.referenceExtras : script.translationExtras).clear();
    return TranslationImportReport(
      asReference: asReference,
      sourceCount: source.length,
      importedCount: entries.length,
      matchedCount: entries.length,
      typeMismatchCount: 0,
      missingCount: 0,
      extraCount: 0,
    );
  }

  static String exportV2(ScriptDocument script) {
    final unavailable = script.translationV2UnavailableReason;
    if (unavailable != null) throw FormatException(unavailable);
    final output = StringBuffer('@version:2\n@scenario:${script.scenarioId}\n');
    for (final line in script.lines) {
      final key = line.translationKey!.split(':');
      final number = key.last.padLeft(3, '0');
      final name = line.explicitEmptySpeaker ? '' : line.effectiveSpeaker;
      if (line.isDialogue && name.contains(RegExp(r'[\r\n]'))) {
        throw FormatException('对话 $number 的说话人包含换行');
      }
      final speaker = line.isDialogue ? '[$name]' : '';
      output.write('\n@${key.first}:$number$speaker\n');
      final text = _normalizeBody(_splitLines(line.exportBody));
      if (text.isEmpty) continue;
      for (final part in text.split('\n')) {
        if (_protectedPrefix.hasMatch(part)) output.write(r'\');
        output.writeln(part);
      }
    }
    return output.toString();
  }

  static List<ImportedTranslation> parse(String content) {
    final result = <ImportedTranslation>[];
    final normalizedContent = content.replaceFirst('\uFEFF', '');
    for (var rawLine in const LineSplitter().convert(normalizedContent)) {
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

  static TranslationImportReport applyTo(
    ScriptDocument script,
    String content, {
    bool asReference = false,
    void Function()? beforeApply,
  }) {
    if (_looksLikeV2(content)) {
      return _applyV2(script, content, asReference, beforeApply);
    }
    final imported = parse(content);
    beforeApply?.call();
    var cursor = 0;
    var matchedCount = 0;
    var typeMismatchCount = 0;
    var missingCount = 0;
    final extras = <String>[];
    for (final line in script.lines) {
      if (asReference) {
        line.referenceMismatch = false;
        line.hasEmptyReference = false;
      } else {
        line.translationMismatch = false;
      }
      line.mismatch = line.translationMismatch || line.referenceMismatch;
    }
    for (final line in script.lines) {
      if (cursor >= imported.length) {
        missingCount++;
        if (asReference) {
          line.reference = '';
          line.referenceSpeaker = '';
          line.referenceMismatch = true;
          line.proofread = false;
        } else {
          line.translation = '';
          line.speakerTranslation = '';
          line.translationMismatch = true;
          line.proofread = false;
        }
        line.mismatch = line.translationMismatch || line.referenceMismatch;
        continue;
      }

      final importedLine = imported[cursor++];
      final kindMatches = line.isDialogue
          ? importedLine.speaker != '场景'
          : importedLine.speaker == '场景';
      if (kindMatches) {
        matchedCount++;
      } else {
        typeMismatchCount++;
      }
      if (asReference) {
        line.reference = importedLine.text;
        line.referenceSpeaker = line.isDialogue ? importedLine.speaker : '';
        line.referenceMismatch = !kindMatches;
        line.mismatch = line.translationMismatch || line.referenceMismatch;
        line.proofread =
            !line.mismatch &&
            line.reference.isNotEmpty &&
            line.reference == line.translation &&
            !line.hasReferenceSpeakerDifference;
      } else {
        line.translation = importedLine.text;
        line.speakerTranslation = line.isDialogue ? importedLine.speaker : '';
        line.translationMismatch = !kindMatches;
        line.mismatch = line.translationMismatch || line.referenceMismatch;
        line.proofread =
            !line.mismatch &&
            line.reference.isNotEmpty &&
            line.reference == line.translation &&
            !line.hasReferenceSpeakerDifference;
      }
    }

    for (final extra in imported.skip(cursor)) {
      extras.add('${extra.speaker}：${extra.text}');
    }
    if (asReference) {
      script.referenceExtras
        ..clear()
        ..addAll(extras);
    } else {
      script.translationExtras
        ..clear()
        ..addAll(extras);
    }
    return TranslationImportReport(
      asReference: asReference,
      sourceCount: script.lines.length,
      importedCount: imported.length,
      matchedCount: matchedCount,
      typeMismatchCount: typeMismatchCount,
      missingCount: missingCount,
      extraCount: extras.length,
    );
  }

  static void adoptReference(StoryLine line, {bool adoptSpeaker = true}) {
    if (!line.hasReferenceBody) return;
    line.translation = line.reference;
    if (line.hasEmptyReference) {
      line.setBodyState(TranslationBodyState.intentionallyEmpty);
    }
    if (adoptSpeaker) line.speakerTranslation = line.referenceSpeaker;
    line.proofread = !line.mismatch && !line.hasReferenceSpeakerDifference;
  }

  static String export(
    ScriptDocument script, {
    bool saveLineBreakMarkers = true,
  }) {
    final buffer = StringBuffer();
    for (final line in script.lines) {
      final body = line.bodyState == TranslationBodyState.intentionallyEmpty
          ? line.sourceText
          : line.exportBody;
      final text = saveLineBreakMarkers
          ? body.replaceAll('\n', r'\N').trimRight()
          : line.isDialogue
          ? body.replaceAll('\n', '').trimRight()
          : body.trimRight();
      if (line.isDialogue) {
        buffer.writeln('${line.effectiveSpeaker}：$text');
      } else {
        buffer.writeln(text);
      }
    }
    return buffer.toString().trimRight();
  }
}
