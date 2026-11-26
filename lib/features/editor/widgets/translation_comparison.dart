import 'package:flutter/material.dart';

import '../../../models/text_difference.dart';

class TranslationComparisonController extends TextEditingController {
  TranslationComparisonController({super.text});

  String? reference;
  String? baseline;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final referenceText = reference;
    final loadedText = baseline;
    if (referenceText == null && loadedText == null) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return translationComparisonSpan(
      text,
      colors: Theme.of(context).colorScheme,
      style: style,
      reference: referenceText == null
          ? const []
          : compareTranslationText(text, referenceText).current,
      modified: loadedText == null
          ? const []
          : compareTranslationText(text, loadedText).current,
      composing: withComposing && value.isComposingRangeValid
          ? value.composing
          : TextRange.empty,
    );
  }
}

TextSpan translationComparisonSpan(
  String text, {
  required ColorScheme colors,
  TextStyle? style,
  List<TextDifferenceRange> reference = const [],
  List<TextDifferenceRange> modified = const [],
  TextRange composing = TextRange.empty,
}) {
  final boundaries = {
    0,
    text.length,
    for (final range in [...reference, ...modified]) ...[
      range.start,
      range.end,
    ],
    if (composing.isValid && !composing.isCollapsed) ...[
      composing.start,
      composing.end,
    ],
  }.toList()..sort();
  if (boundaries.length <= 1) return TextSpan(text: text, style: style);
  var referenceIndex = 0;
  var modifiedIndex = 0;
  final spans = <TextSpan>[];
  for (var i = 0; i + 1 < boundaries.length; i++) {
    final start = boundaries[i];
    while (referenceIndex < reference.length &&
        reference[referenceIndex].end <= start) {
      referenceIndex++;
    }
    while (modifiedIndex < modified.length &&
        modified[modifiedIndex].end <= start) {
      modifiedIndex++;
    }
    final hasReference =
        referenceIndex < reference.length &&
        reference[referenceIndex].start <= start;
    final isModified =
        modifiedIndex < modified.length &&
        modified[modifiedIndex].start <= start;
    final isComposing = composing.start <= start && composing.end > start;
    spans.add(
      TextSpan(
        text: text.substring(start, boundaries[i + 1]),
        style: TextStyle(
          backgroundColor: hasReference
              ? colors.tertiaryContainer
              : isModified
              ? colors.primaryContainer
              : null,
          color: hasReference
              ? colors.onTertiaryContainer
              : isModified
              ? colors.onPrimaryContainer
              : null,
          decoration: isComposing || (hasReference && isModified)
              ? TextDecoration.underline
              : null,
          decorationColor: hasReference && isModified && !isComposing
              ? colors.primary
              : null,
        ),
      ),
    );
  }
  return TextSpan(style: style, children: spans);
}
