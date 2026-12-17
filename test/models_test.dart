import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:sekai_text_flutter/models.dart';

void main() {
  test('legacy card cache prefixes do not leak into translation file names', () {
    const old =
        'card_source_cf4310c699a8c27c_res013_no058-1508-res013_no058_013058_tsukasa01.json';
    expect(ScriptDocument(name: old, lines: []).exportStem, '013058_tsukasa01');
    expect(
      ScriptDocument(
        name: 'eventStory_sekai_best_bundle_event_227_01.json',
        scenarioId: 'event_227_01',
        lines: [],
      ).exportStem,
      'event_227_01',
    );
    expect(
      ScriptDocument(
        name: '自定义_标题.asset',
        scenarioId: 'other',
        lines: [],
      ).exportStem,
      '自定义_标题',
    );
  });

  test('loads official character metadata and matches speaker names', () {
    final directory = CharacterDirectory.fromJson(
      gameCharacters: [
        {
          'id': 1,
          'firstName': '星乃',
          'givenName': '一歌',
          'modelName': '01ichika',
          'unit': 'light_sound',
        },
      ],
      character2ds: [
        {'id': 101, 'characterId': 1, 'assetName': '01ichika'},
      ],
    );

    final profile = directory.findBySpeaker('一歌');
    expect(profile?.displayName, '星乃一歌');
    expect(profile?.avatarLabel, '一');
    expect(profile?.unitLabel, 'Leo/need');
    expect(profile?.assetName, '01ichika');
    expect(directory.findBySpeaker('ichika')?.id, 1);
    expect(directory.findByCharacter2dId(101)?.id, 1);
  });

  test('supports translation replacement, clearing and snapshot restore', () {
    final script = ScriptDocument(
      name: 'history.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '原文',
          translation: '你好，世界',
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.scene,
          speaker: '场景',
          sourceText: '教室',
          translation: '你好',
        ),
      ],
    );
    final snapshot = script.copy();
    expect(script.replaceTranslations('你好', '您好'), 2);
    expect(script.lines.map((line) => line.translation), ['您好，世界', '您好']);
    expect(script.clearTranslations(), 2);
    script.restoreFrom(snapshot);
    expect(script.lines.map((line) => line.translation), ['你好，世界', '你好']);
  });

  test('identifies lines that still need translation', () {
    final untranslated = StoryLine(
      sourceIndex: 0,
      kind: StoryLineKind.dialogue,
      speaker: '一歌',
      sourceText: '原文',
    );
    final translated = StoryLine(
      sourceIndex: 1,
      kind: StoryLineKind.scene,
      speaker: '场景',
      sourceText: '地点',
      translation: '地点',
    );

    expect(untranslated.isUntranslated, isTrue);
    expect(translated.isUntranslated, isFalse);
  });

  test('normalizes dialogue punctuation without changing scene lines', () {
    final script = ScriptDocument(
      name: 'normalize.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '原文',
          translation: '欸…… (真的吗?)!',
          proofread: true,
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.scene,
          speaker: '场景',
          sourceText: '教室',
          translation: 'Scene...',
        ),
      ],
    );

    expect(script.normalizeTranslations(), 1);
    expect(script.lines[0].translation, '诶...... （真的吗？）！');
    expect(script.normalizeTranslations(), 0);
    expect(script.lines[0].proofread, isFalse);
    expect(script.lines[1].translation, 'Scene...');
  });

  test('fills source text as a reversible Japanese draft', () {
    final script = ScriptDocument(
      name: 'draft.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: 'こんにちは\n元気？',
          translation: '你好。',
          speakerTranslation: '星乃一歌',
          proofread: true,
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.scene,
          speaker: '场景',
          sourceText: '教室',
          translation: '教室',
        ),
      ],
    );

    expect(script.fillSourceTranslations(), 1);
    expect(script.lines[0].translation, 'こんにちは\n元気？');
    expect(script.lines[0].speakerTranslation, isEmpty);
    expect(script.lines[0].proofread, isFalse);
    expect(script.lines[1].translation, '教室');
  });

  test('parses GameScript snippets in source order', () {
    const json = '''
    {
      "TalkData": [{"WindowDisplayName":"ichika_01","Body":"こんにちは","WhenFinishCloseWindow":1,"TalkCharacters":[{"Character2dId":101}],"Voices":[{"VoiceId":"voice_001"}]}],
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
    expect(script.lines.last.voiceIds, ['voice_001']);
    expect(script.lines.last.windowDisplayName, 'ichika_01');
    expect(script.lines.last.closeWindow, isTrue);
    expect(script.lines.last.character2dId, 101);
    expect(script.lines.first.effectType, 8);
  });

  test('loads GameScript JSON with a UTF-8 BOM', () {
    final script = ScriptDocument.fromJsonText(
      'bom.json',
      '\uFEFF{"TalkData":[],"SpecialEffectData":[],"Snippets":[]}',
    );
    expect(script.lines, isEmpty);
  });

  test('derives dialog shake state from GameScript effects', () {
    final script = ScriptDocument.fromJsonText('shake.json', '''
    {
      "TalkData": [{"WindowDisplayName":"一歌_01","Body":"震动"}],
      "SpecialEffectData": [
        {"EffectType":6,"Duration":20},
        {"EffectType":26,"Duration":0}
      ],
      "Snippets": [
        {"Action":1,"ReferenceIndex":0},
        {"Action":6,"ReferenceIndex":0},
        {"Action":6,"ReferenceIndex":1}
      ]
    }
    ''');
    expect(script.lines.single.shake, isTrue);
  });

  test('consumes talks and effects in SekaiTools snippet order', () {
    final script = ScriptDocument.fromJsonText('order.json', '''
    {
      "TalkData": [
        {"WindowDisplayName":"first_01","Body":"第一句"},
        {"WindowDisplayName":"second_01","Body":"第二句"}
      ],
      "SpecialEffectData": [
        {"EffectType":6,"Duration":0},
        {"EffectType":8,"StringVal":"教室"}
      ],
      "Snippets": [
        {"Action":6,"ReferenceIndex":1},
        {"Action":1,"ReferenceIndex":1},
        {"Action":6,"ReferenceIndex":0},
        {"Action":1,"ReferenceIndex":0}
      ]
    }
    ''');

    expect(script.lines.map((line) => line.label), ['first', '场景', 'second']);
    expect(script.lines[1].sourceText, '教室');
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

  test('ignores a UTF-8 BOM before the first translation speaker', () {
    final script = ScriptDocument.fromJsonText('bom-translation.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');

    final report = TranslationDocument.applyTo(script, '\uFEFF一歌：你好。');

    expect(report.matchedCount, 1);
    expect(report.typeMismatchCount, 0);
    expect(script.lines.single.speakerTranslation, '一歌');
    expect(script.lines.single.translation, '你好。');
    expect(script.lines.single.mismatch, isFalse);
  });

  test('builds main, event and special story catalog entries', () {
    final catalog = StoryCatalog.fromJson(
      events: [
        {'id': 7, 'name': '测试活动', 'assetbundleName': 'event_007'},
      ],
      eventStories: [
        {
          'id': 70,
          'eventId': 7,
          'eventStoryEpisodes': [
            {'title': '第一话', 'episodeNo': 1, 'scenarioId': 'event_story_01'},
          ],
        },
      ],
      unitStories: [
        {
          'seq': 1,
          'unit': 'light_sound',
          'assetbundleName': 'unitstory_01',
          'chapters': [
            {
              'episodes': [
                {'title': '开篇', 'scenarioId': 'unit_story_01'},
              ],
            },
            {
              'assetbundleName': 'unitstory_02',
              'episodes': [
                {'title': '新篇', 'scenarioId': 'unit_story_02'},
              ],
            },
          ],
        },
      ],
      specialStories: [
        {
          'assetbundleName': 'special_01',
          'episodes': [
            {'title': '特别篇', 'scenarioId': 'special_story_01'},
          ],
        },
      ],
      cards: [
        {'id': 101, 'characterId': 1, 'assetbundleName': 'res001_no001'},
        {'id': 102, 'characterId': 2, 'assetbundleName': 'res002_no001'},
        {'id': 103, 'characterId': 3, 'assetbundleName': 'res003_no001'},
      ],
      cardEpisodes: [
        {
          'id': 1,
          'seq': 1,
          'cardId': 101,
          'title': '前篇',
          'scenarioId': '001001_ichika01',
          'assetbundleName': 'res001_no001',
        },
        {
          'id': 2,
          'seq': 2,
          'cardId': 101,
          'title': '后篇',
          'scenarioId': '001001_ichika02',
          'assetbundleName': 'res001_no001',
        },
        {'cardId': 102, 'seq': 1, 'scenarioId': 'saki_01'},
        {'cardId': 103, 'seq': 1, 'scenarioId': 'honami_01'},
      ],
      actionSets: [
        {
          'id': 201,
          'areaId': 2,
          'scenarioId': 'area_talk_01',
          'isNextGrade': true,
        },
      ],
      areas: [
        {'id': 2, 'name': '宫益坂女子学园', 'isBaseArea': true},
      ],
    );

    expect(catalog.mainStories.single.title, 'Leo/need');
    final mainEpisodes = catalog.mainStories.single.chapters;
    expect(
      mainEpisodes.map(
        (episode) => (episode.mainChapterNumber, episode.mainEpisodeNumber),
      ),
      [(1, 1), (2, 1)],
    );
    expect(mainEpisodes.last.url, contains('/unitstory_02/'));
    expect(
      mainEpisodes.last.displayName,
      '主线剧情-Leo_need-第2章第01话-unit_story_02.json',
    );
    expect(
      catalog.eventStories.single.chapters.single.displayName,
      '活动剧情-测试活动-第01话-event_story_01.json',
    );
    const old =
        'eventStory_source_cf4310c699a8c27c_event_007_event_story_01.json';
    expect(catalog.legacyDownloadLabels([old, 'unknown.json']), {
      old: '活动剧情-测试活动-第01话-event_story_01.json',
    });
    expect(
      catalog.areaStories.single.chapters.single.displayName,
      '地图对话-宫益坂女子学园-对话201-area_talk_01.json',
    );
    expect(
      catalog.characterStories.first.chapters.last.displayName,
      '角色剧情-星乃一歌 · # 101-第02话-001001_ichika02.json',
    );

    expect(catalog.eventStories.single.title, '测试活动');
    expect(catalog.eventStories.single.eventNumber, 1);
    expect(catalog.eventStories.single.eventId, 7);
    expect(catalog.eventStories.single.catalogLabel, '# 1 · 活动 ID 7 · 测试活动');
    expect(catalog.eventStories.single.chapters.single.title, '第 1 话 · 第一话');
    expect(
      catalog.eventStories.single.chapters.single.url,
      contains('/event_007/scenario/event_story_01.asset'),
    );
    expect(
      catalog.specialStories.single.chapters.single.displayName,
      '特殊剧情-special_01-第01话-special_story_01.json',
    );
    expect(catalog.characterStories, hasLength(3));
    expect(
      catalog.characterStories
          .singleWhere((story) => story.characterIds.single == 1)
          .chapters
          .first
          .url,
      contains('/res001_no001/001001_ichika01.asset'),
    );
    expect(
      catalog.characterStories
          .expand((story) => story.chapters)
          .map((chapter) => chapter.scenarioId),
      containsAll(<String>[
        '001001_ichika01',
        '001001_ichika02',
        'saki_01',
        'honami_01',
      ]),
    );
    expect(
      catalog.areaStories.single.chapters.single.url,
      contains('/group2/area_talk_01.asset'),
    );
    expect(catalog.areaStories.single.chapters.single.isBaseArea, isTrue);
    expect(catalog.areaStories.single.chapters.single.isNextGrade, isTrue);
  });

  test('builds story URLs from the selected SekaiTools data source', () {
    final catalog = StoryCatalog.fromJson(
      events: [
        {'id': 7, 'name': '测试活动', 'assetbundleName': 'event_007'},
      ],
      eventStories: [
        {
          'id': 7,
          'eventStoryEpisodes': [
            {'scenarioId': 'event_story_01'},
          ],
        },
      ],
      unitStories: const [],
      specialStories: const [],
      source: StoryDataSource.harukiNeo,
    );

    expect(catalog.source.name, 'Haruki NEO');
    expect(
      catalog.eventStories.single.chapters.single.url,
      'https://production-sekai-assets.neo.bot.haruki.seiunx.com/jp-assets/ondemand/event_story/event_007/scenario/event_story_01.json',
    );
  });

  test('prefers EventStory asset bundle for event story URLs', () {
    final catalog = StoryCatalog.fromJson(
      events: [
        {'id': 7, 'name': '测试活动', 'assetbundleName': 'game_event_007'},
      ],
      eventStories: [
        {
          'id': 7,
          'assetbundleName': 'event_story_007',
          'eventStoryEpisodes': [
            {'scenarioId': 'event_story_01'},
          ],
        },
      ],
      unitStories: const [],
      specialStories: const [],
    );

    expect(
      catalog.eventStories.single.chapters.single.url,
      contains('/event_story_007/scenario/event_story_01.asset'),
    );
  });

  test('uses official episode numbers and safe localized file names across mirrors', () {
    for (final source in StoryDataSource.presets) {
      final catalog = StoryCatalog.fromJson(
        source: source,
        events: [
          {'id': 1, 'name': '夏/日:星空', 'assetbundleName': 'summer'},
        ],
        eventStories: [
          {
            'id': 1,
            'eventStoryEpisodes': [
              {'scenarioId': 'episode_07', 'episodeNo': 7},
              {'scenarioId': 'bonus'},
            ],
          },
        ],
        unitStories: const [],
        specialStories: [
          {
            'title': '星空🌟' * 100,
            'assetbundleName': 'long',
            'episodes': [
              {'scenarioId': 'special_01'},
            ],
          },
        ],
      );
      expect(catalog.eventStories.single.chapters.map((c) => c.fileName), [
        'episode_07.json',
        'bonus.json',
      ]);
      expect(catalog.eventStories.single.chapters.map((c) => c.displayName), [
        '活动剧情-夏_日_星空-第07话-episode_07.json',
        '活动剧情-夏_日_星空-第02话-bonus.json',
      ]);
      final long = catalog.specialStories.single.chapters.single.displayName;
      expect(utf8.encode(long).length, lessThanOrEqualTo(230));
      expect(long, endsWith('-第01话-special_01.json'));
    }
  });

  test('keeps same scenario IDs from different stories in separate files', () {
    final catalog = StoryCatalog.fromJson(
      events: [
        {'id': 1, 'name': '活动 1', 'assetbundleName': 'event_1'},
        {'id': 2, 'name': '活动 2', 'assetbundleName': 'event_2'},
      ],
      eventStories: [
        {
          'id': 1,
          'eventStoryEpisodes': [
            {'scenarioId': 'event_story_01'},
          ],
        },
        {
          'id': 2,
          'eventStoryEpisodes': [
            {'scenarioId': 'event_story_01'},
          ],
        },
      ],
      unitStories: const [],
      specialStories: const [],
    );

    final files = [
      for (final story in catalog.eventStories)
        for (final chapter in story.chapters) chapter.displayName,
    ];
    expect(files, hasLength(2));
    expect(files.toSet(), hasLength(2));
  });

  test('sorts numeric story and area IDs instead of string IDs', () {
    final catalog = StoryCatalog.fromJson(
      events: [
        {'id': 2, 'name': '活动 2', 'assetbundleName': 'event_2'},
        {'id': 10, 'name': '活动 10', 'assetbundleName': 'event_10'},
      ],
      eventStories: [
        {
          'id': 2,
          'eventStoryEpisodes': [
            {'scenarioId': 'episode_01'},
          ],
        },
        {
          'id': 10,
          'eventStoryEpisodes': [
            {'scenarioId': 'episode_01'},
          ],
        },
      ],
      unitStories: const [],
      specialStories: const [],
      actionSets: [
        {'id': 1002, 'areaId': 1, 'scenarioId': 'area_02'},
        {'id': 201, 'areaId': 1, 'scenarioId': 'area_01'},
      ],
    );

    expect(catalog.eventStories.map((story) => story.id), [
      'event:10',
      'event:2',
    ]);
    expect(catalog.areaStories.single.chapters.map((chapter) => chapter.id), [
      'area:201:area_01',
      'area:1002:area_02',
    ]);
  });

  test('keeps SekaiTools event filters and World Bloom characters', () {
    final catalog = StoryCatalog.fromJson(
      events: [
        {
          'id': 7,
          'name': 'World Bloom 测试',
          'eventType': 'world_bloom',
          'assetbundleName': 'event_007',
        },
      ],
      eventStories: [
        {
          'id': 7,
          'eventStoryEpisodes': [
            {'scenarioId': 'event_story_01'},
          ],
        },
      ],
      worldBlooms: [
        {
          'eventId': 7,
          'worldBloomChapterType': 'game_character',
          'gameCharacterId': 27,
        },
        {
          'eventId': 7,
          'worldBloomChapterType': 'support_character',
          'gameCharacterId': 2,
        },
      ],
      unitStories: const [],
      specialStories: const [],
    );

    final collection = catalog.eventStories.single;
    expect(collection.eventType, 'world_bloom');
    expect(collection.characterIds, [21]);
    expect(collection.chapters.single.characterIds, [21]);
  });

  test('removes legacy event prefixes from the display name', () {
    const story = StoryCollection(
      id: 'event:227',
      title: '# 224 · 活动 ID 227 · Leo/need Memories',
      category: StoryCategory.event,
      chapters: [],
      eventNumber: 224,
    );
    expect(story.displayTitle, 'Leo/need Memories');
    expect(story.catalogLabel, '# 224 · 活动 ID 227 · Leo/need Memories');
  });

  test('groups activities by their catalog number in ranges of fifty', () {
    const groupStarts = {1: 1, 50: 1, 51: 51, 100: 51, 101: 101, 224: 201};
    for (final entry in groupStarts.entries) {
      final activity = StoryCollection(
        id: 'event:${entry.key + 3}',
        title: '测试活动',
        category: StoryCategory.event,
        chapters: const [],
        eventNumber: entry.key,
      );
      expect(activity.eventGroupStart, entry.value);
    }
  });

  test('uses SekaiTools story directory categories', () {
    expect(storyDirectoryCategories.map((category) => category.label), [
      '主线剧情',
      '活动剧情',
      '特殊剧情',
      '角色剧情',
      '地图对话',
    ]);
  });

  test('uses the SekaiTools card story category and ordering', () {
    final catalog = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: const [],
      cards: [
        {'id': 101, 'characterId': 1, 'assetbundleName': 'res001_no001'},
        {'id': 201, 'characterId': 2, 'assetbundleName': 'res002_no001'},
      ],
      cardEpisodes: [
        {'cardId': 101, 'seq': 1, 'scenarioId': 'ichika_01'},
        {'cardId': 201, 'seq': 1, 'scenarioId': 'saki_01'},
      ],
    );

    expect(catalog.characterStories, hasLength(2));
    expect(catalog.characterStories.map((story) => story.characterIds.single), [
      1,
      2,
    ]);
    expect(catalog.characterStories.first.title, '星乃一歌 · # 101');
    expect(catalog.characterStories.first.releaseAt, isNull);
    expect(StoryCategory.character.label, '角色剧情');
    expect(StoryCatalog.characterLabel(6), '桐谷遥');
  });

  test('keeps special stories as separate SekaiTools collections', () {
    final catalog = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: [
        {
          'id': 2,
          'title': '第二个特殊故事',
          'assetbundleName': 'special_02',
          'startAt': '1735689600000',
          'endAt': 1735776000000,
          'episodes': [
            {'scenarioId': 'special_02_01'},
          ],
        },
        {
          'id': 1,
          'title': '第一个特殊故事',
          'assetbundleName': 'special_01',
          'startAt': 0,
          'episodes': [
            {'scenarioId': 'special_01_01'},
          ],
        },
      ],
    );

    expect(catalog.specialStories.map((story) => story.title), [
      '第一个特殊故事',
      '第二个特殊故事',
    ]);
    expect(catalog.specialStories.first.startAt, isNull);
    expect(catalog.specialStories.first.endAt, isNull);
    expect(
      catalog.specialStories.last.startAt,
      DateTime.fromMillisecondsSinceEpoch(1735689600000),
    );
    expect(
      catalog.specialStories.last.endAt,
      DateTime.fromMillisecondsSinceEpoch(1735776000000),
    );
  });

  test('keeps all card rarities in the character story category', () {
    final catalog = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: const [],
      cards: [
        {
          'id': 1,
          'characterId': 1,
          'cardRarityType': 'rarity_1',
          'assetbundleName': 'res001_no001',
          'releaseAt': 1601391600000,
        },
        {
          'id': 2,
          'characterId': 1,
          'cardRarityType': 'rarity_4',
          'assetbundleName': 'res001_no010',
          'releaseAt': 1604062800000,
        },
        {
          'id': 3,
          'characterId': 2,
          'cardRarityType': 'rarity_birthday',
          'assetbundleName': 'res002_no011',
          'prefix': 'お誕生日おめでとう',
          'releaseAt': 1606741200000,
        },
      ],
      cardEpisodes: [
        {'cardId': 1, 'seq': 1, 'scenarioId': 'initial_01'},
        {'cardId': 2, 'seq': 1, 'scenarioId': 'special_01'},
        {'cardId': 3, 'seq': 1, 'scenarioId': 'birthday_01'},
      ],
    );

    expect(catalog.characterStories, hasLength(3));
    final birthday = catalog.characterStories.last;
    expect(birthday.cardTitle, 'お誕生日おめでとう');
    expect(
      birthday.releaseAt,
      DateTime.fromMillisecondsSinceEpoch(1606741200000),
    );
    expect(birthday.characterIds, [2]);
    expect(birthday.cardRarity, 'rarity_birthday');
    expect(birthday.cardNumber, '3');
    expect(
      catalog.characterStories
          .expand((story) => story.chapters)
          .map((chapter) => chapter.scenarioId),
      containsAll(<String>['initial_01', 'special_01', 'birthday_01']),
    );
  });

  test(
    'generates translatable main screen voice scripts from SekaiTools data',
    () {
      final catalog = StoryCatalog.fromJson(
        events: const [],
        eventStories: const [],
        unitStories: const [],
        specialStories: const [],
        systemLive2ds: [
          {
            'id': 10,
            'characterId': 1,
            'serif': 'おはよう\n一歌。',
            'voice': 'home_001',
            'assetbundleName': '01ichika',
            'publishedAt': 200,
          },
        ],
      );

      expect(catalog.greetStories.single.title, '星乃一歌');
      final chapter = catalog.greetStories.single.chapters.single;
      expect(chapter.generatedContent, isNotNull);
      expect(chapter.voiceId, 'home_001');
      expect(chapter.fileName, 'home_001.json');
      expect(chapter.displayName, '主界面语音-星乃一歌-语音10-home_001.json');
      final script = ScriptDocument.fromJsonText(
        chapter.displayName,
        chapter.generatedContent!,
      );
      expect(script.lines.single.sourceText, 'おはよう\n一歌。');
      expect(script.lines.single.voiceIds, [
        'systemvoice:sekai_best:01ichika:home_001',
      ]);
    },
  );

  test('supports main screen voice browsing grouped by time', () {
    final catalog = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: const [],
      systemLive2ds: [
        {
          'id': 1,
          'characterId': 1,
          'serif': '秋のセリフ',
          'voice': 'system_autumn_001',
          'assetbundleName': '01ichika',
          'publishedAt': 1704067200000,
        },
        {
          'id': 2,
          'characterId': 2,
          'serif': '記念日のセリフ',
          'voice': 'system_anniversary_002_add2025_001',
          'assetbundleName': '02saki',
          'publishedAt': 1735689600000,
        },
      ],
    );

    expect(catalog.greetStories, hasLength(2));
    expect(catalog.greetTimeStories, hasLength(2));
    expect(
      catalog.greetTimeStories.map((story) => story.title),
      containsAll(<String>['秋季语音 2024', '天马咲希·纪念日语音 2025']),
    );
    expect(
      catalog.forGreetSort(byTime: true).first.chapters.single.voiceId,
      'system_anniversary_002_add2025_001',
    );
  });

  test('uses source-specific special story asset bundle rules', () {
    final best = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: [
        {
          'assetbundleName': 'special_parent',
          'episodes': [
            {'scenarioId': 'special_01', 'assetbundleName': 'special_episode'},
          ],
        },
      ],
    );
    final haruki = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: [
        {
          'assetbundleName': 'special_parent',
          'episodes': [
            {'scenarioId': 'special_01', 'assetbundleName': 'special_episode'},
          ],
        },
      ],
      source: StoryDataSource.harukiNeo,
    );

    expect(
      best.specialStories.single.chapters.single.url,
      contains('/special_parent/'),
    );
    expect(
      haruki.specialStories.single.chapters.single.url,
      contains('/special_episode/'),
    );
  });

  test('does not fabricate card story URLs without official card episodes', () {
    final catalog = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: const [],
      cards: [
        {'id': 1, 'characterId': 1, 'assetbundleName': 'res001_no001'},
      ],
    );

    expect(catalog.characterStories, isEmpty);
  });

  test('maps area titles through areas and character2ds metadata', () {
    final catalog = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: const [],
      areas: [
        {'id': 3, 'name': '购物中心', 'subName': '入口'},
      ],
      character2ds: [
        {'id': 301, 'characterId': 1},
        {'id': 302, 'characterId': 2},
      ],
      actionSets: [
        {
          'id': 201,
          'areaId': 3,
          'scenarioId': 'area_01',
          'characterIds': [301, 302],
        },
      ],
    );

    expect(
      catalog.areaStories.single.chapters.single.title,
      '购物中心 入口 · ichika·saki',
    );
  });

  test('preserves SekaiTools action set metadata for area stories', () {
    final catalog = StoryCatalog.fromJson(
      events: const [],
      eventStories: const [],
      unitStories: const [],
      specialStories: const [],
      areas: [
        {'id': 1, 'name': '宫殿'},
      ],
      actionSets: [
        {
          'id': 201,
          'areaId': 1,
          'scenarioId': 'area_talk_01',
          'scriptId': 'script_201',
          'actionSetType': 'normal',
          'isNextGrade': true,
          'archivePublishedAt': 1700000000,
          'releaseConditionId': 42,
        },
      ],
    );

    final chapter = catalog.areaStories.single.chapters.single;
    expect(chapter.scenarioId, 'area_talk_01');
    expect(chapter.scriptId, 'script_201');
    expect(chapter.actionSetType, 'normal');
    expect(chapter.isNextGrade, isTrue);
    expect(chapter.archivePublishedAt, 1700000000);
    expect(chapter.releaseConditionId, 42);
  });

  test(
    'groups map dialogue by place and preserves SekaiTools classifications',
    () {
      final catalog = StoryCatalog.fromJson(
        events: [
          {'id': 7, 'name': '活动', 'assetbundleName': 'event_7'},
        ],
        eventStories: [
          {
            'id': 4,
            'eventId': 7,
            'eventStoryEpisodes': [
              {'id': 71, 'scenarioId': 'episode'},
            ],
          },
        ],
        unitStories: const [],
        specialStories: const [],
        areas: [
          {'id': 1, 'name': '学校'},
          {'id': 2, 'name': '公园'},
        ],
        actionSets: [
          {
            'id': 100,
            'areaId': 99,
            'scenarioId': 'hidden',
            'actionSetType': 'normal',
          },
          {
            'id': 101,
            'areaId': 1,
            'scenarioId': 'initial',
            'actionSetType': 'normal',
          },
          {
            'id': 102,
            'areaId': 2,
            'scenarioId': 'unlock',
            'actionSetType': 'normal',
            'releaseConditionId': 42,
          },
          {
            'id': 103,
            'areaId': 1,
            'scenarioId': 'followup',
            'actionSetType': 'normal',
            'releaseConditionId': 43,
          },
          {
            'id': 104,
            'areaId': 2,
            'scenarioId': 'area_monthly_2412_01',
            'actionSetType': 'limited',
          },
          {
            'id': 105,
            'areaId': 2,
            'scenarioId': 'none',
            'actionSetType': 'normal',
          },
        ],
        releaseConditions: [
          {
            'id': 42,
            'releaseConditionType': 'event_story',
            'releaseConditionTypeId': 71,
          },
          {
            'id': 43,
            'releaseConditionType': 'action_set',
            'releaseConditionTypeId': 102,
          },
        ],
      );
      expect(catalog.areaStories.map((place) => place.title), ['学校', '公园']);
      final [initial, chained] = catalog.areaStories.first.chapters;
      final [unlock, monthly] = catalog.areaStories.last.chapters;
      expect(initial.areaDialogue!.talkId, '0002');
      expect(initial.areaDialogue!.batch.$1, 'initial');
      expect(chained.areaDialogue!.releaseActivity?.id, 7);
      expect(unlock.areaDialogue!.additionActivity?.id, 7);
      expect(monthly.areaDialogue!.talkId, 'S0001');
      expect(monthly.areaDialogue!.batch, ('monthly:2412', '每月对话 · 2024-12'));
      expect(monthly.areaDialogue!.additionActivity, isNull);
    },
  );

  test('round-trips a translation project snapshot', () {
    final script = ScriptDocument.fromJsonText('sample.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');
    script.lines.single.translation = '你好。';
    script.lines.single.reference = '您好。';

    final snapshot = ProjectSnapshot.create(script);
    final saved = snapshot.withScrollOffset(184.5);
    final restored = ProjectSnapshot.fromJson(saved.toJson());

    expect(restored.name, 'sample');
    expect(restored.script.lines.single.translation, '你好。');
    expect(restored.script.lines.single.reference, '您好。');
    expect(restored.script.sourceJson, script.sourceJson);
    expect(restored.scrollOffset, 184.5);
  });

  test('recognizes the exported project snapshot shape', () {
    final snapshot = ProjectSnapshot.create(
      ScriptDocument(name: 'snapshot.json', lines: const []),
    );
    final json = snapshot.toJson();

    expect(ProjectSnapshot.isSnapshotJson(json), isTrue);
    expect(
      ProjectSnapshot.isSnapshotJson({'TalkData': [], 'Snippets': []}),
      isFalse,
    );
  });

  test('sanitizes imported project identifiers before persistence', () {
    final project = ProjectSnapshot.fromJson({
      'id': r'..\..\outside',
      'name': '外部项目',
      'lines': [],
    });

    expect(project.id, matches(RegExp(r'^[A-Za-z0-9_-]{1,64}$')));
    expect(project.id, isNot(contains('..')));
    expect(project.id, isNot(contains('\\')));
  });

  test(
    'allows independent translation breaks and flags more than three lines',
    () {
      final script = ScriptDocument.fromJsonText('sample.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"第一行\\n第二行"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');
      final line = script.lines.single;
      expect(line.sourceText, '第一行\n第二行');

      line.translation = '译文一。\n译文二。';
      expect(TranslationDocument.export(script), '一歌：译文一。\\N译文二。');

      line.translation = '只保留一行。';
      line.reference = '参考一。\n参考二。\n参考三。';
      expect(validateLine(line).isValid, isTrue);
      line.translation = '一。\r\n二。\n三。\n四。';
      line.reference = '一。\n二。\n三。\n四。';
      expect(validateLine(line).messages, ['译文超过 3 行', '校对参考超过 3 行']);
    },
  );

  test('exports PRSK-compatible output without line break markers', () {
    final script = ScriptDocument(
      name: 'export.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '第一行\n第二行',
          translation: '译文一\n译文二',
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.scene,
          speaker: '场景',
          sourceText: '地点',
          translation: '上方\n下方',
        ),
      ],
    );

    expect(TranslationDocument.export(script), '一歌：译文一\\N译文二\n上方\\N下方');
    expect(
      TranslationDocument.export(script, saveLineBreakMarkers: false),
      '一歌：译文一译文二\n上方\n下方',
    );
  });

  test('tracks proofread state and extra reference lines', () {
    final script = ScriptDocument.fromJsonText('sample.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');

    TranslationDocument.applyTo(
      script,
      '一歌：参考译文。\n一歌：多余的一行。',
      asReference: true,
    );
    expect(script.lines.single.reference, '参考译文。');
    expect(script.lines.single.proofread, isFalse);
    expect(script.referenceExtras, ['一歌：多余的一行。']);

    TranslationDocument.adoptReference(script.lines.single);
    expect(script.lines.single.translation, '参考译文。');
    expect(script.lines.single.proofread, isTrue);
  });

  test('clears reference text without changing the current translation', () {
    final script = ScriptDocument.fromJsonText('sample.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');
    script.lines.single.translation = '当前译文。';
    TranslationDocument.applyTo(
      script,
      '星乃一歌：参考译文。\n一歌：多余参考。',
      asReference: true,
    );

    expect(script.clearReferences(), 2);
    expect(script.lines.single.translation, '当前译文。');
    expect(script.lines.single.reference, isEmpty);
    expect(script.lines.single.referenceSpeaker, isEmpty);
    expect(script.lines.single.proofread, isFalse);
    expect(script.referenceExtras, isEmpty);
  });

  test('keeps translation imports aligned to GameScript event order', () {
    final script = ScriptDocument.fromJsonText('order.json', '''
    {"TalkData":[
      {"WindowDisplayName":"一歌_01","Body":"第一句"},
      {"WindowDisplayName":"咲希_01","Body":"第二句"}
    ],"SpecialEffectData":[],"Snippets":[
      {"Action":1,"ReferenceIndex":0},
      {"Action":1,"ReferenceIndex":1}
    ]}
    ''');

    final report = TranslationDocument.applyTo(script, '一歌：第一句。\n错误场景行');
    expect(script.lines[0].mismatch, isFalse);
    expect(script.lines[1].mismatch, isTrue);
    expect(script.translationExtras, isEmpty);
    expect(report.sourceCount, 2);
    expect(report.importedCount, 2);
    expect(report.matchedCount, 1);
    expect(report.typeMismatchCount, 1);
    expect(report.missingCount, 0);
    expect(report.extraCount, 0);
    expect(report.hasIssues, isTrue);
  });

  test('marks missing translation events as alignment problems', () {
    final script = ScriptDocument.fromJsonText('missing.json', '''
    {"TalkData":[
      {"WindowDisplayName":"一歌_01","Body":"第一句"},
      {"WindowDisplayName":"咲希_01","Body":"第二句"}
    ],"SpecialEffectData":[],"Snippets":[
      {"Action":1,"ReferenceIndex":0},
      {"Action":1,"ReferenceIndex":1}
    ]}
    ''');

    final report = TranslationDocument.applyTo(script, '一歌：第一句。');
    expect(script.lines.first.mismatch, isFalse);
    expect(script.lines.last.translation, isEmpty);
    expect(script.lines.last.mismatch, isTrue);
    expect(script.lines.last.proofread, isFalse);
    expect(report.matchedCount, 1);
    expect(report.missingCount, 1);
    expect(report.extraCount, 0);
  });

  test('reports extra translation lines for proofreading diagnostics', () {
    final script = ScriptDocument.fromJsonText('extra.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"第一句"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');

    final report = TranslationDocument.applyTo(
      script,
      '一歌：第一句。\n场景多出来了。',
      asReference: true,
    );

    expect(report.asReference, isTrue);
    expect(report.matchedCount, 1);
    expect(report.extraCount, 1);
    expect(report.summary, contains('多出 1'));
    expect(script.referenceExtras, ['场景：场景多出来了。']);
  });

  test('keeps translated speaker names in the SekaiTools format', () {
    final script = ScriptDocument.fromJsonText('speaker.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');

    TranslationDocument.applyTo(script, '星乃一歌：你好。');
    expect(script.lines.single.mismatch, isFalse);
    expect(script.lines.single.effectiveSpeaker, '星乃一歌');
    expect(TranslationDocument.export(script), '星乃一歌：你好。');
  });

  test('edits and synchronizes translated speaker names', () {
    final script = ScriptDocument(
      name: 'speakers.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '第一句',
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.scene,
          speaker: '场景',
          sourceText: '教室',
          translation: '教室',
        ),
        StoryLine(
          sourceIndex: 2,
          kind: StoryLineKind.dialogue,
          speaker: '一歌',
          sourceText: '第二句',
          proofread: true,
        ),
      ],
    );

    expect(script.replaceSpeakerTranslations('一歌', '星乃一歌'), 2);
    expect(script.lines[0].effectiveSpeaker, '星乃一歌');
    expect(script.lines[2].effectiveSpeaker, '星乃一歌');
    expect(script.lines[2].proofread, isFalse);
    expect(TranslationDocument.export(script), '星乃一歌：第一句\n教室\n星乃一歌：第二句');
  });

  test('does not hide an event mismatch when adopting a reference', () {
    final script = ScriptDocument.fromJsonText('mismatch.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');
    TranslationDocument.applyTo(script, '场景：错误类型。', asReference: true);

    TranslationDocument.adoptReference(script.lines.single);
    expect(script.lines.single.translation, '错误类型。');
    expect(script.lines.single.mismatch, isTrue);
    expect(script.lines.single.proofread, isFalse);
  });

  test(
    'keeps translation alignment problems when loading a valid reference',
    () {
      final script = ScriptDocument.fromJsonText('mismatch-sources.json', '''
    {"TalkData":[{"WindowDisplayName":"一歌_01","Body":"こんにちは"}],"SpecialEffectData":[],"Snippets":[{"Action":1,"ReferenceIndex":0}]}
    ''');
      TranslationDocument.applyTo(script, '场景：译文类型错误。');
      expect(script.lines.single.translationMismatch, isTrue);

      TranslationDocument.applyTo(script, '一歌：参考译文。', asReference: true);
      expect(script.lines.single.referenceMismatch, isFalse);
      expect(script.lines.single.mismatch, isTrue);

      expect(script.clearReferences(), 1);
      expect(script.lines.single.mismatch, isTrue);
      expect(script.lines.single.translationMismatch, isTrue);
    },
  );

  test('supports inserting, merging and removing dialogue events', () {
    final script = ScriptDocument.fromJsonText('sample.json', '''
    {"TalkData":[
      {"WindowDisplayName":"一歌_01","Body":"第一句"},
      {"WindowDisplayName":"一歌_01","Body":"第二句"},
      {"WindowDisplayName":"咲希_01","Body":"第三句"}
    ],"SpecialEffectData":[],"Snippets":[
      {"Action":1,"ReferenceIndex":0},
      {"Action":1,"ReferenceIndex":1},
      {"Action":1,"ReferenceIndex":2}
    ]}
    ''');

    script.lines[0].translation = '第一句。';
    script.lines[1].translation = '第二句。';
    script.lines[1].speakerTranslation = '星乃一歌';
    script.lines[1].referenceSpeaker = '星乃一歌';
    script.insertDialogueAfter(0);
    expect(script.lines[1].inserted, isTrue);
    expect(script.lines[1].speaker, '一歌');
    expect(script.mergeLineWithNext(1), isTrue);
    expect(script.lines, hasLength(3));
    expect(script.lines[1].speakerTranslation, '星乃一歌');
    expect(script.lines[1].referenceSpeaker, '星乃一歌');
    script.removeLineAt(1);
    expect(script.lines.map((line) => line.sourceIndex), [0, 1]);
  });

  test('moves an event across dialogue boundaries and marks it for review', () {
    final script = ScriptDocument.fromJsonText('sample.json', '''
    {"TalkData":[
      {"WindowDisplayName":"一歌_01","Body":"第一句"},
      {"WindowDisplayName":"咲希_01","Body":"第二句"},
      {"WindowDisplayName":"一歌_01","Body":"第三句"}
    ],"SpecialEffectData":[],"Snippets":[
      {"Action":1,"ReferenceIndex":0},
      {"Action":1,"ReferenceIndex":1},
      {"Action":1,"ReferenceIndex":2}
    ]}
    ''');

    script.lines[1].translation = '已确认';
    script.lines[1].proofread = true;
    expect(script.moveLine(1, -1), isTrue);
    expect(script.lines.map((line) => line.speaker), ['咲希', '一歌', '一歌']);
    expect(script.lines.first.mismatch, isTrue);
    expect(script.lines.first.proofread, isFalse);
    expect(script.lines.map((line) => line.sourceIndex), [0, 1, 2]);
    expect(script.moveLine(0, -1), isFalse);
  });

  test('moves multiple selected events while preserving their order', () {
    final script = ScriptDocument(
      name: 'batch.json',
      lines: [
        StoryLine(
          sourceIndex: 0,
          kind: StoryLineKind.dialogue,
          speaker: 'A',
          sourceText: '一',
        ),
        StoryLine(
          sourceIndex: 1,
          kind: StoryLineKind.dialogue,
          speaker: 'B',
          sourceText: '二',
        ),
        StoryLine(
          sourceIndex: 2,
          kind: StoryLineKind.dialogue,
          speaker: 'C',
          sourceText: '三',
        ),
        StoryLine(
          sourceIndex: 3,
          kind: StoryLineKind.dialogue,
          speaker: 'D',
          sourceText: '四',
        ),
      ],
    );

    expect(script.moveLines([script.lines[1], script.lines[3]], 1), isTrue);
    expect(script.lines.map((line) => line.speaker), ['A', 'C', 'B', 'D']);
    expect(script.lines[2].mismatch, isTrue);
    expect(script.lines[3].mismatch, isTrue);
    expect(script.moveLines([script.lines[0]], -1), isFalse);
  });

  test('validates dialogue punctuation without flagging scene punctuation', () {
    final dialogue = StoryLine(
      sourceIndex: 0,
      kind: StoryLineKind.dialogue,
      speaker: '一歌',
      sourceText: '原文',
      translation: '欸...真的吗?',
    );
    final dialogueMessages = validateLine(dialogue).messages.join('；');
    expect(dialogueMessages, contains('六个半角句号'));
    expect(dialogueMessages, contains('中文标点'));
    expect(dialogueMessages, contains('欸'));
    for (final invalid in ['……', '…', '.....', '.......', '．…．']) {
      dialogue.translation = '等等$invalid';
      expect(validateLine(dialogue).messages.join(), contains('六个半角句号'));
      expect(ScriptDocument.normalizeTranslation(dialogue), isTrue);
      expect(dialogue.translation, '等等......');
      expect(validateLine(dialogue).isValid, isTrue);
    }
    dialogue.translation = '数值为 1.5......';
    expect(validateLine(dialogue).isValid, isTrue);
    expect(ScriptDocument.normalizeTranslation(dialogue), isFalse);

    final scene = StoryLine(
      sourceIndex: 1,
      kind: StoryLineKind.scene,
      speaker: '场景',
      sourceText: 'Scene',
      translation: '地点名称',
    );
    expect(validateLine(scene).isValid, isTrue);
  });
}
