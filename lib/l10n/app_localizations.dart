import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Android 原生文件导入失败
  ///
  /// In zh, this message translates to:
  /// **'无法读取外部文件'**
  String get androidReadExternalFileFailed;

  /// 底部导航的项目页标签
  ///
  /// In zh, this message translates to:
  /// **'项目'**
  String get projectsTab;

  /// 底部导航的下载页标签
  ///
  /// In zh, this message translates to:
  /// **'下载'**
  String get downloadsTab;

  /// 底部导航的编辑页标签
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get editorTab;

  /// 底部导航的设置页标签
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTab;

  /// 界面文案 · main
  ///
  /// In zh, this message translates to:
  /// **'无法初始化应用数据目录，请检查设备存储空间和目录权限后重启。\n{value1}'**
  String main1(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'当前项目保存失败'**
  String get appShell1;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'当前译文仍在编辑器中。可以重试保存，或导出项目快照备份。'**
  String get appShell2;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'留在当前项目'**
  String get appShell3;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'导出快照'**
  String get appShell4;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'重试保存'**
  String get appShell5;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'文件没有可编辑的剧本事件'**
  String get appShell6;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'打开剧本失败：{value1}'**
  String appShell7(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'已从系统文件打开 {value1} 个剧本事件'**
  String appShell8(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'打开系统文件失败：{value1}'**
  String appShell9(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'已收到 {value1}，请先打开剧本再加载翻译文件'**
  String appShell10(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'加载系统翻译文件失败：{value1}'**
  String appShell11(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'打开翻译文件：{value1}'**
  String appShell12(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'请选择这个系统文件在当前剧本中的用途。'**
  String get appShell13;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get appShell14;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'加载为译文'**
  String get appShell15;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'加载为校对文件'**
  String get appShell16;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'请先打开剧本，再加载译文或校对文件'**
  String get appShell17;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'加载下载翻译文件失败：{value1}'**
  String appShell18(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'替换校对参考？'**
  String get appShell19;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'替换当前译文？'**
  String get appShell20;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'当前校对参考将被“{value1}”替换。'**
  String appShell21(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'当前译文将被“{value1}”替换。'**
  String appShell22(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get appShell23;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'项目文件顶层必须是对象'**
  String get appShell24;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'项目文件不是 Sekai Text 项目快照'**
  String get appShell25;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'项目导入失败：{value1}'**
  String appShell26(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'覆盖本地项目？'**
  String get appShell27;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'本地已有“{value1}”的项目快照。继续导入会覆盖本地译文、校对状态和滚动位置。'**
  String appShell28(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'覆盖'**
  String get appShell29;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'无法写入导入的项目'**
  String get appShell30;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'已导入项目：{value1}'**
  String appShell31(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'已取消导出'**
  String get appShell32;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'项目已导出'**
  String get appShell33;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'项目导出失败：{value1}'**
  String appShell34(String value1);

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'已打开项目快照分享面板'**
  String get appShell35;

  /// 界面文案 · app_shell
  ///
  /// In zh, this message translates to:
  /// **'项目分享失败：{value1}'**
  String appShell36(String value1);

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'每月对话 · 20{value1}-{value2}'**
  String areaDialogue1(String value1, String value2);

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'愚人节 · {value1}'**
  String areaDialogue2(String value1);

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'{value1} 周年对话'**
  String areaDialogue3(String value1);

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'其他限定对话'**
  String get areaDialogue4;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'其他更新／未归类'**
  String get areaDialogue5;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 期 · {value2}（ID {value3}）'**
  String areaDialogue6(String value1, String value2, String value3);

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'初始对话（推断）'**
  String get areaDialogue7;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'对话类型'**
  String get areaDialogue8;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'更新批次'**
  String get areaDialogue9;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'解锁活动'**
  String get areaDialogue10;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'追加活动（推断）'**
  String get areaDialogue11;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'归档日期'**
  String get areaDialogue12;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get areaDialogue13;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'限定'**
  String get areaDialogue14;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'未分类'**
  String get areaDialogue15;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'其他（{value1}）'**
  String areaDialogue16(String value1);

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'无活动关联／未归类'**
  String get areaDialogue17;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'初始／特殊批次／未归类'**
  String get areaDialogue18;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'{value1} 年'**
  String areaDialogue19(String value1);

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'年份未知'**
  String get areaDialogue20;

  /// 界面文案 · area_dialogue
  ///
  /// In zh, this message translates to:
  /// **'未设置归档日期'**
  String get areaDialogue21;

  /// 界面文案 · area_dialogue_range
  ///
  /// In zh, this message translates to:
  /// **'请输入正整数 TalkId，可加 S 前缀'**
  String get areaDialogueRange1;

  /// 界面文案 · area_dialogue_range
  ///
  /// In zh, this message translates to:
  /// **'请输入正整数 ID'**
  String get areaDialogueRange2;

  /// 界面文案 · area_dialogue_range
  ///
  /// In zh, this message translates to:
  /// **'TalkId 范围两端须同为普通或特殊编号'**
  String get areaDialogueRange3;

  /// 界面文案 · area_dialogue_range
  ///
  /// In zh, this message translates to:
  /// **'起始编号不能大于结束编号'**
  String get areaDialogueRange4;

  /// 界面文案 · flashback
  ///
  /// In zh, this message translates to:
  /// **'卡面剧情'**
  String get flashback1;

  /// 界面文案 · flashback
  ///
  /// In zh, this message translates to:
  /// **'活动剧情'**
  String get flashback2;

  /// 界面文案 · flashback
  ///
  /// In zh, this message translates to:
  /// **'主线序章'**
  String get flashback3;

  /// 界面文案 · flashback
  ///
  /// In zh, this message translates to:
  /// **'主线剧情'**
  String get flashback4;

  /// 界面文案 · flashback
  ///
  /// In zh, this message translates to:
  /// **'未知剧情'**
  String get flashback5;

  /// 界面文案 · flashback
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 期 · {value2}'**
  String flashback6(String value1, String value2);

  /// 界面文案 · flashback
  ///
  /// In zh, this message translates to:
  /// **'{value1} · 第 {value2} 话'**
  String flashback7(String value1, String value2);

  /// 界面文案 · project_snapshot
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get projectSnapshot1;

  /// 界面文案 · project_snapshot
  ///
  /// In zh, this message translates to:
  /// **'{value1}'**
  String projectSnapshot2(String value1);

  /// 界面文案 · project_snapshot
  ///
  /// In zh, this message translates to:
  /// **'未命名项目'**
  String get projectSnapshot3;

  /// 界面文案 · script_document
  ///
  /// In zh, this message translates to:
  /// **'剧本缺少有效的 ScenarioId'**
  String get scriptDocument1;

  /// 界面文案 · script_document
  ///
  /// In zh, this message translates to:
  /// **'当前事件与原剧本不一致，请恢复原剧本事件或使用旧 TXT'**
  String get scriptDocument2;

  /// 界面文案 · script_document
  ///
  /// In zh, this message translates to:
  /// **'剧本 JSON 顶层必须是对象'**
  String get scriptDocument3;

  /// 界面文案 · script_document
  ///
  /// In zh, this message translates to:
  /// **'场景'**
  String get scriptDocument4;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get storyCatalog1;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'前篇'**
  String get storyCatalog2;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'后篇'**
  String get storyCatalog3;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'第{value1}话'**
  String storyCatalog4(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'活动 ID {value1}'**
  String storyCatalog5(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'未知组合'**
  String get storyCatalog6;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'第{value1}章{value2}'**
  String storyCatalog7(String value1, String value2);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'活动 {value1}'**
  String storyCatalog8(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'角色{value1}'**
  String storyCatalog9(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'地图 {value1}'**
  String storyCatalog10(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'对话{value1}'**
  String storyCatalog11(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'语音{value1}'**
  String storyCatalog12(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'春季语音'**
  String get storyCatalog13;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'夏季语音'**
  String get storyCatalog14;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'秋季语音'**
  String get storyCatalog15;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'冬季语音'**
  String get storyCatalog16;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'新年语音'**
  String get storyCatalog17;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'节分语音'**
  String get storyCatalog18;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'情人节语音'**
  String get storyCatalog19;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'女儿节语音'**
  String get storyCatalog20;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'白情语音'**
  String get storyCatalog21;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'愚人节语音'**
  String get storyCatalog22;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'七夕语音'**
  String get storyCatalog23;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'万圣节语音'**
  String get storyCatalog24;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'圣诞节语音'**
  String get storyCatalog25;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'年末语音'**
  String get storyCatalog26;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'生日语音'**
  String get storyCatalog27;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'纪念日语音'**
  String get storyCatalog28;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'系统语音{value1}'**
  String storyCatalog29(String value1);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'系统语音'**
  String get storyCatalog30;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'生日卡'**
  String get storyCatalog31;

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 话 · {value2}'**
  String storyCatalog32(String value1, String value2);

  /// 界面文案 · story_catalog
  ///
  /// In zh, this message translates to:
  /// **'25时、ナイトコードで。'**
  String get storyCatalog33;

  /// 界面文案 · story_line
  ///
  /// In zh, this message translates to:
  /// **'未译'**
  String get storyLine1;

  /// 界面文案 · story_line
  ///
  /// In zh, this message translates to:
  /// **'有意留空'**
  String get storyLine2;

  /// 界面文案 · story_line
  ///
  /// In zh, this message translates to:
  /// **'沿用原文'**
  String get storyLine3;

  /// 界面文案 · story_line
  ///
  /// In zh, this message translates to:
  /// **'已译'**
  String get storyLine4;

  /// 界面文案 · story_line
  ///
  /// In zh, this message translates to:
  /// **'旁白'**
  String get storyLine5;

  /// 界面文案 · story_source
  ///
  /// In zh, this message translates to:
  /// **'特殊剧情'**
  String get storySource1;

  /// 界面文案 · story_source
  ///
  /// In zh, this message translates to:
  /// **'角色剧情'**
  String get storySource2;

  /// 界面文案 · story_source
  ///
  /// In zh, this message translates to:
  /// **'地图对话'**
  String get storySource3;

  /// 界面文案 · story_source
  ///
  /// In zh, this message translates to:
  /// **'主界面语音'**
  String get storySource4;

  /// 界面文案 · story_source
  ///
  /// In zh, this message translates to:
  /// **'自动'**
  String get storySource5;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'校对参考'**
  String get translationDocument1;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'译文'**
  String get translationDocument2;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'匹配 {value1}'**
  String translationDocument3(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'类型不一致 {value1}'**
  String translationDocument4(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'缺失 {value1}'**
  String translationDocument5(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'多出 {value1}'**
  String translationDocument6(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'已加载{value1}：原稿 {value2} 行，文件 {value3} 行（{value4}）'**
  String translationDocument7(
    String value1,
    String value2,
    String value3,
    String value4,
  );

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'TXT v2 第 {value1} 行：{value2}'**
  String translationDocument8(String value1, String value2);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'正文前缺少条目标记'**
  String get translationDocument9;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'第一条有效行必须是 @version:2'**
  String get translationDocument10;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'@scenario 重复或位置不合法'**
  String get translationDocument11;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'剧本标识不匹配，当前剧本为 {value1}'**
  String translationDocument12(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'缺少 @scenario'**
  String get translationDocument13;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'未知标签或条目标记格式错误'**
  String get translationDocument14;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'条目编号或说话人格式错误'**
  String get translationDocument15;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'重复条目 @{value1}'**
  String translationDocument16(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'条目 @{value1} 的类型或编号与原剧本不匹配'**
  String translationDocument17(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'TXT v2 缺少版本或剧本标识'**
  String get translationDocument18;

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'TXT v2 缺少条目 @{value1}'**
  String translationDocument19(String value1);

  /// 界面文案 · translation_document
  ///
  /// In zh, this message translates to:
  /// **'对话 {value1} 的说话人包含换行'**
  String translationDocument20(String value1);

  /// 界面文案 · translation_rules
  ///
  /// In zh, this message translates to:
  /// **'请填写匹配规则和检查提示'**
  String get translationRules1;

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'译文为空'**
  String get translationValidation1;

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'译文超过 {value1} 行'**
  String translationValidation2(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'校对参考超过 {value1} 行'**
  String translationValidation3(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行：{value2}'**
  String translationValidation4(String value1, String value2);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行为空'**
  String translationValidation5(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行省略号应使用六个半角句号“{value2}”'**
  String translationValidation6(String value1, String value2);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行建议使用全角括号“（）”'**
  String translationValidation7(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行建议使用中文标点'**
  String translationValidation8(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行建议将“欸”改为“诶”'**
  String translationValidation9(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行句尾缺少标点'**
  String translationValidation10(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行括号/引号前缺少标点'**
  String translationValidation11(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行标点重复'**
  String translationValidation12(String value1);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行加权长度超过 {value2}'**
  String translationValidation13(String value1, String value2);

  /// 界面文案 · translation_validation
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行破折号建议使用“——”'**
  String translationValidation14(String value1);

  /// 后台下载进度通知，下载插件在运行时替换任务名称和进度
  ///
  /// In zh, this message translates to:
  /// **'正在下载：{displayName} · {progress}'**
  String backgroundDownload1(String displayName, String progress);

  /// 后台下载完成通知
  ///
  /// In zh, this message translates to:
  /// **'已完成：{displayName}'**
  String backgroundDownload2(String displayName);

  /// 后台下载失败通知
  ///
  /// In zh, this message translates to:
  /// **'下载失败：{displayName}'**
  String backgroundDownload3(String displayName);

  /// 后台下载暂停通知
  ///
  /// In zh, this message translates to:
  /// **'已暂停：{displayName}'**
  String backgroundDownload4(String displayName);

  /// 后台下载取消通知
  ///
  /// In zh, this message translates to:
  /// **'已取消：{displayName}'**
  String backgroundDownload5(String displayName);

  /// 界面文案 · background_download
  ///
  /// In zh, this message translates to:
  /// **'后台下载失败{value1}'**
  String backgroundDownload6(String value1);

  /// 界面文案 · background_download
  ///
  /// In zh, this message translates to:
  /// **'后台下载任务不存在'**
  String get backgroundDownload7;

  /// 界面文案 · catalog
  ///
  /// In zh, this message translates to:
  /// **'没有可用的故事数据源'**
  String get catalog1;

  /// 界面文案 · catalog
  ///
  /// In zh, this message translates to:
  /// **'{value1} 不是 JSON 数组'**
  String catalog2(String value1);

  /// 界面文案 · catalog
  ///
  /// In zh, this message translates to:
  /// **'服务器返回的目录不是有效 JSON'**
  String get catalog3;

  /// 界面文案 · catalog
  ///
  /// In zh, this message translates to:
  /// **'无法加载 {value1}：{value2}'**
  String catalog4(String value1, String value2);

  /// 界面文案 · characters
  ///
  /// In zh, this message translates to:
  /// **'没有可用的角色数据源'**
  String get characters1;

  /// 界面文案 · characters
  ///
  /// In zh, this message translates to:
  /// **'角色目录不是 JSON 数组'**
  String get characters2;

  /// 界面文案 · download_tasks
  ///
  /// In zh, this message translates to:
  /// **'系统未接受后台下载任务'**
  String get downloadTasks1;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'下载已取消'**
  String get fileService1;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'只支持 HTTP/HTTPS 下载地址'**
  String get fileService2;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'iOS 仅支持 HTTPS 下载地址'**
  String get fileService3;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'无效的卡图资源包名'**
  String get fileService4;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'不支持的卡图格式'**
  String get fileService5;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'卡图已保存，无法打开分享菜单：{value1}'**
  String fileService6(String value1);

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'已保存到 artwork/{value1}/{value2}'**
  String fileService7(String value1, String value2);

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'导出翻译文件'**
  String get fileService8;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'导出项目快照'**
  String get fileService9;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'Sekai Text 翻译文件：{value1}'**
  String fileService10(String value1);

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'Sekai Text 项目快照：{value1}'**
  String fileService11(String value1);

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'下载目录不存在'**
  String get fileService12;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'无法打开下载目录'**
  String get fileService13;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'服务器返回 HTTP {value1}'**
  String fileService14(String value1);

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'资源超过大小限制'**
  String get fileService15;

  /// 界面文案 · file_service
  ///
  /// In zh, this message translates to:
  /// **'下载文件路径不在应用下载目录内'**
  String get fileService16;

  /// 界面文案 · media_cache
  ///
  /// In zh, this message translates to:
  /// **'媒体资源为空'**
  String get mediaCache1;

  /// 界面文案 · media_store
  ///
  /// In zh, this message translates to:
  /// **'服务器未返回图片'**
  String get mediaStore1;

  /// 界面文案 · media_store
  ///
  /// In zh, this message translates to:
  /// **'没有可用的图片地址'**
  String get mediaStore2;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'找不到已选目录'**
  String get storageRoot1;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'已选目录不可用，暂时使用默认目录。原文件仍在原目录。'**
  String get storageRoot2;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'默认目录不可写，已改用应用支持目录。'**
  String get storageRoot3;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'旧媒体缓存未迁移，图片和语音将按需重新下载。'**
  String get storageRoot4;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'部分旧项目或下载未能复制，原文件仍保留在文档目录。'**
  String get storageRoot5;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'请选择可直接读写的本地目录'**
  String get storageRoot6;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'不能使用项目或缓存目录作为根目录'**
  String get storageRoot7;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'请选择空文件夹或曾使用过的 Sekai Text 根目录'**
  String get storageRoot8;

  /// 界面文案 · storage_root
  ///
  /// In zh, this message translates to:
  /// **'请输入不含路径分隔符的文件夹名称'**
  String get storageRoot9;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'语音 ID 为空'**
  String get voicePlayback1;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'系统语音 ID 格式无效'**
  String get voicePlayback2;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'无法识别短语音角色'**
  String get voicePlayback3;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'无法识别短语音组合'**
  String get voicePlayback4;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'无法建立安全连接（TLS 握手失败）'**
  String get voicePlayback5;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'无法连接到服务器'**
  String get voicePlayback6;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'连接或读取超时'**
  String get voicePlayback7;

  /// 界面文案 · voice_playback
  ///
  /// In zh, this message translates to:
  /// **'没有可用的语音资源地址'**
  String get voicePlayback8;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'角色名'**
  String get catalogFilters1;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'角色'**
  String get catalogFilters2;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'全部角色'**
  String get catalogFilters3;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'稀有度'**
  String get catalogFilters4;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'全部稀有度'**
  String get catalogFilters5;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'清除筛选'**
  String get catalogFilters6;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'目录筛选'**
  String get catalogFilters7;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'活动类型'**
  String get catalogFilters8;

  /// 界面文案 · catalog_filters
  ///
  /// In zh, this message translates to:
  /// **'全部活动类型'**
  String get catalogFilters9;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'场景 {value1}'**
  String catalogPreviews1(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'资源包 {value1}'**
  String catalogPreviews2(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'对话编号 {value1}'**
  String catalogPreviews3(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'解锁：{value1}'**
  String catalogPreviews4(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'追加（推断）：{value1}'**
  String catalogPreviews5(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'归档：{value1}'**
  String catalogPreviews6(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'脚本 {value1}'**
  String catalogPreviews7(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'后续年级'**
  String get catalogPreviews8;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'解锁条件 {value1}'**
  String catalogPreviews9(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'语音 {value1}'**
  String catalogPreviews10(String value1);

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'暂未载入图片'**
  String get catalogPreviews11;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'搜索活动'**
  String get catalogPreviews12;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'搜索特殊剧情'**
  String get catalogPreviews13;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'搜索故事'**
  String get catalogPreviews14;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'从高到低，切换为从低到高'**
  String get catalogPreviews15;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'从低到高，切换为从高到低'**
  String get catalogPreviews16;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get catalogPreviews17;

  /// 界面文案 · catalog_previews
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的项目'**
  String get catalogPreviews18;

  /// 界面文案 · catalog_selection
  ///
  /// In zh, this message translates to:
  /// **'马拉松活动'**
  String get catalogSelection1;

  /// 界面文案 · catalog_selection
  ///
  /// In zh, this message translates to:
  /// **'欢乐嘉年华'**
  String get catalogSelection2;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'目录暂不可用'**
  String get catalogView1;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'目录刷新失败'**
  String get catalogView2;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'检查连接后可以重新载入。'**
  String get catalogView3;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'仍可浏览上次加载的目录。'**
  String get catalogView4;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'重新载入'**
  String get catalogView5;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'目录加载详情'**
  String get catalogView6;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'查看详情'**
  String get catalogView7;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'搜索故事或章节'**
  String get catalogView8;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'清除搜索'**
  String get catalogView9;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'收起筛选'**
  String get catalogView10;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'全部加入下载列表（{value1}）'**
  String catalogView11(String value1);

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的地图对话'**
  String get catalogView12;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的故事'**
  String get catalogView13;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'预览故事图片'**
  String get catalogView14;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'放大活动横幅'**
  String get catalogView15;

  /// 界面文案 · catalog_view
  ///
  /// In zh, this message translates to:
  /// **'选择故事'**
  String get catalogView16;

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'匹配条目已在下载列表中'**
  String get downloadExecution1;

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已加入 {value1} 条待下载任务'**
  String downloadExecution2(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'加入下载列表失败：{value1}'**
  String downloadExecution3(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已处理 {value1} 条下载，失败 {value2} 条'**
  String downloadExecution4(String value1, String value2);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'下载失败：{value1}'**
  String downloadExecution5(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已下载并打开：{value1}'**
  String downloadExecution6(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'正在生成：{value1}'**
  String downloadExecution7(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已生成并打开：{value1}'**
  String downloadExecution8(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已生成章节，可从文件列表打开'**
  String get downloadExecution9;

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'生成失败：{value1}'**
  String downloadExecution10(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已提交 {value1} 个下载任务'**
  String downloadExecution11(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已下载 {value1} 个章节'**
  String downloadExecution12(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已生成 {value1} 个剧本'**
  String downloadExecution13(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'跳过 {value1} 个已完成或下载中的章节'**
  String downloadExecution14(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'失败 {value1} 个'**
  String downloadExecution15(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'正在取消下载…'**
  String get downloadExecution16;

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'正在下载：{value1}'**
  String downloadExecution17(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'剧本没有可编辑事件'**
  String get downloadExecution18;

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'正在从备用源下载：{value1}'**
  String downloadExecution19(String value1);

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已下载章节，可从文件列表打开'**
  String get downloadExecution20;

  /// 界面文案 · download_execution
  ///
  /// In zh, this message translates to:
  /// **'已暂停下载，可在任务列表中继续'**
  String get downloadExecution21;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已完成下载：{value1}'**
  String downloadFileActions1(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'当前下载请先暂停，再移除任务'**
  String get downloadFileActions2;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'取消下载任务？'**
  String get downloadFileActions3;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'移除下载记录？'**
  String get downloadFileActions4;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'将取消“{value1}”的后台任务，并移除任务记录。'**
  String downloadFileActions5(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'只移除任务记录，不删除已下载文件。'**
  String get downloadFileActions6;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'取消并移除'**
  String get downloadFileActions7;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get downloadFileActions8;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已移除下载任务记录'**
  String get downloadFileActions9;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'没有已完成的任务记录'**
  String get downloadFileActions10;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已清理 {value1} 条已完成任务记录'**
  String downloadFileActions11(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'待下载'**
  String get downloadFileActions12;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'等待中'**
  String get downloadFileActions13;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'上次运行中断'**
  String get downloadFileActions14;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已暂停'**
  String get downloadFileActions15;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get downloadFileActions16;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'失败'**
  String get downloadFileActions17;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get downloadFileActions18;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已打开 {value1}'**
  String downloadFileActions19(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'该文件不是可识别的剧本 JSON：{value1}'**
  String downloadFileActions20(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'删除下载文件？'**
  String get downloadFileActions21;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'将从应用下载目录删除“{value1}”，不会影响本地翻译项目。'**
  String downloadFileActions22(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get downloadFileActions23;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'已删除 {value1}'**
  String downloadFileActions24(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'删除文件失败：{value1}'**
  String downloadFileActions25(String value1);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'{value1}失败：{value2}'**
  String downloadFileActions26(String value1, String value2);

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'分享文件'**
  String get downloadFileActions27;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'打开文件夹'**
  String get downloadFileActions28;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'作为剧本打开'**
  String get downloadFileActions29;

  /// 界面文案 · download_file_actions
  ///
  /// In zh, this message translates to:
  /// **'删除下载文件'**
  String get downloadFileActions30;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'暂无下载任务'**
  String get downloadLists1;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'在故事目录选择要下载的章节'**
  String get downloadLists2;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'下载任务'**
  String get downloadLists3;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'清理已完成'**
  String get downloadLists4;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'下载全部待处理任务'**
  String get downloadLists5;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'继续下载'**
  String get downloadLists6;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'移除任务记录'**
  String get downloadLists7;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'暂无已下载文件'**
  String get downloadLists8;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'按类别筛选'**
  String get downloadLists9;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'全部类别'**
  String get downloadLists10;

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'{value1} 个文件'**
  String downloadLists11(String value1);

  /// 界面文案 · download_lists
  ///
  /// In zh, this message translates to:
  /// **'文件操作'**
  String get downloadLists12;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'故事'**
  String get downloadPage1;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'故事目录'**
  String get downloadPage2;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'任务'**
  String get downloadPage3;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get downloadPage4;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'已下载文件'**
  String get downloadPage5;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'未能保存同名文件设置'**
  String get downloadPage6;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'同名文件：{value1}'**
  String downloadPage7(String value1);

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get downloadPage8;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'替换'**
  String get downloadPage9;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'同名文件：跳过'**
  String get downloadPage10;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'同名文件：替换'**
  String get downloadPage11;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'刷新目录'**
  String get downloadPage12;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'暂停下载'**
  String get downloadPage13;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'正在处理章节…'**
  String get downloadPage14;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'请勾选章节'**
  String get downloadPage15;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'下载并打开章节'**
  String get downloadPage16;

  /// 界面文案 · download_page
  ///
  /// In zh, this message translates to:
  /// **'下载所选 {value1} 个章节'**
  String downloadPage17(String value1);

  /// 界面文案 · editor_card_pager
  ///
  /// In zh, this message translates to:
  /// **'上一张卡片'**
  String get editorCardPager1;

  /// 界面文案 · editor_card_pager
  ///
  /// In zh, this message translates to:
  /// **'下一张卡片'**
  String get editorCardPager2;

  /// 界面文案 · editor_card_progress
  ///
  /// In zh, this message translates to:
  /// **'未翻译'**
  String get editorCardProgress1;

  /// 界面文案 · editor_card_progress
  ///
  /// In zh, this message translates to:
  /// **'已翻译'**
  String get editorCardProgress2;

  /// 界面文案 · editor_card_progress
  ///
  /// In zh, this message translates to:
  /// **'有规范问题'**
  String get editorCardProgress3;

  /// 界面文案 · editor_card_progress
  ///
  /// In zh, this message translates to:
  /// **'条目进度'**
  String get editorCardProgress4;

  /// 界面文案 · editor_card_progress
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 条，共 {value2} 条，{value3}'**
  String editorCardProgress5(String value1, String value2, String value3);

  /// 界面文案 · editor_card_progress
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 条'**
  String editorCardProgress6(String value1);

  /// 界面文案 · editor_drop
  ///
  /// In zh, this message translates to:
  /// **'正在载入文件，请稍后重试'**
  String get editorDrop1;

  /// 界面文案 · editor_drop
  ///
  /// In zh, this message translates to:
  /// **'请先拖入剧本，再载入翻译文件'**
  String get editorDrop2;

  /// 界面文案 · editor_drop
  ///
  /// In zh, this message translates to:
  /// **'文件不可读取或不是 UTF-8 文本'**
  String get editorDrop3;

  /// 界面文案 · editor_drop
  ///
  /// In zh, this message translates to:
  /// **'松开以载入剧本'**
  String get editorDrop4;

  /// 界面文案 · editor_drop
  ///
  /// In zh, this message translates to:
  /// **'载入校对参考'**
  String get editorDrop5;

  /// 界面文案 · editor_drop
  ///
  /// In zh, this message translates to:
  /// **'载入当前译文'**
  String get editorDrop6;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'文件没有可载入的剧本事件'**
  String get editorFiles1;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'已加载 {value1} 个剧本事件'**
  String editorFiles2(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'读取剧本失败：{value1}'**
  String editorFiles3(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'请先加载剧本 JSON'**
  String get editorFiles4;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'没有可载入的翻译条目'**
  String get editorFiles5;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'翻译条目与剧本不匹配（原稿 {value1} 行，文件 {value2} 行，类型不一致 {value3} 行）'**
  String editorFiles6(String value1, String value2, String value3);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'读取翻译文件失败：{value1}'**
  String editorFiles7(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'当前校对参考、参考角色名和多余行将被新文件替换。'**
  String get editorFiles8;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'当前译文、角色译名和多余行将被新文件替换。'**
  String get editorFiles9;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'TXT v2（推荐）'**
  String get editorFiles10;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'旧 TXT（保留 \\N）'**
  String get editorFiles11;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'旧 TXT（不保存 \\N）'**
  String get editorFiles12;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'分享译文'**
  String get editorFiles13;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'导出译文'**
  String get editorFiles14;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'未译回退 {value1} 条 · 有意留空 {value2} 条'**
  String editorFiles15(String value1, String value2);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'有提示 {value1} 条{value2}'**
  String editorFiles16(String value1, String value2);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **' · 多余条目 {value1} 条'**
  String editorFiles17(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'旧 TXT 会将有意留空的正文回退为原文。'**
  String get editorFiles18;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'翻译'**
  String get editorFiles19;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'校对'**
  String get editorFiles20;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'合意'**
  String get editorFiles21;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'无标签'**
  String get editorFiles22;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'导出标题'**
  String get editorFiles23;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'继续分享'**
  String get editorFiles24;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'继续导出'**
  String get editorFiles25;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'已打开系统分享面板'**
  String get editorFiles26;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'已导出译文 TXT'**
  String get editorFiles27;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get editorFiles28;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get editorFiles29;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'Sekai Text 校对问题报告'**
  String get editorFiles30;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'剧本：{value1}'**
  String editorFiles31(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'问题行：{value1}'**
  String editorFiles32(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'参考文件多出：{value1} 行'**
  String editorFiles33(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'当前译文多出：{value1} 行'**
  String editorFiles34(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 行 · {value2}'**
  String editorFiles35(String value1, String value2);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'原文：{value1}'**
  String editorFiles36(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'译文：{value1}'**
  String editorFiles37(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'参考：{value1}'**
  String editorFiles38(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'问题：{value1}'**
  String editorFiles39(String value1);

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'角色/顺序不一致'**
  String get editorFiles40;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'与参考译文不同'**
  String get editorFiles41;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'校对文件多余行：'**
  String get editorFiles42;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'当前译文多余行：'**
  String get editorFiles43;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'导出校对问题报告'**
  String get editorFiles44;

  /// 界面文案 · editor_files
  ///
  /// In zh, this message translates to:
  /// **'已导出校对问题报告'**
  String get editorFiles45;

  /// 界面文案 · editor_navigation
  ///
  /// In zh, this message translates to:
  /// **'没有带提示的条目'**
  String get editorNavigation1;

  /// 界面文案 · editor_navigation
  ///
  /// In zh, this message translates to:
  /// **'没有未译条目'**
  String get editorNavigation2;

  /// 界面文案 · editor_navigation
  ///
  /// In zh, this message translates to:
  /// **'没有待确认条目'**
  String get editorNavigation3;

  /// 界面文案 · editor_navigation
  ///
  /// In zh, this message translates to:
  /// **'已显示全部条目，定位到第 {value1} 条'**
  String editorNavigation4(String value1);

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'正在保存项目…'**
  String get editorPage1;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'已保存到项目'**
  String get editorPage2;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'项目保存失败，点此重试'**
  String get editorPage3;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'已撤销上一步编辑'**
  String get editorPage4;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'已重做上一步编辑'**
  String get editorPage5;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'翻译编辑'**
  String get editorPage6;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'已译 {value1} / {value2} · 问题 {value3}'**
  String editorPage7(String value1, String value2, String value3);

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'撤销'**
  String get editorPage8;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'重做'**
  String get editorPage9;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get editorPage10;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'编辑工具'**
  String get editorPage11;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get editorPage12;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'跳转到下一条'**
  String get editorPage13;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'下一未译'**
  String get editorPage14;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'下一提示'**
  String get editorPage15;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get editorPage16;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'搜索角色或文本'**
  String get editorPage17;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'也可输入条目编号'**
  String get editorPage18;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'清除搜索关键词'**
  String get editorPage19;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'筛选与工作模式'**
  String get editorPage20;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'切换到列表模式'**
  String get editorPage21;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'切换到卡片模式'**
  String get editorPage22;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'卡片模式'**
  String get editorPage23;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'列表模式'**
  String get editorPage24;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的行'**
  String get editorPage25;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'拖入剧本 JSON 或 ASSET 开始工作'**
  String get editorPage26;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'导入一个剧本 JSON 开始工作'**
  String get editorPage27;

  /// 界面文案 · editor_page
  ///
  /// In zh, this message translates to:
  /// **'导入剧本'**
  String get editorPage28;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'批量替换译文'**
  String get editorReview1;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'查找内容'**
  String get editorReview2;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'替换为'**
  String get editorReview3;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'查找内容不能为空'**
  String get editorReview4;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'没有找到匹配译文'**
  String get editorReview5;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已替换 {value1} 处译文'**
  String editorReview6(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'清空全部译文？'**
  String get editorReview7;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'此操作会清空当前项目的全部译文，但可以使用撤销恢复。'**
  String get editorReview8;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get editorReview9;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'当前没有译文'**
  String get editorReview10;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已清空 {value1} 行译文'**
  String editorReview11(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'清除校对参考？'**
  String get editorReview12;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'会移除参考译文、参考角色名和多余参考行；当前译文不会改变。'**
  String get editorReview13;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get editorReview14;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'当前没有校对参考'**
  String get editorReview15;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已清除 {value1} 条校对参考'**
  String editorReview16(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'用原文填充译文？'**
  String get editorReview17;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'会覆盖当前译文和角色译名，填充后的内容可以使用撤销恢复。'**
  String get editorReview18;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'填充'**
  String get editorReview19;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'原文已经填充'**
  String get editorReview20;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已用原文填充 {value1} 行'**
  String editorReview21(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'没有需要规范的对白标点'**
  String get editorReview22;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已规范 {value1} 行对白'**
  String editorReview23(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'译文多出条目'**
  String get editorReview24;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'校对文件多出条目'**
  String get editorReview25;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'检查结果（{value1} 行）'**
  String editorReview26(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'没有发现问题'**
  String get editorReview27;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已在第 {value1} 行后新增对话'**
  String editorReview28(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'删除事件？'**
  String get editorReview29;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'将删除第 {value1} 行“{value2}”及其当前译文。'**
  String editorReview30(String value1, String value2);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已删除事件'**
  String get editorReview31;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'只能合并相邻且角色相同的事件'**
  String get editorReview32;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已合并当前事件与下一事件'**
  String get editorReview33;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已经是第一行'**
  String get editorReview34;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已经是最后一行'**
  String get editorReview35;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已上移当前事件'**
  String get editorReview36;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已下移当前事件'**
  String get editorReview37;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'所选事件无法继续上移'**
  String get editorReview38;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'所选事件无法继续下移'**
  String get editorReview39;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已批量上移所选事件'**
  String get editorReview40;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'已批量下移所选事件'**
  String get editorReview41;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'批量重排（已选 {value1} 行）'**
  String editorReview42(String value1);

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'上移所选'**
  String get editorReview43;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'下移所选'**
  String get editorReview44;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get editorReview45;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'角色统计'**
  String get editorReview46;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'暂无角色对话'**
  String get editorReview47;

  /// 界面文案 · editor_review
  ///
  /// In zh, this message translates to:
  /// **'{value1}/{value2} 行已翻译 · {value3} 字'**
  String editorReview48(String value1, String value2, String value3);

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'翻译检查与替换规则'**
  String get editorRules1;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'内置标点和用词检查'**
  String get editorRules2;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'内置规范替换'**
  String get editorRules3;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'{value1} · {value2}'**
  String editorRules4(String value1, String value2);

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'检查'**
  String get editorRules5;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'删除规则'**
  String get editorRules6;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'添加规则'**
  String get editorRules7;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'添加翻译规则'**
  String get editorRules8;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'编辑翻译规则'**
  String get editorRules9;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'规则类型'**
  String get editorRules10;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'匹配时提示'**
  String get editorRules11;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'匹配时替换'**
  String get editorRules12;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'正则表达式'**
  String get editorRules13;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'提示文字'**
  String get editorRules14;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'替换文字'**
  String get editorRules15;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'可用 \$1 引用捕获组'**
  String get editorRules16;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'匹配整条译文'**
  String get editorRules17;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'检查正则表达式和必填内容'**
  String get editorRules18;

  /// 界面文案 · editor_rules
  ///
  /// In zh, this message translates to:
  /// **'保存规则'**
  String get editorRules19;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'只看未翻译'**
  String get editorTools1;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'只看问题'**
  String get editorTools2;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'只看差异'**
  String get editorTools3;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'只看场景'**
  String get editorTools4;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'只看疑似闪回'**
  String get editorTools5;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get editorTools6;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'打开其他剧本'**
  String get editorTools7;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'导入译文'**
  String get editorTools8;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'导入参考译文'**
  String get editorTools9;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'字号与录入'**
  String get editorTools10;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'编辑区字号'**
  String get editorTools11;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'正文换行标记'**
  String get editorTools12;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'显示与比较'**
  String get editorTools13;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'同步相同场景译文'**
  String get editorTools14;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'同步相同说话人译名'**
  String get editorTools15;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'自动规范标点和用词'**
  String get editorTools16;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'显示参考译文'**
  String get editorTools17;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'高亮参考差异'**
  String get editorTools18;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'显示载入时译文'**
  String get editorTools19;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'高亮载入后的修改'**
  String get editorTools20;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'保存与导出'**
  String get editorTools21;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'保存到项目'**
  String get editorTools22;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'导出问题报告'**
  String get editorTools23;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'检查问题'**
  String get editorTools24;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'检查与替换规则'**
  String get editorTools25;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'填充原文'**
  String get editorTools26;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'规范标点'**
  String get editorTools27;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'批量重排'**
  String get editorTools28;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'清除校对参考'**
  String get editorTools29;

  /// 界面文案 · editor_tools
  ///
  /// In zh, this message translates to:
  /// **'清空译文'**
  String get editorTools30;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'全部项目'**
  String get homePage1;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'未开始'**
  String get homePage2;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'翻译中'**
  String get homePage3;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'正文已处理'**
  String get homePage4;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'最近更新'**
  String get homePage5;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'最早更新'**
  String get homePage6;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'文件名升序'**
  String get homePage7;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'文件名降序'**
  String get homePage8;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'删除项目？'**
  String get homePage9;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'将删除“{value1}”的本地翻译进度。下载缓存不会删除。'**
  String homePage10(String value1);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'删除项目失败：{value1}'**
  String homePage11(String value1);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'项目管理'**
  String get homePage12;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'导入项目快照'**
  String get homePage13;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'搜索文件名'**
  String get homePage14;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'筛选项目'**
  String get homePage15;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'排序项目'**
  String get homePage16;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'无法读取本地项目'**
  String get homePage17;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get homePage18;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'没有符合条件的项目'**
  String get homePage19;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'显示 {value1} / {value2} 个项目'**
  String homePage20(String value1, String value2);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'清除搜索和筛选'**
  String get homePage21;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'翻译 · 已处理 {value1} / {value2}'**
  String homePage22(String value1, String value2);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'校对 · {value1}'**
  String homePage23(String value1);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'未导入参考译文'**
  String get homePage24;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'无可匹配条目'**
  String get homePage25;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'校对 · {value1} / {value2}'**
  String homePage26(String value1, String value2);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'参考稿多出 {value1} 条'**
  String homePage27(String value1);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'项目操作'**
  String get homePage28;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'分享项目快照'**
  String get homePage29;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'删除项目'**
  String get homePage30;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'跳到待确认 · {value1} 条'**
  String homePage31(String value1);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'暂无已保存项目'**
  String get homePage32;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'打开本地剧本，或从故事目录下载章节。'**
  String get homePage33;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'已翻译 {value1} / {value2}'**
  String homePage34(String value1, String value2);

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'打开剧本'**
  String get homePage35;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'继续编辑'**
  String get homePage36;

  /// 界面文案 · home_page
  ///
  /// In zh, this message translates to:
  /// **'下载剧本'**
  String get homePage37;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'清理下载缓存？'**
  String get settingsPage1;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'会删除已下载剧本和故事目录缓存，不会删除当前项目。'**
  String get settingsPage2;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'清理'**
  String get settingsPage3;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'下载和目录缓存已清理'**
  String get settingsPage4;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'显示'**
  String get settingsPage5;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'界面主题'**
  String get settingsPage6;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get settingsPage7;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get settingsPage8;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get settingsPage9;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'文字大小'**
  String get settingsPage10;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'{value1} · 与系统字体大小叠加生效'**
  String settingsPage11(String value1);

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'内容与存储'**
  String get settingsPage12;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'清理已下载剧本'**
  String get settingsPage13;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'同时清理故事目录和下载任务'**
  String get settingsPage14;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'当前跟随系统设置'**
  String get settingsPage15;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'当前使用浅色主题'**
  String get settingsPage16;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'当前使用深色主题'**
  String get settingsPage17;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'较小'**
  String get settingsPage18;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'较大'**
  String get settingsPage19;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'特大'**
  String get settingsPage20;

  /// 界面文案 · settings_page
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get settingsPage21;

  /// 界面文案 · data_source_setting
  ///
  /// In zh, this message translates to:
  /// **'故事数据源'**
  String get dataSourceSetting1;

  /// 界面文案 · data_source_setting
  ///
  /// In zh, this message translates to:
  /// **'发现、测速并按可用性切换来源'**
  String get dataSourceSetting2;

  /// 界面文案 · media_cache_setting
  ///
  /// In zh, this message translates to:
  /// **'图片和语音缓存'**
  String get mediaCacheSetting1;

  /// 界面文案 · media_cache_setting
  ///
  /// In zh, this message translates to:
  /// **'按最近使用自动清理'**
  String get mediaCacheSetting2;

  /// 界面文案 · media_cache_setting
  ///
  /// In zh, this message translates to:
  /// **'打开剧情后会在后台缓存语音。语音下载满 30 天自动清理，达到容量上限时优先清理最久未使用的资源。正在试听的文件会保留到停止播放。'**
  String get mediaCacheSetting3;

  /// 界面文案 · media_cache_setting
  ///
  /// In zh, this message translates to:
  /// **'立即清理图片和语音'**
  String get mediaCacheSetting4;

  /// 界面文案 · media_cache_setting
  ///
  /// In zh, this message translates to:
  /// **'无法管理媒体缓存：{value1}'**
  String mediaCacheSetting5(String value1);

  /// 界面文案 · media_cache_setting
  ///
  /// In zh, this message translates to:
  /// **'正在读取'**
  String get mediaCacheSetting6;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'文件根目录'**
  String get storageRootSetting1;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'当前目录'**
  String get storageRootSetting2;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'下次启动使用'**
  String get storageRootSetting3;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'重启后切换。每个目录独立保存项目、下载、缓存、设置和日志。原文件不会移动，切回原目录可继续使用。请先完成后台下载。'**
  String get storageRootSetting4;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'选择文件夹'**
  String get storageRootSetting5;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'选择可写的空文件夹或已使用的根目录'**
  String get storageRootSetting6;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'使用应用内子目录'**
  String get storageRootSetting7;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'恢复默认目录'**
  String get storageRootSetting8;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'选择文件根目录'**
  String get storageRootSetting9;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'应用内子目录'**
  String get storageRootSetting10;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'文件夹名称'**
  String get storageRootSetting11;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'使用'**
  String get storageRootSetting12;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'目录设置已保存，重启应用后生效'**
  String get storageRootSetting13;

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'无法更改目录：{value1}'**
  String storageRootSetting14(String value1);

  /// 界面文案 · storage_root_setting
  ///
  /// In zh, this message translates to:
  /// **'重启后使用 {value1}'**
  String storageRootSetting15(String value1);

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'插入特殊字符'**
  String get editorLineCard1;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'转换本条译文中的所有括号和引号'**
  String get editorLineCard2;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'转换为{value1}'**
  String editorLineCard3(String value1);

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'事件操作'**
  String get editorLineCard4;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 个事件'**
  String editorLineCard5(String value1);

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'转换括号和引号'**
  String get editorLineCard6;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'查看上下文'**
  String get editorLineCard7;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'移动到上一事件'**
  String get editorLineCard8;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'移动到下一事件'**
  String get editorLineCard9;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'在下方新增对话'**
  String get editorLineCard10;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'与下一事件合并'**
  String get editorLineCard11;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'删除此事件'**
  String get editorLineCard12;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'新增事件'**
  String get editorLineCard13;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'地点横幅'**
  String get editorLineCard14;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'地点角标'**
  String get editorLineCard15;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'顺序不一致'**
  String get editorLineCard16;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'与参考有差异'**
  String get editorLineCard17;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'参考角色名不同'**
  String get editorLineCard18;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'结束对话框'**
  String get editorLineCard19;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'震动'**
  String get editorLineCard20;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'疑似闪回 · {value1}'**
  String editorLineCard21(String value1);

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'闪回来源'**
  String get editorLineCard22;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'语音 ID'**
  String get editorLineCard23;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'原文'**
  String get editorLineCard24;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'参考译文'**
  String get editorLineCard25;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'采用正文'**
  String get editorLineCard26;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'采用译名'**
  String get editorLineCard27;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'载入时译文'**
  String get editorLineCard28;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'说话人译名'**
  String get editorLineCard29;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'场景译文'**
  String get editorLineCard30;

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'无法增加换行，最多 {value1} 行'**
  String editorLineCard31(String value1);

  /// 界面文案 · editor_line_card
  ///
  /// In zh, this message translates to:
  /// **'最长行加权长度 {value1} · 字符数 {value2}'**
  String editorLineCard32(String value1, String value2);

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'缓存中'**
  String get voicePreview1;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'等待 Wi-Fi'**
  String get voicePreview2;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'已缓存'**
  String get voicePreview3;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'缓存未完成'**
  String get voicePreview4;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'剧情语音缓存'**
  String get voicePreview5;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'暂停预缓存'**
  String get voicePreview6;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'重新检查并缓存'**
  String get voicePreview7;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'仅在 Wi-Fi 下自动缓存'**
  String get voicePreview8;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'手动试听仍可使用当前网络'**
  String get voicePreview9;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'无法保存语音缓存设置'**
  String get voicePreview10;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'语音 · {value1}'**
  String voicePreview11(String value1);

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'取消加载语音'**
  String get voicePreview12;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'暂停语音'**
  String get voicePreview13;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'继续语音'**
  String get voicePreview14;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'重试语音'**
  String get voicePreview15;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'播放语音'**
  String get voicePreview16;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'正在加载原声'**
  String get voicePreview17;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'播放原声'**
  String get voicePreview18;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'原声已暂停'**
  String get voicePreview19;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'原声播放失败'**
  String get voicePreview20;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'暂停原声'**
  String get voicePreview21;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'继续原声'**
  String get voicePreview22;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'查看播放错误'**
  String get voicePreview23;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'播放失败'**
  String get voicePreview24;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'关闭播放器'**
  String get voicePreview25;

  /// 界面文案 · voice_preview
  ///
  /// In zh, this message translates to:
  /// **'语音播放进度'**
  String get voicePreview26;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get areaDialogueFilters1;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'全部地点'**
  String get areaDialogueFilters2;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'筛选方式'**
  String get areaDialogueFilters3;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'筛选条件'**
  String get areaDialogueFilters4;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'编号范围'**
  String get areaDialogueFilters5;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'{value1} 至 {value2}'**
  String areaDialogueFilters6(String value1, String value2);

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'不限'**
  String get areaDialogueFilters7;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'编号类型'**
  String get areaDialogueFilters8;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'起始编号'**
  String get areaDialogueFilters9;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'结束编号'**
  String get areaDialogueFilters10;

  /// 界面文案 · area_dialogue_filters
  ///
  /// In zh, this message translates to:
  /// **'清除范围'**
  String get areaDialogueFilters11;

  /// 界面文案 · card_artwork_preview
  ///
  /// In zh, this message translates to:
  /// **'特训后'**
  String get cardArtworkPreview1;

  /// 界面文案 · card_artwork_preview
  ///
  /// In zh, this message translates to:
  /// **'特训前'**
  String get cardArtworkPreview2;

  /// 界面文案 · card_artwork_preview
  ///
  /// In zh, this message translates to:
  /// **'卡图加载失败，重试'**
  String get cardArtworkPreview3;

  /// 界面文案 · card_artwork_preview
  ///
  /// In zh, this message translates to:
  /// **'保存卡图'**
  String get cardArtworkPreview4;

  /// 界面文案 · card_artwork_preview
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get cardArtworkPreview5;

  /// 界面文案 · card_artwork_preview
  ///
  /// In zh, this message translates to:
  /// **'分享卡图'**
  String get cardArtworkPreview6;

  /// 界面文案 · catalog_tabs
  ///
  /// In zh, this message translates to:
  /// **'主线'**
  String get catalogTabs1;

  /// 界面文案 · catalog_tabs
  ///
  /// In zh, this message translates to:
  /// **'活动'**
  String get catalogTabs2;

  /// 界面文案 · catalog_tabs
  ///
  /// In zh, this message translates to:
  /// **'特殊'**
  String get catalogTabs3;

  /// 界面文案 · catalog_tabs
  ///
  /// In zh, this message translates to:
  /// **'地图'**
  String get catalogTabs4;

  /// 界面文案 · catalog_tabs
  ///
  /// In zh, this message translates to:
  /// **'语音'**
  String get catalogTabs5;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'第 {value1} 章'**
  String chapterChecklist1(String value1);

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'{value1}  {value2}/{value3}'**
  String chapterChecklist2(String value1, String value2, String value3);

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'对话'**
  String get chapterChecklist3;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'章节'**
  String get chapterChecklist4;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'切换为年份升序'**
  String get chapterChecklist5;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'切换为年份降序'**
  String get chapterChecklist6;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'取消全选'**
  String get chapterChecklist7;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'全选'**
  String get chapterChecklist8;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'暂无章节'**
  String get chapterChecklist9;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'对话信息'**
  String get chapterChecklist10;

  /// 界面文案 · chapter_checklist
  ///
  /// In zh, this message translates to:
  /// **'章节信息'**
  String get chapterChecklist11;

  /// 界面文案 · character_story_filters
  ///
  /// In zh, this message translates to:
  /// **'生日'**
  String get characterStoryFilters1;

  /// 界面文案 · character_story_filters
  ///
  /// In zh, this message translates to:
  /// **'{value1} 星'**
  String characterStoryFilters2(String value1);

  /// 界面文案 · character_story_picker_row
  ///
  /// In zh, this message translates to:
  /// **'卡片剧情'**
  String get characterStoryPickerRow1;

  /// 界面文案 · special_story_picker_row
  ///
  /// In zh, this message translates to:
  /// **'开始  {value1}'**
  String specialStoryPickerRow1(String value1);

  /// 界面文案 · story_card_title
  ///
  /// In zh, this message translates to:
  /// **'结束  {value1}'**
  String storyCardTitle1(String value1);

  /// 界面文案 · story_card_title
  ///
  /// In zh, this message translates to:
  /// **'未提供'**
  String get storyCardTitle2;

  /// 界面文案 · story_card_title
  ///
  /// In zh, this message translates to:
  /// **'活动序号 {value1}'**
  String storyCardTitle3(String value1);

  /// 界面文案 · story_card_title
  ///
  /// In zh, this message translates to:
  /// **'{value1} 个章节'**
  String storyCardTitle4(String value1);

  /// 设置页的语言选择
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get languageSetting;

  /// 设置页的语言选择
  ///
  /// In zh, this message translates to:
  /// **'切换应用显示语言'**
  String get languageSettingHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
