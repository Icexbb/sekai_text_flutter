import 'package:flutter_test/flutter_test.dart';
import 'package:sekai_text_flutter/models.dart';

void main() {
  test('counts voice origins once per dialogue and skips partial voices', () {
    StoryLine dialogue(List<String> ids) => StoryLine(
      sourceIndex: 0,
      kind: StoryLineKind.dialogue,
      speaker: '一歌',
      sourceText: '',
      voiceIds: ids,
    );
    final lines = [
      dialogue(['voice_ev_old_01_01_001', 'voice_ev_old_01_01_002']),
      dialogue(['voice_ev_current_01_01_001', 'partvoice_ev_old_01_01_002']),
      dialogue(['voice_ev_current_01_01_002', 'voice_ev_old_01_01_003']),
      dialogue(['voice_ev_current_01_01_004']),
    ];
    final analysis = FlashbackAnalysis(lines);
    expect(analysis.originsOf(lines.first), {'ev_old_01'});
    expect(analysis.originsOf(lines[1]), isEmpty);
    expect(analysis.originsOf(lines[2]), {'ev_old_01'});
    expect(FlashbackAnalysis(lines.take(2)).originsOf(lines.first), isEmpty);
  });

  test('uses event story number and resolves chained area unlocks', () {
    expect(
      resolveFlashbackEvents(
        {'ev_band_22_01', 'sc_card_ev_band_22_ichika_4a', 'ev_missing_01'},
        events: [
          {'id': 400, 'name': '活动名称'},
        ],
        eventStories: [
          {
            'id': 51,
            'eventId': 400,
            'eventStoryEpisodes': [
              {'id': 812, 'episodeNo': 1},
            ],
          },
        ],
        actionSets: [
          {
            'id': 9,
            'scenarioId': 'areatalk_ev_band_22_01',
            'releaseConditionId': 10,
          },
          {'id': 8, 'releaseConditionId': 11},
        ],
        releaseConditions: [
          {
            'id': 10,
            'releaseConditionType': 'action_set',
            'releaseConditionTypeId': 8,
          },
          {
            'id': 11,
            'releaseConditionType': 'event_story',
            'releaseConditionTypeId': 812,
          },
        ],
      ),
      {
        'ev_band_22_01': '第 51 期 · 活动名称 · 第 1 话',
        'sc_card_ev_band_22_ichika_4a': '第 51 期 · 活动名称',
      },
    );
  });
}
