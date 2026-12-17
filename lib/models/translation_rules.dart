part of '../models.dart';

enum TranslationRuleKind { check, replace }

class TranslationRule {
  TranslationRule({
    required this.kind,
    required this.pattern,
    required this.value,
    this.wholeText = false,
  }) : expression = RegExp(pattern) {
    if (pattern.isEmpty ||
        (kind == TranslationRuleKind.check && value.trim().isEmpty)) {
      throw const FormatException(SourceText.translationRules1);
    }
  }

  final TranslationRuleKind kind;
  final String pattern;
  final String value;
  final bool wholeText;
  final RegExp expression;

  Map<String, Object> toJson() => {
    'kind': kind.name,
    'pattern': pattern,
    'value': value,
    'wholeText': wholeText,
  };

  static TranslationRule? tryRead(Object? json) {
    if (json is! Map ||
        json['pattern'] is! String ||
        json['value'] is! String) {
      return null;
    }
    final kind = TranslationRuleKind.values
        .where((kind) => kind.name == json['kind'])
        .firstOrNull;
    if (kind == null) return null;
    try {
      return TranslationRule(
        kind: kind,
        pattern: json['pattern'] as String,
        value: json['value'] as String,
        wholeText: json['wholeText'] == true,
      );
    } on FormatException {
      return null;
    }
  }

  String replace(String text) => text.replaceAllMapped(
    expression,
    (match) => value.replaceAllMapped(RegExp(r'\$(\$|[0-9]+)'), (replacement) {
      final group = replacement.group(1)!;
      if (group == r'$') return r'$';
      final index = int.tryParse(group);
      return index == null || index > match.groupCount
          ? replacement.group(0)!
          : match.group(index) ?? '';
    }),
  );
}

class TranslationRules {
  const TranslationRules({
    this.defaultChecks = true,
    this.defaultReplacements = true,
    this.entries = const [],
  });

  final bool defaultChecks;
  final bool defaultReplacements;
  final List<TranslationRule> entries;

  Map<String, Object> toJson() => {
    'defaultChecks': defaultChecks,
    'defaultReplacements': defaultReplacements,
    'entries': [for (final rule in entries) rule.toJson()],
  };

  factory TranslationRules.fromJson(Object? json) {
    if (json is! Map) return const TranslationRules();
    final entries = json['entries'];
    return TranslationRules(
      defaultChecks: json['defaultChecks'] != false,
      defaultReplacements: json['defaultReplacements'] != false,
      entries: List.unmodifiable([
        if (entries is List)
          for (final item in entries) ?TranslationRule.tryRead(item),
      ]),
    );
  }
}
