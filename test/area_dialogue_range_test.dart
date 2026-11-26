import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  const normal = AreaDialogue(actionId: 25, talkId: '0005', batch: ('', ''));
  const special = AreaDialogue(actionId: 28, talkId: 'S0005', batch: ('', ''));

  test('filters ID with inclusive and open ends', () {
    expect(
      const AreaDialogueRange(start: '25', end: '25').matches(normal),
      isTrue,
    );
    expect(
      const AreaDialogueRange(start: '25', end: '25').matches(special),
      isFalse,
    );
    expect(const AreaDialogueRange(start: '28').matches(special), isTrue);
    expect(const AreaDialogueRange(start: '30', end: '25').error, isNotNull);
    expect(const AreaDialogueRange(start: 'S25').error, isNotNull);
  });

  test('keeps ordinary and special TalkId ranges separate', () {
    const range = AreaDialogueRange(
      field: AreaDialogueNumber.talkId,
      end: 's0005',
    );
    expect(range.error, isNull);
    expect(range.matches(normal), isFalse);
    expect(range.matches(special), isTrue);
    expect(
      const AreaDialogueRange(
        field: AreaDialogueNumber.talkId,
        start: '1',
        end: 'S9',
      ).error,
      isNotNull,
    );
  });
}
