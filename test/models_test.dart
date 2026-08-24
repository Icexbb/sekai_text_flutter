import 'package:flutter_test/flutter_test.dart';

import 'package:sekai_text_flutter/models.dart';

void main() {
  test('parses GameScript snippets in source order', () {
    const json = '''
    {
      "TalkData": [{"WindowDisplayName":"ichika_01","Body":"こんにちは"}],
      "SpecialEffectData": [{"EffectType":8,"StringVal":"教室"}],
      "Snippets": [
        {"Action":6,"ReferenceIndex":0},
        {"Action":1,"ReferenceIndex":0}
      ]
    }
    ''';

    final script = ScriptDocument.fromJsonText('sample.json', json);
    expect(script.lines.map((line) => line.label), ['场景', 'ichika']);
    expect(script.lines.first.sourceText, '教室');
  });

  test('imports and exports PRSK-style translation text', () {
    final script = ScriptDocument.fromJsonText('sample.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');

    TranslationDocument.applyTo(script, '一歌：你好。');
    expect(script.lines.single.translation, '你好。');
    expect(TranslationDocument.export(script), '一歌：你好。');
    expect(validateLine(script.lines.single).isValid, isTrue);
  });
}
