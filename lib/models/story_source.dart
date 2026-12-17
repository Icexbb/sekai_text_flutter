part of '../models.dart';

enum StoryCategory { main, event, special, character, area, greet }

extension StoryCategoryLabel on StoryCategory {
  String get displayLabel => localizeLabel(label);

  String get label => switch (this) {
    StoryCategory.main => SourceText.flashback4,
    StoryCategory.event => SourceText.flashback2,
    StoryCategory.special => SourceText.storySource1,
    StoryCategory.character => SourceText.storySource2,
    StoryCategory.area => SourceText.storySource3,
    StoryCategory.greet => SourceText.storySource4,
  };
}

const storyDirectoryCategories = <StoryCategory>[
  StoryCategory.main,
  StoryCategory.event,
  StoryCategory.special,
  StoryCategory.character,
  StoryCategory.area,
];

class StoryDataSource {
  const StoryDataSource({
    required this.name,
    required this.cacheKey,
    required this.sourceTemplate,
    required this.storageBaseUrl,
    required this.actionSetTemplate,
    required this.memberStoryTemplate,
    required this.eventStoryTemplate,
    required this.specialStoryTemplate,
    required this.unitStoryTemplate,
    required this.systemVoiceTemplate,
    this.eventBannerTemplate,
    this.usageWeight = 1,
  });

  final String name;
  final String cacheKey;
  final String sourceTemplate;
  final String storageBaseUrl;
  final String actionSetTemplate;
  final String memberStoryTemplate;
  final String eventStoryTemplate;
  final String specialStoryTemplate;
  final String unitStoryTemplate;
  final String systemVoiceTemplate;
  final String? eventBannerTemplate;
  final int usageWeight;
  static const automatic = SourceText.storySource5;

  static const sekaiBest = StoryDataSource(
    name: 'Sekai Best',
    cacheKey: 'sekai_best',
    sourceTemplate:
        'https://sekai-world.github.io/sekai-master-db-diff/{type}.json',
    storageBaseUrl: 'https://storage.sekai.best/sekai-jp-assets/',
    actionSetTemplate: 'scenario/actionset/{abName}/{scenarioId}.asset',
    memberStoryTemplate: 'character/member/{abName}/{scenarioId}.asset',
    eventStoryTemplate: 'event_story/{abName}/scenario/{scenarioId}.asset',
    specialStoryTemplate: 'scenario/special/{abName}/{scenarioId}.asset',
    unitStoryTemplate: 'scenario/unitstory/{abName}/{scenarioId}.asset',
    systemVoiceTemplate: 'sound/systemvoice/{abName}/{voiceId}.mp3',
    eventBannerTemplate: 'home/banner/{assetbundleName}/{assetbundleName}.png',
  );

  static const harukiNeo = StoryDataSource(
    name: 'Haruki NEO',
    cacheKey: 'haruki_neo',
    sourceTemplate: 'https://sekai-master-direct.haruki.seiunx.com/haruki-sekai-master/master/{type}.json',
    storageBaseUrl:
        'https://production-sekai-assets.neo.bot.haruki.seiunx.com/jp-assets/',
    actionSetTemplate: 'startapp/scenario/actionset/{abName}/{scenarioId}.json',
    memberStoryTemplate: 'startapp/character/member/{abName}/{scenarioId}.json',
    eventStoryTemplate:
        'ondemand/event_story/{abName}/scenario/{scenarioId}.json',
    specialStoryTemplate:
        'startapp/scenario/special/{abName}/{scenarioId}.json',
    unitStoryTemplate: 'startapp/scenario/unitstory/{abName}/{scenarioId}.json',
    systemVoiceTemplate: 'startapp/sound/systemvoice/{abName}/{voiceId}.mp3',
  );

  static const presets = [sekaiBest, harukiNeo];

  String indexUrl(String type) => sourceTemplate.replaceFirst('{type}', type);

  String actionSetUrl(String assetName, String scenarioId) =>
      _assetUrl(actionSetTemplate, assetName, scenarioId);

  String memberStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(memberStoryTemplate, assetName, scenarioId);

  String eventStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(eventStoryTemplate, assetName, scenarioId);

  String specialStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(specialStoryTemplate, assetName, scenarioId);

  String unitStoryUrl(String assetName, String scenarioId) =>
      _assetUrl(unitStoryTemplate, assetName, scenarioId);

  String systemVoiceUrl(String assetName, String voiceId) =>
      '$storageBaseUrl${systemVoiceTemplate.replaceAll('{abName}', assetName).replaceAll('{voiceId}', voiceId)}';

  static String cardImageName(bool trained) =>
      trained ? 'card_after_training.png' : 'card_normal.png';

  Uri? artworkUri(StoryCollection story, {bool trained = false}) {
    final bundle = story.artworkBundle;
    if (bundle.isEmpty || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(bundle)) {
      return null;
    }
    if (story.category == StoryCategory.event && !trained) {
      final template = eventBannerTemplate;
      final storyBundle = story.chapters.firstOrNull?.assetName ?? '';
      if (template == null ||
          (template.contains('{abName}') && storyBundle.isEmpty)) {
        return null;
      }
      return Uri.parse(
        '$storageBaseUrl${template.replaceAll('{assetbundleName}', bundle).replaceAll('{abName}', Uri.encodeComponent(storyBundle))}',
      );
    }
    if (story.category != StoryCategory.character ||
        (trained && !story.hasTrainedArtwork)) {
      return null;
    }
    final folder = memberStoryTemplate
        .substring(0, memberStoryTemplate.lastIndexOf('/') + 1)
        .replaceAll('{abName}', bundle);
    return Uri.parse('$storageBaseUrl$folder${cardImageName(trained)}');
  }

  static StoryDataSource fromName(String? name) => presets.firstWhere(
    (source) => source.name == name,
    orElse: () => sekaiBest,
  );

  String _assetUrl(String template, String assetName, String scenarioId) =>
      '$storageBaseUrl${template.replaceAll('{abName}', assetName).replaceAll('{scenarioId}', scenarioId)}';
}
