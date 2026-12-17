// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get androidReadExternalFileFailed => '无法读取外部文件';

  @override
  String get projectsTab => '项目';

  @override
  String get downloadsTab => '下载';

  @override
  String get editorTab => '编辑';

  @override
  String get settingsTab => '设置';

  @override
  String main1(String value1) {
    return '无法初始化应用数据目录，请检查设备存储空间和目录权限后重启。\n$value1';
  }

  @override
  String get appShell1 => '当前项目保存失败';

  @override
  String get appShell2 => '当前译文仍在编辑器中。可以重试保存，或导出项目快照备份。';

  @override
  String get appShell3 => '留在当前项目';

  @override
  String get appShell4 => '导出快照';

  @override
  String get appShell5 => '重试保存';

  @override
  String get appShell6 => '文件没有可编辑的剧本事件';

  @override
  String appShell7(String value1) {
    return '打开剧本失败：$value1';
  }

  @override
  String appShell8(String value1) {
    return '已从系统文件打开 $value1 个剧本事件';
  }

  @override
  String appShell9(String value1) {
    return '打开系统文件失败：$value1';
  }

  @override
  String appShell10(String value1) {
    return '已收到 $value1，请先打开剧本再加载翻译文件';
  }

  @override
  String appShell11(String value1) {
    return '加载系统翻译文件失败：$value1';
  }

  @override
  String appShell12(String value1) {
    return '打开翻译文件：$value1';
  }

  @override
  String get appShell13 => '请选择这个系统文件在当前剧本中的用途。';

  @override
  String get appShell14 => '取消';

  @override
  String get appShell15 => '加载为译文';

  @override
  String get appShell16 => '加载为校对文件';

  @override
  String get appShell17 => '请先打开剧本，再加载译文或校对文件';

  @override
  String appShell18(String value1) {
    return '加载下载翻译文件失败：$value1';
  }

  @override
  String get appShell19 => '替换校对参考？';

  @override
  String get appShell20 => '替换当前译文？';

  @override
  String appShell21(String value1) {
    return '当前校对参考将被“$value1”替换。';
  }

  @override
  String appShell22(String value1) {
    return '当前译文将被“$value1”替换。';
  }

  @override
  String get appShell23 => '继续';

  @override
  String get appShell24 => '项目文件顶层必须是对象';

  @override
  String get appShell25 => '项目文件不是 Sekai Text 项目快照';

  @override
  String appShell26(String value1) {
    return '项目导入失败：$value1';
  }

  @override
  String get appShell27 => '覆盖本地项目？';

  @override
  String appShell28(String value1) {
    return '本地已有“$value1”的项目快照。继续导入会覆盖本地译文、校对状态和滚动位置。';
  }

  @override
  String get appShell29 => '覆盖';

  @override
  String get appShell30 => '无法写入导入的项目';

  @override
  String appShell31(String value1) {
    return '已导入项目：$value1';
  }

  @override
  String get appShell32 => '已取消导出';

  @override
  String get appShell33 => '项目已导出';

  @override
  String appShell34(String value1) {
    return '项目导出失败：$value1';
  }

  @override
  String get appShell35 => '已打开项目快照分享面板';

  @override
  String appShell36(String value1) {
    return '项目分享失败：$value1';
  }

  @override
  String areaDialogue1(String value1, String value2) {
    return '每月对话 · 20$value1-$value2';
  }

  @override
  String areaDialogue2(String value1) {
    return '愚人节 · $value1';
  }

  @override
  String areaDialogue3(String value1) {
    return '$value1 周年对话';
  }

  @override
  String get areaDialogue4 => '其他限定对话';

  @override
  String get areaDialogue5 => '其他更新／未归类';

  @override
  String areaDialogue6(String value1, String value2, String value3) {
    return '第 $value1 期 · $value2（ID $value3）';
  }

  @override
  String get areaDialogue7 => '初始对话（推断）';

  @override
  String get areaDialogue8 => '对话类型';

  @override
  String get areaDialogue9 => '更新批次';

  @override
  String get areaDialogue10 => '解锁活动';

  @override
  String get areaDialogue11 => '追加活动（推断）';

  @override
  String get areaDialogue12 => '归档日期';

  @override
  String get areaDialogue13 => '普通';

  @override
  String get areaDialogue14 => '限定';

  @override
  String get areaDialogue15 => '未分类';

  @override
  String areaDialogue16(String value1) {
    return '其他（$value1）';
  }

  @override
  String get areaDialogue17 => '无活动关联／未归类';

  @override
  String get areaDialogue18 => '初始／特殊批次／未归类';

  @override
  String areaDialogue19(String value1) {
    return '$value1 年';
  }

  @override
  String get areaDialogue20 => '年份未知';

  @override
  String get areaDialogue21 => '未设置归档日期';

  @override
  String get areaDialogueRange1 => '请输入正整数 TalkId，可加 S 前缀';

  @override
  String get areaDialogueRange2 => '请输入正整数 ID';

  @override
  String get areaDialogueRange3 => 'TalkId 范围两端须同为普通或特殊编号';

  @override
  String get areaDialogueRange4 => '起始编号不能大于结束编号';

  @override
  String get flashback1 => '卡面剧情';

  @override
  String get flashback2 => '活动剧情';

  @override
  String get flashback3 => '主线序章';

  @override
  String get flashback4 => '主线剧情';

  @override
  String get flashback5 => '未知剧情';

  @override
  String flashback6(String value1, String value2) {
    return '第 $value1 期 · $value2';
  }

  @override
  String flashback7(String value1, String value2) {
    return '$value1 · 第 $value2 话';
  }

  @override
  String get projectSnapshot1 => '关闭';

  @override
  String projectSnapshot2(String value1) {
    return '$value1';
  }

  @override
  String get projectSnapshot3 => '未命名项目';

  @override
  String get scriptDocument1 => '剧本缺少有效的 ScenarioId';

  @override
  String get scriptDocument2 => '当前事件与原剧本不一致，请恢复原剧本事件或使用旧 TXT';

  @override
  String get scriptDocument3 => '剧本 JSON 顶层必须是对象';

  @override
  String get scriptDocument4 => '场景';

  @override
  String get storyCatalog1 => '其他';

  @override
  String get storyCatalog2 => '前篇';

  @override
  String get storyCatalog3 => '后篇';

  @override
  String storyCatalog4(String value1) {
    return '第$value1话';
  }

  @override
  String storyCatalog5(String value1) {
    return '活动 ID $value1';
  }

  @override
  String get storyCatalog6 => '未知组合';

  @override
  String storyCatalog7(String value1, String value2) {
    return '第$value1章$value2';
  }

  @override
  String storyCatalog8(String value1) {
    return '活动 $value1';
  }

  @override
  String storyCatalog9(String value1) {
    return '角色$value1';
  }

  @override
  String storyCatalog10(String value1) {
    return '地图 $value1';
  }

  @override
  String storyCatalog11(String value1) {
    return '对话$value1';
  }

  @override
  String storyCatalog12(String value1) {
    return '语音$value1';
  }

  @override
  String get storyCatalog13 => '春季语音';

  @override
  String get storyCatalog14 => '夏季语音';

  @override
  String get storyCatalog15 => '秋季语音';

  @override
  String get storyCatalog16 => '冬季语音';

  @override
  String get storyCatalog17 => '新年语音';

  @override
  String get storyCatalog18 => '节分语音';

  @override
  String get storyCatalog19 => '情人节语音';

  @override
  String get storyCatalog20 => '女儿节语音';

  @override
  String get storyCatalog21 => '白情语音';

  @override
  String get storyCatalog22 => '愚人节语音';

  @override
  String get storyCatalog23 => '七夕语音';

  @override
  String get storyCatalog24 => '万圣节语音';

  @override
  String get storyCatalog25 => '圣诞节语音';

  @override
  String get storyCatalog26 => '年末语音';

  @override
  String get storyCatalog27 => '生日语音';

  @override
  String get storyCatalog28 => '纪念日语音';

  @override
  String storyCatalog29(String value1) {
    return '系统语音$value1';
  }

  @override
  String get storyCatalog30 => '系统语音';

  @override
  String get storyCatalog31 => '生日卡';

  @override
  String storyCatalog32(String value1, String value2) {
    return '第 $value1 话 · $value2';
  }

  @override
  String get storyCatalog33 => '25时、ナイトコードで。';

  @override
  String get storyLine1 => '未译';

  @override
  String get storyLine2 => '有意留空';

  @override
  String get storyLine3 => '沿用原文';

  @override
  String get storyLine4 => '已译';

  @override
  String get storyLine5 => '旁白';

  @override
  String get storySource1 => '特殊剧情';

  @override
  String get storySource2 => '角色剧情';

  @override
  String get storySource3 => '地图对话';

  @override
  String get storySource4 => '主界面语音';

  @override
  String get storySource5 => '自动';

  @override
  String get translationDocument1 => '校对参考';

  @override
  String get translationDocument2 => '译文';

  @override
  String translationDocument3(String value1) {
    return '匹配 $value1';
  }

  @override
  String translationDocument4(String value1) {
    return '类型不一致 $value1';
  }

  @override
  String translationDocument5(String value1) {
    return '缺失 $value1';
  }

  @override
  String translationDocument6(String value1) {
    return '多出 $value1';
  }

  @override
  String translationDocument7(
    String value1,
    String value2,
    String value3,
    String value4,
  ) {
    return '已加载$value1：原稿 $value2 行，文件 $value3 行（$value4）';
  }

  @override
  String translationDocument8(String value1, String value2) {
    return 'TXT v2 第 $value1 行：$value2';
  }

  @override
  String get translationDocument9 => '正文前缺少条目标记';

  @override
  String get translationDocument10 => '第一条有效行必须是 @version:2';

  @override
  String get translationDocument11 => '@scenario 重复或位置不合法';

  @override
  String translationDocument12(String value1) {
    return '剧本标识不匹配，当前剧本为 $value1';
  }

  @override
  String get translationDocument13 => '缺少 @scenario';

  @override
  String get translationDocument14 => '未知标签或条目标记格式错误';

  @override
  String get translationDocument15 => '条目编号或说话人格式错误';

  @override
  String translationDocument16(String value1) {
    return '重复条目 @$value1';
  }

  @override
  String translationDocument17(String value1) {
    return '条目 @$value1 的类型或编号与原剧本不匹配';
  }

  @override
  String get translationDocument18 => 'TXT v2 缺少版本或剧本标识';

  @override
  String translationDocument19(String value1) {
    return 'TXT v2 缺少条目 @$value1';
  }

  @override
  String translationDocument20(String value1) {
    return '对话 $value1 的说话人包含换行';
  }

  @override
  String get translationRules1 => '请填写匹配规则和检查提示';

  @override
  String get translationValidation1 => '译文为空';

  @override
  String translationValidation2(String value1) {
    return '译文超过 $value1 行';
  }

  @override
  String translationValidation3(String value1) {
    return '校对参考超过 $value1 行';
  }

  @override
  String translationValidation4(String value1, String value2) {
    return '第 $value1 行：$value2';
  }

  @override
  String translationValidation5(String value1) {
    return '第 $value1 行为空';
  }

  @override
  String translationValidation6(String value1, String value2) {
    return '第 $value1 行省略号应使用六个半角句号“$value2”';
  }

  @override
  String translationValidation7(String value1) {
    return '第 $value1 行建议使用全角括号“（）”';
  }

  @override
  String translationValidation8(String value1) {
    return '第 $value1 行建议使用中文标点';
  }

  @override
  String translationValidation9(String value1) {
    return '第 $value1 行建议将“欸”改为“诶”';
  }

  @override
  String translationValidation10(String value1) {
    return '第 $value1 行句尾缺少标点';
  }

  @override
  String translationValidation11(String value1) {
    return '第 $value1 行括号/引号前缺少标点';
  }

  @override
  String translationValidation12(String value1) {
    return '第 $value1 行标点重复';
  }

  @override
  String translationValidation13(String value1, String value2) {
    return '第 $value1 行加权长度超过 $value2';
  }

  @override
  String translationValidation14(String value1) {
    return '第 $value1 行破折号建议使用“——”';
  }

  @override
  String backgroundDownload1(String displayName, String progress) {
    return '正在下载：$displayName · $progress';
  }

  @override
  String backgroundDownload2(String displayName) {
    return '已完成：$displayName';
  }

  @override
  String backgroundDownload3(String displayName) {
    return '下载失败：$displayName';
  }

  @override
  String backgroundDownload4(String displayName) {
    return '已暂停：$displayName';
  }

  @override
  String backgroundDownload5(String displayName) {
    return '已取消：$displayName';
  }

  @override
  String backgroundDownload6(String value1) {
    return '后台下载失败$value1';
  }

  @override
  String get backgroundDownload7 => '后台下载任务不存在';

  @override
  String get catalog1 => '没有可用的故事数据源';

  @override
  String catalog2(String value1) {
    return '$value1 不是 JSON 数组';
  }

  @override
  String get catalog3 => '服务器返回的目录不是有效 JSON';

  @override
  String catalog4(String value1, String value2) {
    return '无法加载 $value1：$value2';
  }

  @override
  String get characters1 => '没有可用的角色数据源';

  @override
  String get characters2 => '角色目录不是 JSON 数组';

  @override
  String get downloadTasks1 => '系统未接受后台下载任务';

  @override
  String get fileService1 => '下载已取消';

  @override
  String get fileService2 => '只支持 HTTP/HTTPS 下载地址';

  @override
  String get fileService3 => 'iOS 仅支持 HTTPS 下载地址';

  @override
  String get fileService4 => '无效的卡图资源包名';

  @override
  String get fileService5 => '不支持的卡图格式';

  @override
  String fileService6(String value1) {
    return '卡图已保存，无法打开分享菜单：$value1';
  }

  @override
  String fileService7(String value1, String value2) {
    return '已保存到 artwork/$value1/$value2';
  }

  @override
  String get fileService8 => '导出翻译文件';

  @override
  String get fileService9 => '导出项目快照';

  @override
  String fileService10(String value1) {
    return 'Sekai Text 翻译文件：$value1';
  }

  @override
  String fileService11(String value1) {
    return 'Sekai Text 项目快照：$value1';
  }

  @override
  String get fileService12 => '下载目录不存在';

  @override
  String get fileService13 => '无法打开下载目录';

  @override
  String fileService14(String value1) {
    return '服务器返回 HTTP $value1';
  }

  @override
  String get fileService15 => '资源超过大小限制';

  @override
  String get fileService16 => '下载文件路径不在应用下载目录内';

  @override
  String get mediaCache1 => '媒体资源为空';

  @override
  String get mediaStore1 => '服务器未返回图片';

  @override
  String get mediaStore2 => '没有可用的图片地址';

  @override
  String get storageRoot1 => '找不到已选目录';

  @override
  String get storageRoot2 => '已选目录不可用，暂时使用默认目录。原文件仍在原目录。';

  @override
  String get storageRoot3 => '默认目录不可写，已改用应用支持目录。';

  @override
  String get storageRoot4 => '旧媒体缓存未迁移，图片和语音将按需重新下载。';

  @override
  String get storageRoot5 => '部分旧项目或下载未能复制，原文件仍保留在文档目录。';

  @override
  String get storageRoot6 => '请选择可直接读写的本地目录';

  @override
  String get storageRoot7 => '不能使用项目或缓存目录作为根目录';

  @override
  String get storageRoot8 => '请选择空文件夹或曾使用过的 Sekai Text 根目录';

  @override
  String get storageRoot9 => '请输入不含路径分隔符的文件夹名称';

  @override
  String get voicePlayback1 => '语音 ID 为空';

  @override
  String get voicePlayback2 => '系统语音 ID 格式无效';

  @override
  String get voicePlayback3 => '无法识别短语音角色';

  @override
  String get voicePlayback4 => '无法识别短语音组合';

  @override
  String get voicePlayback5 => '无法建立安全连接（TLS 握手失败）';

  @override
  String get voicePlayback6 => '无法连接到服务器';

  @override
  String get voicePlayback7 => '连接或读取超时';

  @override
  String get voicePlayback8 => '没有可用的语音资源地址';

  @override
  String get catalogFilters1 => '角色名';

  @override
  String get catalogFilters2 => '角色';

  @override
  String get catalogFilters3 => '全部角色';

  @override
  String get catalogFilters4 => '稀有度';

  @override
  String get catalogFilters5 => '全部稀有度';

  @override
  String get catalogFilters6 => '清除筛选';

  @override
  String get catalogFilters7 => '目录筛选';

  @override
  String get catalogFilters8 => '活动类型';

  @override
  String get catalogFilters9 => '全部活动类型';

  @override
  String catalogPreviews1(String value1) {
    return '场景 $value1';
  }

  @override
  String catalogPreviews2(String value1) {
    return '资源包 $value1';
  }

  @override
  String catalogPreviews3(String value1) {
    return '对话编号 $value1';
  }

  @override
  String catalogPreviews4(String value1) {
    return '解锁：$value1';
  }

  @override
  String catalogPreviews5(String value1) {
    return '追加（推断）：$value1';
  }

  @override
  String catalogPreviews6(String value1) {
    return '归档：$value1';
  }

  @override
  String catalogPreviews7(String value1) {
    return '脚本 $value1';
  }

  @override
  String get catalogPreviews8 => '后续年级';

  @override
  String catalogPreviews9(String value1) {
    return '解锁条件 $value1';
  }

  @override
  String catalogPreviews10(String value1) {
    return '语音 $value1';
  }

  @override
  String get catalogPreviews11 => '暂未载入图片';

  @override
  String get catalogPreviews12 => '搜索活动';

  @override
  String get catalogPreviews13 => '搜索特殊剧情';

  @override
  String get catalogPreviews14 => '搜索故事';

  @override
  String get catalogPreviews15 => '从高到低，切换为从低到高';

  @override
  String get catalogPreviews16 => '从低到高，切换为从高到低';

  @override
  String get catalogPreviews17 => '全部';

  @override
  String get catalogPreviews18 => '没有匹配的项目';

  @override
  String get catalogSelection1 => '马拉松活动';

  @override
  String get catalogSelection2 => '欢乐嘉年华';

  @override
  String get catalogView1 => '目录暂不可用';

  @override
  String get catalogView2 => '目录刷新失败';

  @override
  String get catalogView3 => '检查连接后可以重新载入。';

  @override
  String get catalogView4 => '仍可浏览上次加载的目录。';

  @override
  String get catalogView5 => '重新载入';

  @override
  String get catalogView6 => '目录加载详情';

  @override
  String get catalogView7 => '查看详情';

  @override
  String get catalogView8 => '搜索故事或章节';

  @override
  String get catalogView9 => '清除搜索';

  @override
  String get catalogView10 => '收起筛选';

  @override
  String catalogView11(String value1) {
    return '全部加入下载列表（$value1）';
  }

  @override
  String get catalogView12 => '没有匹配的地图对话';

  @override
  String get catalogView13 => '没有匹配的故事';

  @override
  String get catalogView14 => '预览故事图片';

  @override
  String get catalogView15 => '放大活动横幅';

  @override
  String get catalogView16 => '选择故事';

  @override
  String get downloadExecution1 => '匹配条目已在下载列表中';

  @override
  String downloadExecution2(String value1) {
    return '已加入 $value1 条待下载任务';
  }

  @override
  String downloadExecution3(String value1) {
    return '加入下载列表失败：$value1';
  }

  @override
  String downloadExecution4(String value1, String value2) {
    return '已处理 $value1 条下载，失败 $value2 条';
  }

  @override
  String downloadExecution5(String value1) {
    return '下载失败：$value1';
  }

  @override
  String downloadExecution6(String value1) {
    return '已下载并打开：$value1';
  }

  @override
  String downloadExecution7(String value1) {
    return '正在生成：$value1';
  }

  @override
  String downloadExecution8(String value1) {
    return '已生成并打开：$value1';
  }

  @override
  String get downloadExecution9 => '已生成章节，可从文件列表打开';

  @override
  String downloadExecution10(String value1) {
    return '生成失败：$value1';
  }

  @override
  String downloadExecution11(String value1) {
    return '已提交 $value1 个下载任务';
  }

  @override
  String downloadExecution12(String value1) {
    return '已下载 $value1 个章节';
  }

  @override
  String downloadExecution13(String value1) {
    return '已生成 $value1 个剧本';
  }

  @override
  String downloadExecution14(String value1) {
    return '跳过 $value1 个已完成或下载中的章节';
  }

  @override
  String downloadExecution15(String value1) {
    return '失败 $value1 个';
  }

  @override
  String get downloadExecution16 => '正在取消下载…';

  @override
  String downloadExecution17(String value1) {
    return '正在下载：$value1';
  }

  @override
  String get downloadExecution18 => '剧本没有可编辑事件';

  @override
  String downloadExecution19(String value1) {
    return '正在从备用源下载：$value1';
  }

  @override
  String get downloadExecution20 => '已下载章节，可从文件列表打开';

  @override
  String get downloadExecution21 => '已暂停下载，可在任务列表中继续';

  @override
  String downloadFileActions1(String value1) {
    return '已完成下载：$value1';
  }

  @override
  String get downloadFileActions2 => '当前下载请先暂停，再移除任务';

  @override
  String get downloadFileActions3 => '取消下载任务？';

  @override
  String get downloadFileActions4 => '移除下载记录？';

  @override
  String downloadFileActions5(String value1) {
    return '将取消“$value1”的后台任务，并移除任务记录。';
  }

  @override
  String get downloadFileActions6 => '只移除任务记录，不删除已下载文件。';

  @override
  String get downloadFileActions7 => '取消并移除';

  @override
  String get downloadFileActions8 => '移除';

  @override
  String get downloadFileActions9 => '已移除下载任务记录';

  @override
  String get downloadFileActions10 => '没有已完成的任务记录';

  @override
  String downloadFileActions11(String value1) {
    return '已清理 $value1 条已完成任务记录';
  }

  @override
  String get downloadFileActions12 => '待下载';

  @override
  String get downloadFileActions13 => '等待中';

  @override
  String get downloadFileActions14 => '上次运行中断';

  @override
  String get downloadFileActions15 => '已暂停';

  @override
  String get downloadFileActions16 => '已完成';

  @override
  String get downloadFileActions17 => '失败';

  @override
  String get downloadFileActions18 => '已取消';

  @override
  String downloadFileActions19(String value1) {
    return '已打开 $value1';
  }

  @override
  String downloadFileActions20(String value1) {
    return '该文件不是可识别的剧本 JSON：$value1';
  }

  @override
  String get downloadFileActions21 => '删除下载文件？';

  @override
  String downloadFileActions22(String value1) {
    return '将从应用下载目录删除“$value1”，不会影响本地翻译项目。';
  }

  @override
  String get downloadFileActions23 => '删除';

  @override
  String downloadFileActions24(String value1) {
    return '已删除 $value1';
  }

  @override
  String downloadFileActions25(String value1) {
    return '删除文件失败：$value1';
  }

  @override
  String downloadFileActions26(String value1, String value2) {
    return '$value1失败：$value2';
  }

  @override
  String get downloadFileActions27 => '分享文件';

  @override
  String get downloadFileActions28 => '打开文件夹';

  @override
  String get downloadFileActions29 => '作为剧本打开';

  @override
  String get downloadFileActions30 => '删除下载文件';

  @override
  String get downloadLists1 => '暂无下载任务';

  @override
  String get downloadLists2 => '在故事目录选择要下载的章节';

  @override
  String get downloadLists3 => '下载任务';

  @override
  String get downloadLists4 => '清理已完成';

  @override
  String get downloadLists5 => '下载全部待处理任务';

  @override
  String get downloadLists6 => '继续下载';

  @override
  String get downloadLists7 => '移除任务记录';

  @override
  String get downloadLists8 => '暂无已下载文件';

  @override
  String get downloadLists9 => '按类别筛选';

  @override
  String get downloadLists10 => '全部类别';

  @override
  String downloadLists11(String value1) {
    return '$value1 个文件';
  }

  @override
  String get downloadLists12 => '文件操作';

  @override
  String get downloadPage1 => '故事';

  @override
  String get downloadPage2 => '故事目录';

  @override
  String get downloadPage3 => '任务';

  @override
  String get downloadPage4 => '文件';

  @override
  String get downloadPage5 => '已下载文件';

  @override
  String get downloadPage6 => '未能保存同名文件设置';

  @override
  String downloadPage7(String value1) {
    return '同名文件：$value1';
  }

  @override
  String get downloadPage8 => '跳过';

  @override
  String get downloadPage9 => '替换';

  @override
  String get downloadPage10 => '同名文件：跳过';

  @override
  String get downloadPage11 => '同名文件：替换';

  @override
  String get downloadPage12 => '刷新目录';

  @override
  String get downloadPage13 => '暂停下载';

  @override
  String get downloadPage14 => '正在处理章节…';

  @override
  String get downloadPage15 => '请勾选章节';

  @override
  String get downloadPage16 => '下载并打开章节';

  @override
  String downloadPage17(String value1) {
    return '下载所选 $value1 个章节';
  }

  @override
  String get editorCardPager1 => '上一张卡片';

  @override
  String get editorCardPager2 => '下一张卡片';

  @override
  String get editorCardProgress1 => '未翻译';

  @override
  String get editorCardProgress2 => '已翻译';

  @override
  String get editorCardProgress3 => '有规范问题';

  @override
  String get editorCardProgress4 => '条目进度';

  @override
  String editorCardProgress5(String value1, String value2, String value3) {
    return '第 $value1 条，共 $value2 条，$value3';
  }

  @override
  String editorCardProgress6(String value1) {
    return '第 $value1 条';
  }

  @override
  String get editorDrop1 => '正在载入文件，请稍后重试';

  @override
  String get editorDrop2 => '请先拖入剧本，再载入翻译文件';

  @override
  String get editorDrop3 => '文件不可读取或不是 UTF-8 文本';

  @override
  String get editorDrop4 => '松开以载入剧本';

  @override
  String get editorDrop5 => '载入校对参考';

  @override
  String get editorDrop6 => '载入当前译文';

  @override
  String get editorFiles1 => '文件没有可载入的剧本事件';

  @override
  String editorFiles2(String value1) {
    return '已加载 $value1 个剧本事件';
  }

  @override
  String editorFiles3(String value1) {
    return '读取剧本失败：$value1';
  }

  @override
  String get editorFiles4 => '请先加载剧本 JSON';

  @override
  String get editorFiles5 => '没有可载入的翻译条目';

  @override
  String editorFiles6(String value1, String value2, String value3) {
    return '翻译条目与剧本不匹配（原稿 $value1 行，文件 $value2 行，类型不一致 $value3 行）';
  }

  @override
  String editorFiles7(String value1) {
    return '读取翻译文件失败：$value1';
  }

  @override
  String get editorFiles8 => '当前校对参考、参考角色名和多余行将被新文件替换。';

  @override
  String get editorFiles9 => '当前译文、角色译名和多余行将被新文件替换。';

  @override
  String get editorFiles10 => 'TXT v2（推荐）';

  @override
  String get editorFiles11 => '旧 TXT（保留 \\N）';

  @override
  String get editorFiles12 => '旧 TXT（不保存 \\N）';

  @override
  String get editorFiles13 => '分享译文';

  @override
  String get editorFiles14 => '导出译文';

  @override
  String editorFiles15(String value1, String value2) {
    return '未译回退 $value1 条 · 有意留空 $value2 条';
  }

  @override
  String editorFiles16(String value1, String value2) {
    return '有提示 $value1 条$value2';
  }

  @override
  String editorFiles17(String value1) {
    return ' · 多余条目 $value1 条';
  }

  @override
  String get editorFiles18 => '旧 TXT 会将有意留空的正文回退为原文。';

  @override
  String get editorFiles19 => '翻译';

  @override
  String get editorFiles20 => '校对';

  @override
  String get editorFiles21 => '合意';

  @override
  String get editorFiles22 => '无标签';

  @override
  String get editorFiles23 => '导出标题';

  @override
  String get editorFiles24 => '继续分享';

  @override
  String get editorFiles25 => '继续导出';

  @override
  String get editorFiles26 => '已打开系统分享面板';

  @override
  String get editorFiles27 => '已导出译文 TXT';

  @override
  String get editorFiles28 => '分享';

  @override
  String get editorFiles29 => '导出';

  @override
  String get editorFiles30 => 'Sekai Text 校对问题报告';

  @override
  String editorFiles31(String value1) {
    return '剧本：$value1';
  }

  @override
  String editorFiles32(String value1) {
    return '问题行：$value1';
  }

  @override
  String editorFiles33(String value1) {
    return '参考文件多出：$value1 行';
  }

  @override
  String editorFiles34(String value1) {
    return '当前译文多出：$value1 行';
  }

  @override
  String editorFiles35(String value1, String value2) {
    return '第 $value1 行 · $value2';
  }

  @override
  String editorFiles36(String value1) {
    return '原文：$value1';
  }

  @override
  String editorFiles37(String value1) {
    return '译文：$value1';
  }

  @override
  String editorFiles38(String value1) {
    return '参考：$value1';
  }

  @override
  String editorFiles39(String value1) {
    return '问题：$value1';
  }

  @override
  String get editorFiles40 => '角色/顺序不一致';

  @override
  String get editorFiles41 => '与参考译文不同';

  @override
  String get editorFiles42 => '校对文件多余行：';

  @override
  String get editorFiles43 => '当前译文多余行：';

  @override
  String get editorFiles44 => '导出校对问题报告';

  @override
  String get editorFiles45 => '已导出校对问题报告';

  @override
  String get editorNavigation1 => '没有带提示的条目';

  @override
  String get editorNavigation2 => '没有未译条目';

  @override
  String get editorNavigation3 => '没有待确认条目';

  @override
  String editorNavigation4(String value1) {
    return '已显示全部条目，定位到第 $value1 条';
  }

  @override
  String get editorPage1 => '正在保存项目…';

  @override
  String get editorPage2 => '已保存到项目';

  @override
  String get editorPage3 => '项目保存失败，点此重试';

  @override
  String get editorPage4 => '已撤销上一步编辑';

  @override
  String get editorPage5 => '已重做上一步编辑';

  @override
  String get editorPage6 => '翻译编辑';

  @override
  String editorPage7(String value1, String value2, String value3) {
    return '已译 $value1 / $value2 · 问题 $value3';
  }

  @override
  String get editorPage8 => '撤销';

  @override
  String get editorPage9 => '重做';

  @override
  String get editorPage10 => '保存';

  @override
  String get editorPage11 => '编辑工具';

  @override
  String get editorPage12 => '导入';

  @override
  String get editorPage13 => '跳转到下一条';

  @override
  String get editorPage14 => '下一未译';

  @override
  String get editorPage15 => '下一提示';

  @override
  String get editorPage16 => '搜索';

  @override
  String get editorPage17 => '搜索角色或文本';

  @override
  String get editorPage18 => '也可输入条目编号';

  @override
  String get editorPage19 => '清除搜索关键词';

  @override
  String get editorPage20 => '筛选与工作模式';

  @override
  String get editorPage21 => '切换到列表模式';

  @override
  String get editorPage22 => '切换到卡片模式';

  @override
  String get editorPage23 => '卡片模式';

  @override
  String get editorPage24 => '列表模式';

  @override
  String get editorPage25 => '没有匹配的行';

  @override
  String get editorPage26 => '拖入剧本 JSON 或 ASSET 开始工作';

  @override
  String get editorPage27 => '导入一个剧本 JSON 开始工作';

  @override
  String get editorPage28 => '导入剧本';

  @override
  String get editorReview1 => '批量替换译文';

  @override
  String get editorReview2 => '查找内容';

  @override
  String get editorReview3 => '替换为';

  @override
  String get editorReview4 => '查找内容不能为空';

  @override
  String get editorReview5 => '没有找到匹配译文';

  @override
  String editorReview6(String value1) {
    return '已替换 $value1 处译文';
  }

  @override
  String get editorReview7 => '清空全部译文？';

  @override
  String get editorReview8 => '此操作会清空当前项目的全部译文，但可以使用撤销恢复。';

  @override
  String get editorReview9 => '清空';

  @override
  String get editorReview10 => '当前没有译文';

  @override
  String editorReview11(String value1) {
    return '已清空 $value1 行译文';
  }

  @override
  String get editorReview12 => '清除校对参考？';

  @override
  String get editorReview13 => '会移除参考译文、参考角色名和多余参考行；当前译文不会改变。';

  @override
  String get editorReview14 => '清除';

  @override
  String get editorReview15 => '当前没有校对参考';

  @override
  String editorReview16(String value1) {
    return '已清除 $value1 条校对参考';
  }

  @override
  String get editorReview17 => '用原文填充译文？';

  @override
  String get editorReview18 => '会覆盖当前译文和角色译名，填充后的内容可以使用撤销恢复。';

  @override
  String get editorReview19 => '填充';

  @override
  String get editorReview20 => '原文已经填充';

  @override
  String editorReview21(String value1) {
    return '已用原文填充 $value1 行';
  }

  @override
  String get editorReview22 => '没有需要规范的对白标点';

  @override
  String editorReview23(String value1) {
    return '已规范 $value1 行对白';
  }

  @override
  String get editorReview24 => '译文多出条目';

  @override
  String get editorReview25 => '校对文件多出条目';

  @override
  String editorReview26(String value1) {
    return '检查结果（$value1 行）';
  }

  @override
  String get editorReview27 => '没有发现问题';

  @override
  String editorReview28(String value1) {
    return '已在第 $value1 行后新增对话';
  }

  @override
  String get editorReview29 => '删除事件？';

  @override
  String editorReview30(String value1, String value2) {
    return '将删除第 $value1 行“$value2”及其当前译文。';
  }

  @override
  String get editorReview31 => '已删除事件';

  @override
  String get editorReview32 => '只能合并相邻且角色相同的事件';

  @override
  String get editorReview33 => '已合并当前事件与下一事件';

  @override
  String get editorReview34 => '已经是第一行';

  @override
  String get editorReview35 => '已经是最后一行';

  @override
  String get editorReview36 => '已上移当前事件';

  @override
  String get editorReview37 => '已下移当前事件';

  @override
  String get editorReview38 => '所选事件无法继续上移';

  @override
  String get editorReview39 => '所选事件无法继续下移';

  @override
  String get editorReview40 => '已批量上移所选事件';

  @override
  String get editorReview41 => '已批量下移所选事件';

  @override
  String editorReview42(String value1) {
    return '批量重排（已选 $value1 行）';
  }

  @override
  String get editorReview43 => '上移所选';

  @override
  String get editorReview44 => '下移所选';

  @override
  String get editorReview45 => '完成';

  @override
  String get editorReview46 => '角色统计';

  @override
  String get editorReview47 => '暂无角色对话';

  @override
  String editorReview48(String value1, String value2, String value3) {
    return '$value1/$value2 行已翻译 · $value3 字';
  }

  @override
  String get editorRules1 => '翻译检查与替换规则';

  @override
  String get editorRules2 => '内置标点和用词检查';

  @override
  String get editorRules3 => '内置规范替换';

  @override
  String editorRules4(String value1, String value2) {
    return '$value1 · $value2';
  }

  @override
  String get editorRules5 => '检查';

  @override
  String get editorRules6 => '删除规则';

  @override
  String get editorRules7 => '添加规则';

  @override
  String get editorRules8 => '添加翻译规则';

  @override
  String get editorRules9 => '编辑翻译规则';

  @override
  String get editorRules10 => '规则类型';

  @override
  String get editorRules11 => '匹配时提示';

  @override
  String get editorRules12 => '匹配时替换';

  @override
  String get editorRules13 => '正则表达式';

  @override
  String get editorRules14 => '提示文字';

  @override
  String get editorRules15 => '替换文字';

  @override
  String get editorRules16 => '可用 \$1 引用捕获组';

  @override
  String get editorRules17 => '匹配整条译文';

  @override
  String get editorRules18 => '检查正则表达式和必填内容';

  @override
  String get editorRules19 => '保存规则';

  @override
  String get editorTools1 => '只看未翻译';

  @override
  String get editorTools2 => '只看问题';

  @override
  String get editorTools3 => '只看差异';

  @override
  String get editorTools4 => '只看场景';

  @override
  String get editorTools5 => '只看疑似闪回';

  @override
  String get editorTools6 => '重置';

  @override
  String get editorTools7 => '打开其他剧本';

  @override
  String get editorTools8 => '导入译文';

  @override
  String get editorTools9 => '导入参考译文';

  @override
  String get editorTools10 => '字号与录入';

  @override
  String get editorTools11 => '编辑区字号';

  @override
  String get editorTools12 => '正文换行标记';

  @override
  String get editorTools13 => '显示与比较';

  @override
  String get editorTools14 => '同步相同场景译文';

  @override
  String get editorTools15 => '同步相同说话人译名';

  @override
  String get editorTools16 => '自动规范标点和用词';

  @override
  String get editorTools17 => '显示参考译文';

  @override
  String get editorTools18 => '高亮参考差异';

  @override
  String get editorTools19 => '显示载入时译文';

  @override
  String get editorTools20 => '高亮载入后的修改';

  @override
  String get editorTools21 => '保存与导出';

  @override
  String get editorTools22 => '保存到项目';

  @override
  String get editorTools23 => '导出问题报告';

  @override
  String get editorTools24 => '检查问题';

  @override
  String get editorTools25 => '检查与替换规则';

  @override
  String get editorTools26 => '填充原文';

  @override
  String get editorTools27 => '规范标点';

  @override
  String get editorTools28 => '批量重排';

  @override
  String get editorTools29 => '清除校对参考';

  @override
  String get editorTools30 => '清空译文';

  @override
  String get homePage1 => '全部项目';

  @override
  String get homePage2 => '未开始';

  @override
  String get homePage3 => '翻译中';

  @override
  String get homePage4 => '正文已处理';

  @override
  String get homePage5 => '最近更新';

  @override
  String get homePage6 => '最早更新';

  @override
  String get homePage7 => '文件名升序';

  @override
  String get homePage8 => '文件名降序';

  @override
  String get homePage9 => '删除项目？';

  @override
  String homePage10(String value1) {
    return '将删除“$value1”的本地翻译进度。下载缓存不会删除。';
  }

  @override
  String homePage11(String value1) {
    return '删除项目失败：$value1';
  }

  @override
  String get homePage12 => '项目管理';

  @override
  String get homePage13 => '导入项目快照';

  @override
  String get homePage14 => '搜索文件名';

  @override
  String get homePage15 => '筛选项目';

  @override
  String get homePage16 => '排序项目';

  @override
  String get homePage17 => '无法读取本地项目';

  @override
  String get homePage18 => '重试';

  @override
  String get homePage19 => '没有符合条件的项目';

  @override
  String homePage20(String value1, String value2) {
    return '显示 $value1 / $value2 个项目';
  }

  @override
  String get homePage21 => '清除搜索和筛选';

  @override
  String homePage22(String value1, String value2) {
    return '翻译 · 已处理 $value1 / $value2';
  }

  @override
  String homePage23(String value1) {
    return '校对 · $value1';
  }

  @override
  String get homePage24 => '未导入参考译文';

  @override
  String get homePage25 => '无可匹配条目';

  @override
  String homePage26(String value1, String value2) {
    return '校对 · $value1 / $value2';
  }

  @override
  String homePage27(String value1) {
    return '参考稿多出 $value1 条';
  }

  @override
  String get homePage28 => '项目操作';

  @override
  String get homePage29 => '分享项目快照';

  @override
  String get homePage30 => '删除项目';

  @override
  String homePage31(String value1) {
    return '跳到待确认 · $value1 条';
  }

  @override
  String get homePage32 => '暂无已保存项目';

  @override
  String get homePage33 => '打开本地剧本，或从故事目录下载章节。';

  @override
  String homePage34(String value1, String value2) {
    return '已翻译 $value1 / $value2';
  }

  @override
  String get homePage35 => '打开剧本';

  @override
  String get homePage36 => '继续编辑';

  @override
  String get homePage37 => '下载剧本';

  @override
  String get settingsPage1 => '清理下载缓存？';

  @override
  String get settingsPage2 => '会删除已下载剧本和故事目录缓存，不会删除当前项目。';

  @override
  String get settingsPage3 => '清理';

  @override
  String get settingsPage4 => '下载和目录缓存已清理';

  @override
  String get settingsPage5 => '显示';

  @override
  String get settingsPage6 => '界面主题';

  @override
  String get settingsPage7 => '跟随系统';

  @override
  String get settingsPage8 => '浅色';

  @override
  String get settingsPage9 => '深色';

  @override
  String get settingsPage10 => '文字大小';

  @override
  String settingsPage11(String value1) {
    return '$value1 · 与系统字体大小叠加生效';
  }

  @override
  String get settingsPage12 => '内容与存储';

  @override
  String get settingsPage13 => '清理已下载剧本';

  @override
  String get settingsPage14 => '同时清理故事目录和下载任务';

  @override
  String get settingsPage15 => '当前跟随系统设置';

  @override
  String get settingsPage16 => '当前使用浅色主题';

  @override
  String get settingsPage17 => '当前使用深色主题';

  @override
  String get settingsPage18 => '较小';

  @override
  String get settingsPage19 => '较大';

  @override
  String get settingsPage20 => '特大';

  @override
  String get settingsPage21 => '标准';

  @override
  String get dataSourceSetting1 => '故事数据源';

  @override
  String get dataSourceSetting2 => '发现、测速并按可用性切换来源';

  @override
  String get mediaCacheSetting1 => '图片和语音缓存';

  @override
  String get mediaCacheSetting2 => '按最近使用自动清理';

  @override
  String get mediaCacheSetting3 =>
      '打开剧情后会在后台缓存语音。语音下载满 30 天自动清理，达到容量上限时优先清理最久未使用的资源。正在试听的文件会保留到停止播放。';

  @override
  String get mediaCacheSetting4 => '立即清理图片和语音';

  @override
  String mediaCacheSetting5(String value1) {
    return '无法管理媒体缓存：$value1';
  }

  @override
  String get mediaCacheSetting6 => '正在读取';

  @override
  String get storageRootSetting1 => '文件根目录';

  @override
  String get storageRootSetting2 => '当前目录';

  @override
  String get storageRootSetting3 => '下次启动使用';

  @override
  String get storageRootSetting4 =>
      '重启后切换。每个目录独立保存项目、下载、缓存、设置和日志。原文件不会移动，切回原目录可继续使用。请先完成后台下载。';

  @override
  String get storageRootSetting5 => '选择文件夹';

  @override
  String get storageRootSetting6 => '选择可写的空文件夹或已使用的根目录';

  @override
  String get storageRootSetting7 => '使用应用内子目录';

  @override
  String get storageRootSetting8 => '恢复默认目录';

  @override
  String get storageRootSetting9 => '选择文件根目录';

  @override
  String get storageRootSetting10 => '应用内子目录';

  @override
  String get storageRootSetting11 => '文件夹名称';

  @override
  String get storageRootSetting12 => '使用';

  @override
  String get storageRootSetting13 => '目录设置已保存，重启应用后生效';

  @override
  String storageRootSetting14(String value1) {
    return '无法更改目录：$value1';
  }

  @override
  String storageRootSetting15(String value1) {
    return '重启后使用 $value1';
  }

  @override
  String get editorLineCard1 => '插入特殊字符';

  @override
  String get editorLineCard2 => '转换本条译文中的所有括号和引号';

  @override
  String editorLineCard3(String value1) {
    return '转换为$value1';
  }

  @override
  String get editorLineCard4 => '事件操作';

  @override
  String editorLineCard5(String value1) {
    return '第 $value1 个事件';
  }

  @override
  String get editorLineCard6 => '转换括号和引号';

  @override
  String get editorLineCard7 => '查看上下文';

  @override
  String get editorLineCard8 => '移动到上一事件';

  @override
  String get editorLineCard9 => '移动到下一事件';

  @override
  String get editorLineCard10 => '在下方新增对话';

  @override
  String get editorLineCard11 => '与下一事件合并';

  @override
  String get editorLineCard12 => '删除此事件';

  @override
  String get editorLineCard13 => '新增事件';

  @override
  String get editorLineCard14 => '地点横幅';

  @override
  String get editorLineCard15 => '地点角标';

  @override
  String get editorLineCard16 => '顺序不一致';

  @override
  String get editorLineCard17 => '与参考有差异';

  @override
  String get editorLineCard18 => '参考角色名不同';

  @override
  String get editorLineCard19 => '结束对话框';

  @override
  String get editorLineCard20 => '震动';

  @override
  String editorLineCard21(String value1) {
    return '疑似闪回 · $value1';
  }

  @override
  String get editorLineCard22 => '闪回来源';

  @override
  String get editorLineCard23 => '语音 ID';

  @override
  String get editorLineCard24 => '原文';

  @override
  String get editorLineCard25 => '参考译文';

  @override
  String get editorLineCard26 => '采用正文';

  @override
  String get editorLineCard27 => '采用译名';

  @override
  String get editorLineCard28 => '载入时译文';

  @override
  String get editorLineCard29 => '说话人译名';

  @override
  String get editorLineCard30 => '场景译文';

  @override
  String editorLineCard31(String value1) {
    return '无法增加换行，最多 $value1 行';
  }

  @override
  String editorLineCard32(String value1, String value2) {
    return '最长行加权长度 $value1 · 字符数 $value2';
  }

  @override
  String get voicePreview1 => '缓存中';

  @override
  String get voicePreview2 => '等待 Wi-Fi';

  @override
  String get voicePreview3 => '已缓存';

  @override
  String get voicePreview4 => '缓存未完成';

  @override
  String get voicePreview5 => '剧情语音缓存';

  @override
  String get voicePreview6 => '暂停预缓存';

  @override
  String get voicePreview7 => '重新检查并缓存';

  @override
  String get voicePreview8 => '仅在 Wi-Fi 下自动缓存';

  @override
  String get voicePreview9 => '手动试听仍可使用当前网络';

  @override
  String get voicePreview10 => '无法保存语音缓存设置';

  @override
  String voicePreview11(String value1) {
    return '语音 · $value1';
  }

  @override
  String get voicePreview12 => '取消加载语音';

  @override
  String get voicePreview13 => '暂停语音';

  @override
  String get voicePreview14 => '继续语音';

  @override
  String get voicePreview15 => '重试语音';

  @override
  String get voicePreview16 => '播放语音';

  @override
  String get voicePreview17 => '正在加载原声';

  @override
  String get voicePreview18 => '播放原声';

  @override
  String get voicePreview19 => '原声已暂停';

  @override
  String get voicePreview20 => '原声播放失败';

  @override
  String get voicePreview21 => '暂停原声';

  @override
  String get voicePreview22 => '继续原声';

  @override
  String get voicePreview23 => '查看播放错误';

  @override
  String get voicePreview24 => '播放失败';

  @override
  String get voicePreview25 => '关闭播放器';

  @override
  String get voicePreview26 => '语音播放进度';

  @override
  String get areaDialogueFilters1 => '地点';

  @override
  String get areaDialogueFilters2 => '全部地点';

  @override
  String get areaDialogueFilters3 => '筛选方式';

  @override
  String get areaDialogueFilters4 => '筛选条件';

  @override
  String get areaDialogueFilters5 => '编号范围';

  @override
  String areaDialogueFilters6(String value1, String value2) {
    return '$value1 至 $value2';
  }

  @override
  String get areaDialogueFilters7 => '不限';

  @override
  String get areaDialogueFilters8 => '编号类型';

  @override
  String get areaDialogueFilters9 => '起始编号';

  @override
  String get areaDialogueFilters10 => '结束编号';

  @override
  String get areaDialogueFilters11 => '清除范围';

  @override
  String get cardArtworkPreview1 => '特训后';

  @override
  String get cardArtworkPreview2 => '特训前';

  @override
  String get cardArtworkPreview3 => '卡图加载失败，重试';

  @override
  String get cardArtworkPreview4 => '保存卡图';

  @override
  String get cardArtworkPreview5 => '已保存';

  @override
  String get cardArtworkPreview6 => '分享卡图';

  @override
  String get catalogTabs1 => '主线';

  @override
  String get catalogTabs2 => '活动';

  @override
  String get catalogTabs3 => '特殊';

  @override
  String get catalogTabs4 => '地图';

  @override
  String get catalogTabs5 => '语音';

  @override
  String chapterChecklist1(String value1) {
    return '第 $value1 章';
  }

  @override
  String chapterChecklist2(String value1, String value2, String value3) {
    return '$value1  $value2/$value3';
  }

  @override
  String get chapterChecklist3 => '对话';

  @override
  String get chapterChecklist4 => '章节';

  @override
  String get chapterChecklist5 => '切换为年份升序';

  @override
  String get chapterChecklist6 => '切换为年份降序';

  @override
  String get chapterChecklist7 => '取消全选';

  @override
  String get chapterChecklist8 => '全选';

  @override
  String get chapterChecklist9 => '暂无章节';

  @override
  String get chapterChecklist10 => '对话信息';

  @override
  String get chapterChecklist11 => '章节信息';

  @override
  String get characterStoryFilters1 => '生日';

  @override
  String characterStoryFilters2(String value1) {
    return '$value1 星';
  }

  @override
  String get characterStoryPickerRow1 => '卡片剧情';

  @override
  String specialStoryPickerRow1(String value1) {
    return '开始  $value1';
  }

  @override
  String storyCardTitle1(String value1) {
    return '结束  $value1';
  }

  @override
  String get storyCardTitle2 => '未提供';

  @override
  String storyCardTitle3(String value1) {
    return '活动序号 $value1';
  }

  @override
  String storyCardTitle4(String value1) {
    return '$value1 个章节';
  }
}
