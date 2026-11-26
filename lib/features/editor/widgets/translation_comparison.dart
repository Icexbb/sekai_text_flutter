import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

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

class TranslationGapMarkers extends StatefulWidget {
  const TranslationGapMarkers({
    required this.child,
    this.reference = const [],
    this.modified = const [],
    this.scrollController,
    this.newlineOffsets = const [],
    this.newlineSymbol = '',
    super.key,
  });

  final Widget child;
  final List<int> reference;
  final List<int> modified;
  final ScrollController? scrollController;
  final List<int> newlineOffsets;
  final String newlineSymbol;

  @override
  State<TranslationGapMarkers> createState() => _TranslationGapMarkersState();
}

class _TranslationGapMarkersState extends State<TranslationGapMarkers> {
  final _paintKey = GlobalKey();

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: _paintKey,
    foregroundPainter: _GapPainter(
      _paintKey,
      widget.reference,
      widget.modified,
      Theme.of(context).colorScheme,
      widget.scrollController,
      widget.newlineOffsets,
      widget.newlineSymbol,
    ),
    child: widget.child,
  );
}

class _GapPainter extends CustomPainter {
  _GapPainter(
    this.key,
    this.reference,
    this.modified,
    this.colors,
    Listenable? scroll,
    this.newlines,
    this.symbol,
  ) : editable = scroll != null,
      super(repaint: scroll);

  final bool editable;
  final List<int> newlines;
  final String symbol;
  final GlobalKey key;
  final List<int> reference;
  final List<int> modified;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (reference.isEmpty && modified.isEmpty && newlines.isEmpty) return;
    final root = key.currentContext?.findRenderObject();
    if (root is! RenderBox) return;
    final box = _textBox(root);
    if (box == null || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero, ancestor: root);
    canvas.save();
    canvas.clipRect(origin & box.size);
    void draw(List<int> markers, Color color, double shift) {
      final brush = Paint()
        ..color = color
        ..strokeWidth = 2;
      for (final offset in markers) {
        final position = TextPosition(offset: offset);
        final caret = switch (box) {
          RenderEditable() => box.getLocalRectForCaret(position),
          RenderParagraph() =>
            box.getOffsetForCaret(position, Rect.zero) &
                Size(0, box.getFullHeightForCaret(position)),
          _ => Rect.zero,
        };
        final x = (caret.left + shift).clamp(
          1.0,
          box.size.width > 2 ? box.size.width - 1 : 1.0,
        );
        canvas.drawLine(
          origin + Offset(x, caret.top + 2),
          origin + Offset(x, caret.bottom - 2),
          brush,
        );
      }
    }

    draw(reference, colors.tertiary, 0);
    draw(modified, colors.primary, 3);
    if (newlines.isNotEmpty && box is RenderEditable) {
      final glyph = TextPainter(
        text: TextSpan(
          text: symbol,
          style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      for (final offset in newlines) {
        final caret = box.getLocalRectForCaret(
          TextPosition(offset: offset, affinity: TextAffinity.upstream),
        );
        glyph.paint(
          canvas,
          origin +
              Offset(
                (caret.right + 2).clamp(
                  0.0,
                  (box.size.width - glyph.width).clamp(0.0, box.size.width),
                ),
                caret.center.dy - glyph.height / 2,
              ),
        );
      }
      glyph.dispose();
    }
    canvas.restore();
  }

  RenderBox? _textBox(RenderObject node) {
    if (editable && node is RenderEditable) return node;
    if (!editable && node is RenderParagraph) return node;
    RenderBox? found;
    node.visitChildren((child) => found ??= _textBox(child));
    return found;
  }

  @override
  bool shouldRepaint(_GapPainter oldDelegate) =>
      reference != oldDelegate.reference ||
      modified != oldDelegate.modified ||
      colors != oldDelegate.colors ||
      newlines != oldDelegate.newlines ||
      symbol != oldDelegate.symbol;
}
