import 'dart:typed_data';

import 'package:flutter/widgets.dart' show StringCharacters;

typedef TextDifferenceRange = ({int start, int end});
typedef TextDifference = ({
  List<TextDifferenceRange> current,
  List<TextDifferenceRange> baseline,
  List<int> currentGaps,
  List<int> baselineGaps,
});

TextDifference compareTranslationText(String current, String baseline) {
  final currentRanges = <TextDifferenceRange>[];
  final baselineRanges = <TextDifferenceRange>[];
  final currentGaps = <int>[];
  final baselineGaps = <int>[];
  final result = (
    current: currentRanges,
    baseline: baselineRanges,
    currentGaps: currentGaps,
    baselineGaps: baselineGaps,
  );
  if (current == baseline) return result;
  final left = current.characters.toList();
  final right = baseline.characters.toList();
  final leftOffsets = _offsets(left);
  final rightOffsets = _offsets(right);

  void add(int leftStart, int leftEnd, int rightStart, int rightEnd) {
    if (leftStart == leftEnd && rightStart < rightEnd) {
      currentGaps.add(leftOffsets[leftStart]);
    }
    if (rightStart == rightEnd && leftStart < leftEnd) {
      baselineGaps.add(rightOffsets[rightStart]);
    }
    if (leftStart < leftEnd) {
      currentRanges.add((
        start: leftOffsets[leftStart],
        end: leftOffsets[leftEnd],
      ));
    }
    if (rightStart < rightEnd) {
      baselineRanges.add((
        start: rightOffsets[rightStart],
        end: rightOffsets[rightEnd],
      ));
    }
  }

  for (final values in [left, right]) {
    for (var i = 0; i < values.length; i++) {
      if (values[i] == '\r\n' || values[i] == '\r') values[i] = '\n';
    }
  }

  var start = 0;
  var leftEnd = left.length;
  var rightEnd = right.length;
  while (start < leftEnd && start < rightEnd && left[start] == right[start]) {
    start++;
  }
  while (leftEnd > start &&
      rightEnd > start &&
      left[leftEnd - 1] == right[rightEnd - 1]) {
    leftEnd--;
    rightEnd--;
  }

  final rows = leftEnd - start;
  final columns = rightEnd - start;
  final stride = columns + 1;
  // Keep typing responsive even when a large paste has few common characters.
  if (rows == 0 || columns == 0 || (rows + 1) * stride > 200000) {
    add(start, leftEnd, start, rightEnd);
    return result;
  }

  final lengths = Uint32List((rows + 1) * stride);
  for (var row = rows - 1; row >= 0; row--) {
    for (var col = columns - 1; col >= 0; col--) {
      final i = row * stride + col;
      final down = lengths[i + stride];
      final next = lengths[i + 1];
      lengths[i] = left[start + row] == right[start + col]
          ? lengths[i + stride + 1] + 1
          : (down >= next ? down : next);
    }
  }

  var x = start;
  var y = start;
  var leftStart = start;
  var rightStart = start;
  while (x < leftEnd || y < rightEnd) {
    final i = (x - start) * stride + y - start;
    if (x < leftEnd && y < rightEnd && left[x] == right[y]) {
      add(leftStart, x, rightStart, y);
      leftStart = ++x;
      rightStart = ++y;
    } else if (x < leftEnd &&
        (y == rightEnd || lengths[i + stride] >= lengths[i + 1])) {
      x++;
    } else {
      y++;
    }
  }
  add(leftStart, x, rightStart, y);
  return result;
}

List<int> _offsets(List<String> clusters) {
  var offset = 0;
  return [0, for (final cluster in clusters) offset += cluster.length];
}
