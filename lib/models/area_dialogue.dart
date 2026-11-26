part of '../models.dart';

typedef AreaDialogueActivity = ({int id, int number, String label});

class AreaDialogue {
  const AreaDialogue({
    required this.actionId,
    required this.talkId,
    required this.batch,
    this.releaseActivity,
    this.additionActivity,
  });

  final int actionId;
  final String? talkId;
  final (String, String) batch;
  final AreaDialogueActivity? releaseActivity;
  final AreaDialogueActivity? additionActivity;

  static final _monthly = RegExp(
    r'monthly_?(\d{4})(?:_|$)',
    caseSensitive: false,
  );
  static final _april = RegExp(
    r'aprilfool_?(\d{4})(?:_|$)',
    caseSensitive: false,
  );
  static final _anniversary = RegExp(
    r'(?:^|_)(\d+)(?:st|nd|rd|th)aniv(?:_|$)',
    caseSensitive: false,
  );

  static (String, String) _batch(Map<String, dynamic> action) {
    final scenario = '${action['scenarioId'] ?? ''}';
    final monthly = _monthly.firstMatch(scenario)?.group(1);
    if (monthly != null) {
      final month = int.parse(monthly.substring(2));
      if (month >= 1 && month <= 12) {
        return (
          'monthly:$monthly',
          '每月对话 · 20${monthly.substring(0, 2)}-${monthly.substring(2)}',
        );
      }
    }
    final april = _april.firstMatch(scenario)?.group(1);
    if (april != null) return ('aprilfool:$april', '愚人节 · $april');
    final anniversary = _anniversary.firstMatch(scenario)?.group(1);
    if (anniversary != null) {
      return ('anniversary:$anniversary', '$anniversary 周年对话');
    }
    if (action['actionSetType'] == 'limited') return ('limited', '其他限定对话');
    return ('other', '其他更新／未归类');
  }

  static Map<int, AreaDialogue> _read(
    List<Map<String, dynamic>> actions,
    List<dynamic> releaseConditions,
    List<dynamic> eventStories,
    List<dynamic> events,
  ) {
    final number = StoryCatalog._intValue;
    final names = {
      for (final event in StoryCatalog._mapList(events))
        number(event['id']): '${event['name'] ?? ''}',
    };
    final stories =
        StoryCatalog._mapList(eventStories)
            .where(
              (story) =>
                  StoryCatalog._mapList(story['eventStoryEpisodes'])
                      .isNotEmpty &&
                  names.containsKey(number(story['eventId'] ?? story['id'])),
            )
            .toList()
          ..sort((a, b) => number(a['id']).compareTo(number(b['id'])));
    final activities = <int, AreaDialogueActivity>{};
    final episodes = <int, AreaDialogueActivity>{};
    for (final (index, story) in stories.indexed) {
      final id = number(story['eventId'] ?? story['id']);
      final activity = activities.putIfAbsent(
        id,
        () => (
          id: id,
          number: index + 1,
          label: '第 ${index + 1} 期 · ${names[id]}（ID $id）',
        ),
      );
      for (final episode in StoryCatalog._mapList(
        story['eventStoryEpisodes'],
      )) {
        final id = number(episode['id']);
        if (id > 0) episodes[id] = activity;
      }
    }
    final conditions = {
      for (final condition in StoryCatalog._mapList(releaseConditions))
        number(condition['id']): condition,
    };
    final byId = {for (final action in actions) number(action['id']): action};
    final resolved = <int, AreaDialogueActivity?>{};
    AreaDialogueActivity? resolve(int id) {
      final visited = <int>{};
      AreaDialogueActivity? result;
      while (visited.add(id)) {
        if (resolved.containsKey(id)) {
          result = resolved[id];
          break;
        }
        final condition = conditions[number(byId[id]?['releaseConditionId'])];
        final target = number(condition?['releaseConditionTypeId']);
        if (condition?['releaseConditionType'] == 'action_set' && target > 0) {
          id = target;
          continue;
        }
        if (condition?['releaseConditionType'] == 'event_story') {
          result = episodes[target];
        }
        break;
      }
      for (final id in visited) {
        resolved[id] = result;
      }
      return result;
    }

    final talkIds = <int, String>{};
    var normal = 0;
    var special = 0;
    for (final action in actions) {
      final scenario = '${action['scenarioId'] ?? ''}';
      final type = '${action['actionSetType'] ?? ''}';
      if (scenario.isEmpty ||
          scenario == 'none' ||
          type.isEmpty ||
          type == 'none') {
        continue;
      }
      final id = number(action['id']);
      talkIds[id] = type == 'normal'
          ? (++normal).toString().padLeft(4, '0')
          : 'S${(++special).toString().padLeft(4, '0')}';
    }

    final batches = byId.map((id, action) => MapEntry(id, _batch(action)));
    bool regular(int id) =>
        byId[id]?['actionSetType'] == 'normal' && batches[id]!.$1 == 'other';
    final hasAnchor = byId.keys.any((id) => regular(id) && resolve(id) != null);
    AreaDialogueActivity? latest;
    final result = <int, AreaDialogue>{};
    for (final id in byId.keys.toList()..sort()) {
      final release = resolve(id);
      final isRegular = regular(id);
      if (isRegular &&
          release != null &&
          release.number > (latest?.number ?? 0)) {
        latest = release;
      }
      result[id] = AreaDialogue(
        actionId: id,
        talkId: talkIds[id],
        batch: isRegular && latest == null && hasAnchor
            ? ('initial', '初始对话（推断）')
            : batches[id]!,
        releaseActivity: release,
        additionActivity: isRegular ? latest : null,
      );
    }
    return result;
  }
}

enum AreaDialogueFilter {
  type('对话类型'),
  batch('更新批次'),
  release('解锁活动'),
  addition('追加活动（推断）'),
  archive('归档日期');

  const AreaDialogueFilter(this.label);
  final String label;

  (String, String) option(StoryChapter chapter) {
    final dialogue = chapter.areaDialogue!;
    return switch (this) {
      type => (
        chapter.actionSetType.isEmpty ? 'unclassified' : chapter.actionSetType,
        switch (chapter.actionSetType) {
          'normal' => '普通',
          'limited' => '限定',
          '' => '未分类',
          final type => '其他（$type）',
        },
      ),
      batch => dialogue.batch,
      release => _activity(dialogue.releaseActivity, '无活动关联／未归类'),
      addition => _activity(dialogue.additionActivity, '初始／特殊批次／未归类'),
      archive => switch (archiveDay(chapter.archivePublishedAt)?.year) {
        final int year => ('$year', '$year 年'),
        null => ('unknown', '年份未知'),
      },
    };
  }

  static (String, String) _activity(
    AreaDialogueActivity? activity,
    String unknown,
  ) => activity == null
      ? ('unknown', unknown)
      : ('${activity.id}', activity.label);

  static DateTime? archiveDay(int value) {
    if (value <= 0 || value > 253402268399999) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      value,
      isUtc: true,
    ).add(const Duration(hours: 9));
  }

  static String archiveDate(int value) =>
      archiveDay(value)?.toIso8601String().substring(0, 10) ?? '未设置归档日期';
}
