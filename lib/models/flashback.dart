part of '../models.dart';

class FlashbackAnalysis {
  FlashbackAnalysis(Iterable<StoryLine> lines) {
    final counts = <String, int>{};
    for (final line in lines.where((line) => line.isDialogue)) {
      for (final source in sourcesOf(line)) {
        counts.update(source, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    var highestCount = 0;
    for (final entry in counts.entries) {
      if (entry.value <= highestCount) continue;
      highestCount = entry.value;
      _mainSource = entry.key;
    }
  }

  static final _voicePattern = RegExp(r'voice_(.+)_\d+[a-z]?_\d+(?:_?.*)?$');
  static final _cardSuffix = RegExp(r'_\d+[ab]$');
  String? _mainSource;

  static Set<String> sourcesOf(StoryLine line) => {
    for (final voice in line.voiceIds)
      if (!voice.contains('partvoice'))
        if (_voicePattern.firstMatch(voice)?.group(1) case final String source)
          source,
  };

  Set<String> originsOf(StoryLine line) {
    if (!line.isDialogue || _mainSource == null) return const {};
    return {
      for (final source in sourcesOf(line))
        if (source != _mainSource) source,
    };
  }

  static String describe(String source) {
    final value = _withoutPrefix(source);
    final label = switch (value) {
      _
          when value.startsWith('card_') ||
              (value.startsWith('ev_') && _cardSuffix.hasMatch(value)) =>
        UiText.flashback1,
      _ when value.startsWith('ev_') => UiText.flashback2,
      _ when value.startsWith('op_') => UiText.flashback3,
      _ when value.startsWith('ms_') || value.startsWith('unit_') =>
        UiText.flashback4,
      _ => UiText.flashback5,
    };
    return '$label（$source）';
  }

  static String _withoutPrefix(String source) =>
      source.startsWith('sc_') ? source.substring(3) : source;

  static ({String key, int? episode})? eventSource(String source) {
    var value = _withoutPrefix(source);
    final card = value.startsWith('card_') || _cardSuffix.hasMatch(value);
    if (value.startsWith('card_')) value = value.substring(5);
    if (!value.startsWith('ev_')) return null;
    final separator = value.lastIndexOf('_');
    if (separator <= 3) return null;
    final key = value.substring(3, separator);
    if (!card) {
      return (key: key, episode: int.tryParse(value.substring(separator + 1)));
    }
    final character = key.lastIndexOf('_');
    return character <= 0
        ? null
        : (key: key.substring(0, character), episode: null);
  }
}

Map<String, String> resolveFlashbackEvents(
  Set<String> sources, {
  required List<dynamic> events,
  required List<dynamic> eventStories,
  required List<dynamic> actionSets,
  required List<dynamic> releaseConditions,
}) {
  final titles = {
    for (final event in ScriptDocument._mapList(events))
      ScriptDocument._intValue(event['id']): '${event['name'] ?? ''}',
  };
  final storiesByEvent = <int, _FlashbackEvent>{};
  final storiesByEpisode = <int, _FlashbackEvent>{};
  final origins = <String, _FlashbackEvent>{};

  void addOrigin(String key, _FlashbackEvent origin) {
    final previous = origins[key];
    if (previous == null || origin.number < previous.number) {
      origins[key] = origin;
    }
  }

  for (final story in ScriptDocument._mapList(eventStories)) {
    final eventId = ScriptDocument._intValue(story['eventId']);
    final number = ScriptDocument._intValue(story['id']);
    final title = titles[eventId];
    if (eventId <= 0 || number <= 0 || title == null || title.trim().isEmpty) {
      continue;
    }
    final episodes = ScriptDocument._mapList(story['eventStoryEpisodes']);
    final origin = (
      eventId: eventId,
      number: number,
      title: title,
      episodeNumbers: {
        for (final episode in episodes)
          ScriptDocument._intValue(episode['episodeNo']),
      },
    );
    storiesByEvent.putIfAbsent(eventId, () => origin);
    for (final episode in episodes) {
      final id = ScriptDocument._intValue(episode['id']);
      if (id > 0) storiesByEpisode.putIfAbsent(id, () => origin);
      final scenario = '${episode['scenarioId'] ?? ''}';
      final suffix = scenario.lastIndexOf('_');
      if (scenario.startsWith('wl_') && suffix > 3) {
        addOrigin(scenario.substring(0, suffix), origin);
      }
    }
  }

  final actions = {
    for (final action in ScriptDocument._mapList(actionSets))
      ScriptDocument._intValue(action['id']): action,
  };
  final conditions = {
    for (final condition in ScriptDocument._mapList(releaseConditions))
      ScriptDocument._intValue(condition['id']): condition,
  };
  final areaPattern = RegExp(r'^areatalk_(ev|wl)_(.+)_\d+$');
  for (final action in actions.values) {
    final match = areaPattern.firstMatch('${action['scenarioId'] ?? ''}');
    if (match == null) continue;
    final visited = <int>{};
    var actionId = ScriptDocument._intValue(action['id']);
    while (actionId > 0 && visited.add(actionId)) {
      final condition =
          conditions[ScriptDocument._intValue(
            actions[actionId]?['releaseConditionId'],
          )];
      final target = ScriptDocument._intValue(
        condition?['releaseConditionTypeId'],
      );
      final type = condition?['releaseConditionType'];
      if (type == 'action_set') {
        actionId = target;
        continue;
      }
      final origin = type == 'event_story' ? storiesByEpisode[target] : null;
      if (origin != null) {
        addOrigin(
          '${match.group(1) == 'wl' ? 'wl_' : ''}${match.group(2)}',
          origin,
        );
      }
      break;
    }
  }
  for (final entry in const {
    'band_01': 1,
    'shuffle_03': 9,
    'night_': 53,
  }.entries) {
    if (storiesByEvent[entry.value] case final origin?) {
      origins[entry.key] = origin;
    }
  }
  return {
    for (final source in sources)
      if (FlashbackAnalysis.eventSource(source) case final parsed?)
        if (origins[parsed.key] case final origin?)
          source: _flashbackEventLabel(origin, parsed.episode),
  };
}

typedef _FlashbackEvent = ({
  int eventId,
  int number,
  String title,
  Set<int> episodeNumbers,
});

String _flashbackEventLabel(_FlashbackEvent origin, int? voiceEpisode) {
  final title = uiMessages.flashback6('${origin.number}', origin.title);
  if (voiceEpisode == null) return title;
  final episode = voiceEpisode + (origin.eventId == 9 ? 1 : 0);
  return episode > 0 && origin.episodeNumbers.contains(episode)
      ? uiMessages.flashback7(title, '$episode')
      : title;
}
