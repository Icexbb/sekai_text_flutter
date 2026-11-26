import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/models.dart';

ScriptDocument _script() => ScriptDocument.fromJsonText('unrelated.json', '''
{
  "ScenarioId": "episode_01",
  "Snippets": [{"Action": 6}, {"Action": 1}, {"Action": 6}, {"Action": 6}],
  "TalkData": [{"WindowDisplayName": "一歌", "Body": "原文"}],
  "SpecialEffectData": [
    {"EffectType": 6},
    {"EffectType": 18, "StringVal": "学校"},
    {"EffectType": 8, "StringVal": "标题"}
  ]
}
''');

const _translation = r'''
# 文件名与剧本标识无关
@version:2
@scenario:episode_01
@banner:003

@marker:002
 地点：学校
@dialog:001[]
 \@正文
# 忽略注释

\#第二段
\\文字\N
''';

void main() {
  test(
    'exports untranslated bodies from source and preserves explicit v2 blanks',
    () {
      final script = _script();
      script.lines[1].setBodyState(TranslationBodyState.original);
      script.lines[2].setBodyState(TranslationBodyState.intentionallyEmpty);
      final snapshot = script.copy();
      expect(snapshot.lines.map((line) => line.bodyState), [
        TranslationBodyState.untranslated,
        TranslationBodyState.original,
        TranslationBodyState.intentionallyEmpty,
      ]);
      expect(TranslationDocument.export(script), '一歌：原文\n学校\n标题');

      final v2 = TranslationDocument.exportV2(script);
      final restored = _script();
      TranslationDocument.applyTo(restored, v2);
      expect(restored.lines[0].translation, '原文');
      expect(
        restored.lines[2].bodyState,
        TranslationBodyState.intentionallyEmpty,
      );
      TranslationDocument.applyTo(restored, v2, asReference: true);
      expect(restored.lines[2].hasEmptyReference, isTrue);
      restored.lines[2].translation = '标题译文';
      TranslationDocument.adoptReference(
        restored.lines[2],
        adoptSpeaker: false,
      );
      expect(
        restored.lines[2].bodyState,
        TranslationBodyState.intentionallyEmpty,
      );
    },
  );

  test(
    'imports reordered v2 entries and round trips escaped multiline text',
    () {
      final script = _script();
      final input = '\uFEFF${_translation.replaceAll('\n', '\r\n')}';
      final report = TranslationDocument.applyTo(script, input);
      expect(report.matchedCount, 3);
      expect(script.lines[0].translation, '@正文\n\n#第二段\n\\文字\\N');
      expect(script.lines[1].translation, '地点：学校');
      expect(script.lines[2].translation, '');
      final exported = TranslationDocument.exportV2(script);
      expect(exported, contains('@dialog:001[]'));
      expect(exported, contains('@marker:002'));
      expect(exported, contains('@banner:003'));
      final reference = _script();
      TranslationDocument.applyTo(reference, exported, asReference: true);
      expect(
        reference.lines.map((line) => line.reference),
        script.lines.map((line) => line.translation),
      );
      expect(reference.lines.map((line) => line.translation), ['', '', '']);
    },
  );

  test(
    'validates v2 before updating either the project or its edit history',
    () {
      final script = _script();
      script.lines.first.translation = '已有正文';
      final before = ProjectSnapshot.create(script).toJson();
      for (final invalid in [
        _translation.replaceFirst('episode_01', 'episode_02'),
        _translation.replaceFirst('@version:2', '@version:3'),
        _translation.replaceFirst('@version:2', ''),
        _translation.replaceFirst('@banner:003\n', ''),
        _translation.replaceFirst('@banner:003', '@marker:003'),
        _translation.replaceFirst('@dialog:001[]', '@dialog:001'),
        '$_translation\n@marker:2\n重复条目',
        '$_translation\n@unknown:1',
      ]) {
        expect(
          () => TranslationDocument.applyTo(
            script,
            invalid,
            beforeApply: () => fail('invalid file reached mutation'),
          ),
          throwsFormatException,
        );
        expect(
          ProjectSnapshot.create(script).toJson()['lines'],
          before['lines'],
        );
      }
    },
  );

  test(
    'migrates old project IDs and retains them after reordering and reopening',
    () {
      final oldJson = ProjectSnapshot.create(_script()).toJson();
      for (final line in oldJson['lines'] as List<Map<String, dynamic>>) {
        line.remove('originalNumber');
      }
      final migrated = ProjectSnapshot.fromJson(oldJson).script;
      expect(migrated.moveLine(0, 1), isTrue);
      final reopened = ProjectSnapshot.fromJson(
        ProjectSnapshot.create(migrated).toJson(),
      ).script;
      TranslationDocument.applyTo(reopened, _translation);
      expect(reopened.lines.first.translation, '地点：学校');
      expect(reopened.lines[1].translation, startsWith('@正文'));
      reopened.removeLineAt(0);
      expect(
        () => TranslationDocument.exportV2(reopened),
        throwsFormatException,
      );
      expect(
        () => TranslationDocument.applyTo(reopened, _translation),
        throwsFormatException,
      );
    },
  );
}
