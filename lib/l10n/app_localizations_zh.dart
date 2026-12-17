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

  @override
  String get languageSetting => '语言';

  @override
  String get languageSettingHint => '切换应用显示语言';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get androidReadExternalFileFailed => '無法讀取外部檔案';

  @override
  String get projectsTab => '專案';

  @override
  String get downloadsTab => '下載';

  @override
  String get editorTab => '編輯';

  @override
  String get settingsTab => '設定';

  @override
  String main1(String value1) {
    return '無法初始化應用數據目錄，請檢查設備存儲空間和目錄權限后重啟。\n$value1';
  }

  @override
  String get appShell1 => '當前專案保存失敗';

  @override
  String get appShell2 => '當前譯文仍在編輯器中。可以重試保存，或導出專案快照備份。';

  @override
  String get appShell3 => '留在當前專案';

  @override
  String get appShell4 => '導出快照';

  @override
  String get appShell5 => '重試保存';

  @override
  String get appShell6 => '檔案沒有可編輯的劇本事件';

  @override
  String appShell7(String value1) {
    return '打開劇本失敗：$value1';
  }

  @override
  String appShell8(String value1) {
    return '已從系統檔案打開 $value1 個劇本事件';
  }

  @override
  String appShell9(String value1) {
    return '打開系統檔案失敗：$value1';
  }

  @override
  String appShell10(String value1) {
    return '已收到 $value1，請先打開劇本再載入翻譯檔案';
  }

  @override
  String appShell11(String value1) {
    return '載入系統翻譯檔案失敗：$value1';
  }

  @override
  String appShell12(String value1) {
    return '打開翻譯檔案：$value1';
  }

  @override
  String get appShell13 => '請選擇這個系統檔案在當前劇本中的用途。';

  @override
  String get appShell14 => '取消';

  @override
  String get appShell15 => '載入為譯文';

  @override
  String get appShell16 => '載入為校對檔案';

  @override
  String get appShell17 => '請先打開劇本，再載入譯文或校對檔案';

  @override
  String appShell18(String value1) {
    return '載入下載翻譯檔案失敗：$value1';
  }

  @override
  String get appShell19 => '替換校對參考？';

  @override
  String get appShell20 => '替換當前譯文？';

  @override
  String appShell21(String value1) {
    return '當前校對參考將被“$value1”替換。';
  }

  @override
  String appShell22(String value1) {
    return '當前譯文將被“$value1”替換。';
  }

  @override
  String get appShell23 => '繼續';

  @override
  String get appShell24 => '專案檔案頂層必須是對象';

  @override
  String get appShell25 => '專案檔案不是 Sekai Text 專案快照';

  @override
  String appShell26(String value1) {
    return '專案導入失敗：$value1';
  }

  @override
  String get appShell27 => '覆蓋本地專案？';

  @override
  String appShell28(String value1) {
    return '本地已有“$value1”的專案快照。繼續導入會覆蓋本地譯文、校對狀態和滾動位置。';
  }

  @override
  String get appShell29 => '覆蓋';

  @override
  String get appShell30 => '無法寫入導入的專案';

  @override
  String appShell31(String value1) {
    return '已導入專案：$value1';
  }

  @override
  String get appShell32 => '已取消導出';

  @override
  String get appShell33 => '專案已導出';

  @override
  String appShell34(String value1) {
    return '專案導出失敗：$value1';
  }

  @override
  String get appShell35 => '已打開專案快照分享面板';

  @override
  String appShell36(String value1) {
    return '專案分享失敗：$value1';
  }

  @override
  String areaDialogue1(String value1, String value2) {
    return '每月對話 · 20$value1-$value2';
  }

  @override
  String areaDialogue2(String value1) {
    return '愚人節 · $value1';
  }

  @override
  String areaDialogue3(String value1) {
    return '$value1 周年對話';
  }

  @override
  String get areaDialogue4 => '其他限定對話';

  @override
  String get areaDialogue5 => '其他更新／未歸類';

  @override
  String areaDialogue6(String value1, String value2, String value3) {
    return '第 $value1 期 · $value2（ID $value3）';
  }

  @override
  String get areaDialogue7 => '初始對話（推斷）';

  @override
  String get areaDialogue8 => '對話類型';

  @override
  String get areaDialogue9 => '更新批次';

  @override
  String get areaDialogue10 => '解鎖活動';

  @override
  String get areaDialogue11 => '追加活動（推斷）';

  @override
  String get areaDialogue12 => '歸檔日期';

  @override
  String get areaDialogue13 => '普通';

  @override
  String get areaDialogue14 => '限定';

  @override
  String get areaDialogue15 => '未分類';

  @override
  String areaDialogue16(String value1) {
    return '其他（$value1）';
  }

  @override
  String get areaDialogue17 => '無活動關聯／未歸類';

  @override
  String get areaDialogue18 => '初始／特殊批次／未歸類';

  @override
  String areaDialogue19(String value1) {
    return '$value1 年';
  }

  @override
  String get areaDialogue20 => '年份未知';

  @override
  String get areaDialogue21 => '未設定歸檔日期';

  @override
  String get areaDialogueRange1 => '請輸入正整數 TalkId，可加 S 前綴';

  @override
  String get areaDialogueRange2 => '請輸入正整數 ID';

  @override
  String get areaDialogueRange3 => 'TalkId 范圍兩端須同為普通或特殊編號';

  @override
  String get areaDialogueRange4 => '起始編號不能大于結束編號';

  @override
  String get flashback1 => '卡面劇情';

  @override
  String get flashback2 => '活動劇情';

  @override
  String get flashback3 => '主線序章';

  @override
  String get flashback4 => '主線劇情';

  @override
  String get flashback5 => '未知劇情';

  @override
  String flashback6(String value1, String value2) {
    return '第 $value1 期 · $value2';
  }

  @override
  String flashback7(String value1, String value2) {
    return '$value1 · 第 $value2 話';
  }

  @override
  String get projectSnapshot1 => '關閉';

  @override
  String projectSnapshot2(String value1) {
    return '$value1';
  }

  @override
  String get projectSnapshot3 => '未命名專案';

  @override
  String get scriptDocument1 => '劇本缺少有效的 ScenarioId';

  @override
  String get scriptDocument2 => '當前事件與原劇本不一致，請恢復原劇本事件或使用舊 TXT';

  @override
  String get scriptDocument3 => '劇本 JSON 頂層必須是對象';

  @override
  String get scriptDocument4 => '場景';

  @override
  String get storyCatalog1 => '其他';

  @override
  String get storyCatalog2 => '前篇';

  @override
  String get storyCatalog3 => '后篇';

  @override
  String storyCatalog4(String value1) {
    return '第$value1話';
  }

  @override
  String storyCatalog5(String value1) {
    return '活動 ID $value1';
  }

  @override
  String get storyCatalog6 => '未知組合';

  @override
  String storyCatalog7(String value1, String value2) {
    return '第$value1章$value2';
  }

  @override
  String storyCatalog8(String value1) {
    return '活動 $value1';
  }

  @override
  String storyCatalog9(String value1) {
    return '角色$value1';
  }

  @override
  String storyCatalog10(String value1) {
    return '地圖 $value1';
  }

  @override
  String storyCatalog11(String value1) {
    return '對話$value1';
  }

  @override
  String storyCatalog12(String value1) {
    return '語音$value1';
  }

  @override
  String get storyCatalog13 => '春季語音';

  @override
  String get storyCatalog14 => '夏季語音';

  @override
  String get storyCatalog15 => '秋季語音';

  @override
  String get storyCatalog16 => '冬季語音';

  @override
  String get storyCatalog17 => '新年語音';

  @override
  String get storyCatalog18 => '節分語音';

  @override
  String get storyCatalog19 => '情人節語音';

  @override
  String get storyCatalog20 => '女兒節語音';

  @override
  String get storyCatalog21 => '白情語音';

  @override
  String get storyCatalog22 => '愚人節語音';

  @override
  String get storyCatalog23 => '七夕語音';

  @override
  String get storyCatalog24 => '萬圣節語音';

  @override
  String get storyCatalog25 => '圣誕節語音';

  @override
  String get storyCatalog26 => '年末語音';

  @override
  String get storyCatalog27 => '生日語音';

  @override
  String get storyCatalog28 => '紀念日語音';

  @override
  String storyCatalog29(String value1) {
    return '系統語音$value1';
  }

  @override
  String get storyCatalog30 => '系統語音';

  @override
  String get storyCatalog31 => '生日卡';

  @override
  String storyCatalog32(String value1, String value2) {
    return '第 $value1 話 · $value2';
  }

  @override
  String get storyCatalog33 => '25時、ナイトコードで。';

  @override
  String get storyLine1 => '未譯';

  @override
  String get storyLine2 => '有意留空';

  @override
  String get storyLine3 => '沿用原文';

  @override
  String get storyLine4 => '已譯';

  @override
  String get storyLine5 => '旁白';

  @override
  String get storySource1 => '特殊劇情';

  @override
  String get storySource2 => '角色劇情';

  @override
  String get storySource3 => '地圖對話';

  @override
  String get storySource4 => '主界面語音';

  @override
  String get storySource5 => '自動';

  @override
  String get translationDocument1 => '校對參考';

  @override
  String get translationDocument2 => '譯文';

  @override
  String translationDocument3(String value1) {
    return '匹配 $value1';
  }

  @override
  String translationDocument4(String value1) {
    return '類型不一致 $value1';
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
    return '已載入$value1：原稿 $value2 行，檔案 $value3 行（$value4）';
  }

  @override
  String translationDocument8(String value1, String value2) {
    return 'TXT v2 第 $value1 行：$value2';
  }

  @override
  String get translationDocument9 => '正文前缺少條目標記';

  @override
  String get translationDocument10 => '第一條有效行必須是 @version:2';

  @override
  String get translationDocument11 => '@scenario 重復或位置不合法';

  @override
  String translationDocument12(String value1) {
    return '劇本識別碼不匹配，當前劇本為 $value1';
  }

  @override
  String get translationDocument13 => '缺少 @scenario';

  @override
  String get translationDocument14 => '未知標簽或條目標記格式錯誤';

  @override
  String get translationDocument15 => '條目編號或說話人格式錯誤';

  @override
  String translationDocument16(String value1) {
    return '重復條目 @$value1';
  }

  @override
  String translationDocument17(String value1) {
    return '條目 @$value1 的類型或編號與原劇本不匹配';
  }

  @override
  String get translationDocument18 => 'TXT v2 缺少版本或劇本識別碼';

  @override
  String translationDocument19(String value1) {
    return 'TXT v2 缺少條目 @$value1';
  }

  @override
  String translationDocument20(String value1) {
    return '對話 $value1 的說話人包含換行';
  }

  @override
  String get translationRules1 => '請填寫匹配規則和檢查提示';

  @override
  String get translationValidation1 => '譯文為空';

  @override
  String translationValidation2(String value1) {
    return '譯文超過 $value1 行';
  }

  @override
  String translationValidation3(String value1) {
    return '校對參考超過 $value1 行';
  }

  @override
  String translationValidation4(String value1, String value2) {
    return '第 $value1 行：$value2';
  }

  @override
  String translationValidation5(String value1) {
    return '第 $value1 行為空';
  }

  @override
  String translationValidation6(String value1, String value2) {
    return '第 $value1 行省略號應使用六個半角句號“$value2”';
  }

  @override
  String translationValidation7(String value1) {
    return '第 $value1 行建議使用全角括號“（）”';
  }

  @override
  String translationValidation8(String value1) {
    return '第 $value1 行建議使用中文標點';
  }

  @override
  String translationValidation9(String value1) {
    return '第 $value1 行建議將“欸”改為“誒”';
  }

  @override
  String translationValidation10(String value1) {
    return '第 $value1 行句尾缺少標點';
  }

  @override
  String translationValidation11(String value1) {
    return '第 $value1 行括號/引號前缺少標點';
  }

  @override
  String translationValidation12(String value1) {
    return '第 $value1 行標點重復';
  }

  @override
  String translationValidation13(String value1, String value2) {
    return '第 $value1 行加權長度超過 $value2';
  }

  @override
  String translationValidation14(String value1) {
    return '第 $value1 行破折號建議使用“——”';
  }

  @override
  String backgroundDownload1(String displayName, String progress) {
    return '正在下載：$displayName · $progress';
  }

  @override
  String backgroundDownload2(String displayName) {
    return '已完成：$displayName';
  }

  @override
  String backgroundDownload3(String displayName) {
    return '下載失敗：$displayName';
  }

  @override
  String backgroundDownload4(String displayName) {
    return '已暫停：$displayName';
  }

  @override
  String backgroundDownload5(String displayName) {
    return '已取消：$displayName';
  }

  @override
  String backgroundDownload6(String value1) {
    return '后臺下載失敗$value1';
  }

  @override
  String get backgroundDownload7 => '后臺下載任務不存在';

  @override
  String get catalog1 => '沒有可用的故事數據源';

  @override
  String catalog2(String value1) {
    return '$value1 不是 JSON 數組';
  }

  @override
  String get catalog3 => '伺服器返回的目錄不是有效 JSON';

  @override
  String catalog4(String value1, String value2) {
    return '無法載入 $value1：$value2';
  }

  @override
  String get characters1 => '沒有可用的角色數據源';

  @override
  String get characters2 => '角色目錄不是 JSON 數組';

  @override
  String get downloadTasks1 => '系統未接受后臺下載任務';

  @override
  String get fileService1 => '下載已取消';

  @override
  String get fileService2 => '只支持 HTTP/HTTPS 下載地址';

  @override
  String get fileService3 => 'iOS 僅支持 HTTPS 下載地址';

  @override
  String get fileService4 => '無效的卡圖資源包名';

  @override
  String get fileService5 => '不支持的卡圖格式';

  @override
  String fileService6(String value1) {
    return '卡圖已保存，無法打開分享菜單：$value1';
  }

  @override
  String fileService7(String value1, String value2) {
    return '已保存到 artwork/$value1/$value2';
  }

  @override
  String get fileService8 => '導出翻譯檔案';

  @override
  String get fileService9 => '導出專案快照';

  @override
  String fileService10(String value1) {
    return 'Sekai Text 翻譯檔案：$value1';
  }

  @override
  String fileService11(String value1) {
    return 'Sekai Text 專案快照：$value1';
  }

  @override
  String get fileService12 => '下載目錄不存在';

  @override
  String get fileService13 => '無法打開下載目錄';

  @override
  String fileService14(String value1) {
    return '伺服器返回 HTTP $value1';
  }

  @override
  String get fileService15 => '資源超過大小限制';

  @override
  String get fileService16 => '下載檔案路徑不在應用下載目錄內';

  @override
  String get mediaCache1 => '媒體資源為空';

  @override
  String get mediaStore1 => '伺服器未返回圖片';

  @override
  String get mediaStore2 => '沒有可用的圖片地址';

  @override
  String get storageRoot1 => '找不到已選目錄';

  @override
  String get storageRoot2 => '已選目錄不可用，暫時使用預設目錄。原檔案仍在原目錄。';

  @override
  String get storageRoot3 => '預設目錄不可寫，已改用應用支持目錄。';

  @override
  String get storageRoot4 => '舊媒體快取未遷移，圖片和語音將按需重新下載。';

  @override
  String get storageRoot5 => '部分舊專案或下載未能復制，原檔案仍保留在文檔目錄。';

  @override
  String get storageRoot6 => '請選擇可直接讀寫的本地目錄';

  @override
  String get storageRoot7 => '不能使用專案或快取目錄作為根目錄';

  @override
  String get storageRoot8 => '請選擇空資料夾或曾使用過的 Sekai Text 根目錄';

  @override
  String get storageRoot9 => '請輸入不含路徑分隔符的資料夾名稱';

  @override
  String get voicePlayback1 => '語音 ID 為空';

  @override
  String get voicePlayback2 => '系統語音 ID 格式無效';

  @override
  String get voicePlayback3 => '無法識別短語音角色';

  @override
  String get voicePlayback4 => '無法識別短語音組合';

  @override
  String get voicePlayback5 => '無法建立安全連接（TLS 握手失敗）';

  @override
  String get voicePlayback6 => '無法連接到伺服器';

  @override
  String get voicePlayback7 => '連接或讀取超時';

  @override
  String get voicePlayback8 => '沒有可用的語音資源地址';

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
  String get catalogFilters6 => '清除篩選';

  @override
  String get catalogFilters7 => '目錄篩選';

  @override
  String get catalogFilters8 => '活動類型';

  @override
  String get catalogFilters9 => '全部活動類型';

  @override
  String catalogPreviews1(String value1) {
    return '場景 $value1';
  }

  @override
  String catalogPreviews2(String value1) {
    return '資源包 $value1';
  }

  @override
  String catalogPreviews3(String value1) {
    return '對話編號 $value1';
  }

  @override
  String catalogPreviews4(String value1) {
    return '解鎖：$value1';
  }

  @override
  String catalogPreviews5(String value1) {
    return '追加（推斷）：$value1';
  }

  @override
  String catalogPreviews6(String value1) {
    return '歸檔：$value1';
  }

  @override
  String catalogPreviews7(String value1) {
    return '腳本 $value1';
  }

  @override
  String get catalogPreviews8 => '后續年級';

  @override
  String catalogPreviews9(String value1) {
    return '解鎖條件 $value1';
  }

  @override
  String catalogPreviews10(String value1) {
    return '語音 $value1';
  }

  @override
  String get catalogPreviews11 => '暫未載入圖片';

  @override
  String get catalogPreviews12 => '搜索活動';

  @override
  String get catalogPreviews13 => '搜索特殊劇情';

  @override
  String get catalogPreviews14 => '搜索故事';

  @override
  String get catalogPreviews15 => '從高到低，切換為從低到高';

  @override
  String get catalogPreviews16 => '從低到高，切換為從高到低';

  @override
  String get catalogPreviews17 => '全部';

  @override
  String get catalogPreviews18 => '沒有匹配的專案';

  @override
  String get catalogSelection1 => '馬拉松活動';

  @override
  String get catalogSelection2 => '歡樂嘉年華';

  @override
  String get catalogView1 => '目錄暫不可用';

  @override
  String get catalogView2 => '目錄重新整理失敗';

  @override
  String get catalogView3 => '檢查連接后可以重新載入。';

  @override
  String get catalogView4 => '仍可瀏覽上次載入的目錄。';

  @override
  String get catalogView5 => '重新載入';

  @override
  String get catalogView6 => '目錄載入詳情';

  @override
  String get catalogView7 => '查看詳情';

  @override
  String get catalogView8 => '搜索故事或章節';

  @override
  String get catalogView9 => '清除搜索';

  @override
  String get catalogView10 => '收起篩選';

  @override
  String catalogView11(String value1) {
    return '全部加入下載列表（$value1）';
  }

  @override
  String get catalogView12 => '沒有匹配的地圖對話';

  @override
  String get catalogView13 => '沒有匹配的故事';

  @override
  String get catalogView14 => '預覽故事圖片';

  @override
  String get catalogView15 => '放大活動橫幅';

  @override
  String get catalogView16 => '選擇故事';

  @override
  String get downloadExecution1 => '匹配條目已在下載列表中';

  @override
  String downloadExecution2(String value1) {
    return '已加入 $value1 條待下載任務';
  }

  @override
  String downloadExecution3(String value1) {
    return '加入下載列表失敗：$value1';
  }

  @override
  String downloadExecution4(String value1, String value2) {
    return '已處理 $value1 條下載，失敗 $value2 條';
  }

  @override
  String downloadExecution5(String value1) {
    return '下載失敗：$value1';
  }

  @override
  String downloadExecution6(String value1) {
    return '已下載并打開：$value1';
  }

  @override
  String downloadExecution7(String value1) {
    return '正在生成：$value1';
  }

  @override
  String downloadExecution8(String value1) {
    return '已生成并打開：$value1';
  }

  @override
  String get downloadExecution9 => '已生成章節，可從檔案列表打開';

  @override
  String downloadExecution10(String value1) {
    return '生成失敗：$value1';
  }

  @override
  String downloadExecution11(String value1) {
    return '已提交 $value1 個下載任務';
  }

  @override
  String downloadExecution12(String value1) {
    return '已下載 $value1 個章節';
  }

  @override
  String downloadExecution13(String value1) {
    return '已生成 $value1 個劇本';
  }

  @override
  String downloadExecution14(String value1) {
    return '跳過 $value1 個已完成或下載中的章節';
  }

  @override
  String downloadExecution15(String value1) {
    return '失敗 $value1 個';
  }

  @override
  String get downloadExecution16 => '正在取消下載…';

  @override
  String downloadExecution17(String value1) {
    return '正在下載：$value1';
  }

  @override
  String get downloadExecution18 => '劇本沒有可編輯事件';

  @override
  String downloadExecution19(String value1) {
    return '正在從備用源下載：$value1';
  }

  @override
  String get downloadExecution20 => '已下載章節，可從檔案列表打開';

  @override
  String get downloadExecution21 => '已暫停下載，可在任務列表中繼續';

  @override
  String downloadFileActions1(String value1) {
    return '已完成下載：$value1';
  }

  @override
  String get downloadFileActions2 => '當前下載請先暫停，再移除任務';

  @override
  String get downloadFileActions3 => '取消下載任務？';

  @override
  String get downloadFileActions4 => '移除下載記錄？';

  @override
  String downloadFileActions5(String value1) {
    return '將取消“$value1”的后臺任務，并移除任務記錄。';
  }

  @override
  String get downloadFileActions6 => '只移除任務記錄，不刪除已下載檔案。';

  @override
  String get downloadFileActions7 => '取消并移除';

  @override
  String get downloadFileActions8 => '移除';

  @override
  String get downloadFileActions9 => '已移除下載任務記錄';

  @override
  String get downloadFileActions10 => '沒有已完成的任務記錄';

  @override
  String downloadFileActions11(String value1) {
    return '已清理 $value1 條已完成任務記錄';
  }

  @override
  String get downloadFileActions12 => '待下載';

  @override
  String get downloadFileActions13 => '等待中';

  @override
  String get downloadFileActions14 => '上次運行中斷';

  @override
  String get downloadFileActions15 => '已暫停';

  @override
  String get downloadFileActions16 => '已完成';

  @override
  String get downloadFileActions17 => '失敗';

  @override
  String get downloadFileActions18 => '已取消';

  @override
  String downloadFileActions19(String value1) {
    return '已打開 $value1';
  }

  @override
  String downloadFileActions20(String value1) {
    return '該檔案不是可識別的劇本 JSON：$value1';
  }

  @override
  String get downloadFileActions21 => '刪除下載檔案？';

  @override
  String downloadFileActions22(String value1) {
    return '將從應用下載目錄刪除“$value1”，不會影響本地翻譯專案。';
  }

  @override
  String get downloadFileActions23 => '刪除';

  @override
  String downloadFileActions24(String value1) {
    return '已刪除 $value1';
  }

  @override
  String downloadFileActions25(String value1) {
    return '刪除檔案失敗：$value1';
  }

  @override
  String downloadFileActions26(String value1, String value2) {
    return '$value1失敗：$value2';
  }

  @override
  String get downloadFileActions27 => '分享檔案';

  @override
  String get downloadFileActions28 => '打開資料夾';

  @override
  String get downloadFileActions29 => '作為劇本打開';

  @override
  String get downloadFileActions30 => '刪除下載檔案';

  @override
  String get downloadLists1 => '暫無下載任務';

  @override
  String get downloadLists2 => '在故事目錄選擇要下載的章節';

  @override
  String get downloadLists3 => '下載任務';

  @override
  String get downloadLists4 => '清理已完成';

  @override
  String get downloadLists5 => '下載全部待處理任務';

  @override
  String get downloadLists6 => '繼續下載';

  @override
  String get downloadLists7 => '移除任務記錄';

  @override
  String get downloadLists8 => '暫無已下載檔案';

  @override
  String get downloadLists9 => '按類別篩選';

  @override
  String get downloadLists10 => '全部類別';

  @override
  String downloadLists11(String value1) {
    return '$value1 個檔案';
  }

  @override
  String get downloadLists12 => '檔案操作';

  @override
  String get downloadPage1 => '故事';

  @override
  String get downloadPage2 => '故事目錄';

  @override
  String get downloadPage3 => '任務';

  @override
  String get downloadPage4 => '檔案';

  @override
  String get downloadPage5 => '已下載檔案';

  @override
  String get downloadPage6 => '未能保存同名檔案設定';

  @override
  String downloadPage7(String value1) {
    return '同名檔案：$value1';
  }

  @override
  String get downloadPage8 => '跳過';

  @override
  String get downloadPage9 => '替換';

  @override
  String get downloadPage10 => '同名檔案：跳過';

  @override
  String get downloadPage11 => '同名檔案：替換';

  @override
  String get downloadPage12 => '重新整理目錄';

  @override
  String get downloadPage13 => '暫停下載';

  @override
  String get downloadPage14 => '正在處理章節…';

  @override
  String get downloadPage15 => '請勾選章節';

  @override
  String get downloadPage16 => '下載并打開章節';

  @override
  String downloadPage17(String value1) {
    return '下載所選 $value1 個章節';
  }

  @override
  String get editorCardPager1 => '上一張卡片';

  @override
  String get editorCardPager2 => '下一張卡片';

  @override
  String get editorCardProgress1 => '未翻譯';

  @override
  String get editorCardProgress2 => '已翻譯';

  @override
  String get editorCardProgress3 => '有規范問題';

  @override
  String get editorCardProgress4 => '條目進度';

  @override
  String editorCardProgress5(String value1, String value2, String value3) {
    return '第 $value1 條，共 $value2 條，$value3';
  }

  @override
  String editorCardProgress6(String value1) {
    return '第 $value1 條';
  }

  @override
  String get editorDrop1 => '正在載入檔案，請稍后重試';

  @override
  String get editorDrop2 => '請先拖入劇本，再載入翻譯檔案';

  @override
  String get editorDrop3 => '檔案不可讀取或不是 UTF-8 文本';

  @override
  String get editorDrop4 => '松開以載入劇本';

  @override
  String get editorDrop5 => '載入校對參考';

  @override
  String get editorDrop6 => '載入當前譯文';

  @override
  String get editorFiles1 => '檔案沒有可載入的劇本事件';

  @override
  String editorFiles2(String value1) {
    return '已載入 $value1 個劇本事件';
  }

  @override
  String editorFiles3(String value1) {
    return '讀取劇本失敗：$value1';
  }

  @override
  String get editorFiles4 => '請先載入劇本 JSON';

  @override
  String get editorFiles5 => '沒有可載入的翻譯條目';

  @override
  String editorFiles6(String value1, String value2, String value3) {
    return '翻譯條目與劇本不匹配（原稿 $value1 行，檔案 $value2 行，類型不一致 $value3 行）';
  }

  @override
  String editorFiles7(String value1) {
    return '讀取翻譯檔案失敗：$value1';
  }

  @override
  String get editorFiles8 => '當前校對參考、參考角色名和多余行將被新檔案替換。';

  @override
  String get editorFiles9 => '當前譯文、角色譯名和多余行將被新檔案替換。';

  @override
  String get editorFiles10 => 'TXT v2（推薦）';

  @override
  String get editorFiles11 => '舊 TXT（保留 \\N）';

  @override
  String get editorFiles12 => '舊 TXT（不保存 \\N）';

  @override
  String get editorFiles13 => '分享譯文';

  @override
  String get editorFiles14 => '導出譯文';

  @override
  String editorFiles15(String value1, String value2) {
    return '未譯回退 $value1 條 · 有意留空 $value2 條';
  }

  @override
  String editorFiles16(String value1, String value2) {
    return '有提示 $value1 條$value2';
  }

  @override
  String editorFiles17(String value1) {
    return ' · 多余條目 $value1 條';
  }

  @override
  String get editorFiles18 => '舊 TXT 會將有意留空的正文回退為原文。';

  @override
  String get editorFiles19 => '翻譯';

  @override
  String get editorFiles20 => '校對';

  @override
  String get editorFiles21 => '合意';

  @override
  String get editorFiles22 => '無標簽';

  @override
  String get editorFiles23 => '導出標題';

  @override
  String get editorFiles24 => '繼續分享';

  @override
  String get editorFiles25 => '繼續導出';

  @override
  String get editorFiles26 => '已打開系統分享面板';

  @override
  String get editorFiles27 => '已導出譯文 TXT';

  @override
  String get editorFiles28 => '分享';

  @override
  String get editorFiles29 => '導出';

  @override
  String get editorFiles30 => 'Sekai Text 校對問題報告';

  @override
  String editorFiles31(String value1) {
    return '劇本：$value1';
  }

  @override
  String editorFiles32(String value1) {
    return '問題行：$value1';
  }

  @override
  String editorFiles33(String value1) {
    return '參考檔案多出：$value1 行';
  }

  @override
  String editorFiles34(String value1) {
    return '當前譯文多出：$value1 行';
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
    return '譯文：$value1';
  }

  @override
  String editorFiles38(String value1) {
    return '參考：$value1';
  }

  @override
  String editorFiles39(String value1) {
    return '問題：$value1';
  }

  @override
  String get editorFiles40 => '角色/順序不一致';

  @override
  String get editorFiles41 => '與參考譯文不同';

  @override
  String get editorFiles42 => '校對檔案多余行：';

  @override
  String get editorFiles43 => '當前譯文多余行：';

  @override
  String get editorFiles44 => '導出校對問題報告';

  @override
  String get editorFiles45 => '已導出校對問題報告';

  @override
  String get editorNavigation1 => '沒有帶提示的條目';

  @override
  String get editorNavigation2 => '沒有未譯條目';

  @override
  String get editorNavigation3 => '沒有待確認條目';

  @override
  String editorNavigation4(String value1) {
    return '已顯示全部條目，定位到第 $value1 條';
  }

  @override
  String get editorPage1 => '正在保存專案…';

  @override
  String get editorPage2 => '已保存到專案';

  @override
  String get editorPage3 => '專案保存失敗，點此重試';

  @override
  String get editorPage4 => '已撤銷上一步編輯';

  @override
  String get editorPage5 => '已重做上一步編輯';

  @override
  String get editorPage6 => '翻譯編輯';

  @override
  String editorPage7(String value1, String value2, String value3) {
    return '已譯 $value1 / $value2 · 問題 $value3';
  }

  @override
  String get editorPage8 => '撤銷';

  @override
  String get editorPage9 => '重做';

  @override
  String get editorPage10 => '保存';

  @override
  String get editorPage11 => '編輯工具';

  @override
  String get editorPage12 => '導入';

  @override
  String get editorPage13 => '跳轉到下一條';

  @override
  String get editorPage14 => '下一未譯';

  @override
  String get editorPage15 => '下一提示';

  @override
  String get editorPage16 => '搜索';

  @override
  String get editorPage17 => '搜索角色或文本';

  @override
  String get editorPage18 => '也可輸入條目編號';

  @override
  String get editorPage19 => '清除搜索關鍵詞';

  @override
  String get editorPage20 => '篩選與工作模式';

  @override
  String get editorPage21 => '切換到列表模式';

  @override
  String get editorPage22 => '切換到卡片模式';

  @override
  String get editorPage23 => '卡片模式';

  @override
  String get editorPage24 => '列表模式';

  @override
  String get editorPage25 => '沒有匹配的行';

  @override
  String get editorPage26 => '拖入劇本 JSON 或 ASSET 開始工作';

  @override
  String get editorPage27 => '導入一個劇本 JSON 開始工作';

  @override
  String get editorPage28 => '導入劇本';

  @override
  String get editorReview1 => '批量替換譯文';

  @override
  String get editorReview2 => '查找內容';

  @override
  String get editorReview3 => '替換為';

  @override
  String get editorReview4 => '查找內容不能為空';

  @override
  String get editorReview5 => '沒有找到匹配譯文';

  @override
  String editorReview6(String value1) {
    return '已替換 $value1 處譯文';
  }

  @override
  String get editorReview7 => '清空全部譯文？';

  @override
  String get editorReview8 => '此操作會清空當前專案的全部譯文，但可以使用撤銷恢復。';

  @override
  String get editorReview9 => '清空';

  @override
  String get editorReview10 => '當前沒有譯文';

  @override
  String editorReview11(String value1) {
    return '已清空 $value1 行譯文';
  }

  @override
  String get editorReview12 => '清除校對參考？';

  @override
  String get editorReview13 => '會移除參考譯文、參考角色名和多余參考行；當前譯文不會改變。';

  @override
  String get editorReview14 => '清除';

  @override
  String get editorReview15 => '當前沒有校對參考';

  @override
  String editorReview16(String value1) {
    return '已清除 $value1 條校對參考';
  }

  @override
  String get editorReview17 => '用原文填充譯文？';

  @override
  String get editorReview18 => '會覆蓋當前譯文和角色譯名，填充后的內容可以使用撤銷恢復。';

  @override
  String get editorReview19 => '填充';

  @override
  String get editorReview20 => '原文已經填充';

  @override
  String editorReview21(String value1) {
    return '已用原文填充 $value1 行';
  }

  @override
  String get editorReview22 => '沒有需要規范的對白標點';

  @override
  String editorReview23(String value1) {
    return '已規范 $value1 行對白';
  }

  @override
  String get editorReview24 => '譯文多出條目';

  @override
  String get editorReview25 => '校對檔案多出條目';

  @override
  String editorReview26(String value1) {
    return '檢查結果（$value1 行）';
  }

  @override
  String get editorReview27 => '沒有發現問題';

  @override
  String editorReview28(String value1) {
    return '已在第 $value1 行后新增對話';
  }

  @override
  String get editorReview29 => '刪除事件？';

  @override
  String editorReview30(String value1, String value2) {
    return '將刪除第 $value1 行“$value2”及其當前譯文。';
  }

  @override
  String get editorReview31 => '已刪除事件';

  @override
  String get editorReview32 => '只能合并相鄰且角色相同的事件';

  @override
  String get editorReview33 => '已合并當前事件與下一事件';

  @override
  String get editorReview34 => '已經是第一行';

  @override
  String get editorReview35 => '已經是最后一行';

  @override
  String get editorReview36 => '已上移當前事件';

  @override
  String get editorReview37 => '已下移當前事件';

  @override
  String get editorReview38 => '所選事件無法繼續上移';

  @override
  String get editorReview39 => '所選事件無法繼續下移';

  @override
  String get editorReview40 => '已批量上移所選事件';

  @override
  String get editorReview41 => '已批量下移所選事件';

  @override
  String editorReview42(String value1) {
    return '批量重排（已選 $value1 行）';
  }

  @override
  String get editorReview43 => '上移所選';

  @override
  String get editorReview44 => '下移所選';

  @override
  String get editorReview45 => '完成';

  @override
  String get editorReview46 => '角色統計';

  @override
  String get editorReview47 => '暫無角色對話';

  @override
  String editorReview48(String value1, String value2, String value3) {
    return '$value1/$value2 行已翻譯 · $value3 字';
  }

  @override
  String get editorRules1 => '翻譯檢查與替換規則';

  @override
  String get editorRules2 => '內置標點和用詞檢查';

  @override
  String get editorRules3 => '內置規范替換';

  @override
  String editorRules4(String value1, String value2) {
    return '$value1 · $value2';
  }

  @override
  String get editorRules5 => '檢查';

  @override
  String get editorRules6 => '刪除規則';

  @override
  String get editorRules7 => '添加規則';

  @override
  String get editorRules8 => '添加翻譯規則';

  @override
  String get editorRules9 => '編輯翻譯規則';

  @override
  String get editorRules10 => '規則類型';

  @override
  String get editorRules11 => '匹配時提示';

  @override
  String get editorRules12 => '匹配時替換';

  @override
  String get editorRules13 => '正則表達式';

  @override
  String get editorRules14 => '提示文字';

  @override
  String get editorRules15 => '替換文字';

  @override
  String get editorRules16 => '可用 \$1 引用捕獲組';

  @override
  String get editorRules17 => '匹配整條譯文';

  @override
  String get editorRules18 => '檢查正則表達式和必填內容';

  @override
  String get editorRules19 => '保存規則';

  @override
  String get editorTools1 => '只看未翻譯';

  @override
  String get editorTools2 => '只看問題';

  @override
  String get editorTools3 => '只看差異';

  @override
  String get editorTools4 => '只看場景';

  @override
  String get editorTools5 => '只看疑似閃回';

  @override
  String get editorTools6 => '重置';

  @override
  String get editorTools7 => '打開其他劇本';

  @override
  String get editorTools8 => '導入譯文';

  @override
  String get editorTools9 => '導入參考譯文';

  @override
  String get editorTools10 => '字號與錄入';

  @override
  String get editorTools11 => '編輯區字號';

  @override
  String get editorTools12 => '正文換行標記';

  @override
  String get editorTools13 => '顯示與比較';

  @override
  String get editorTools14 => '同步相同場景譯文';

  @override
  String get editorTools15 => '同步相同說話人譯名';

  @override
  String get editorTools16 => '自動規范標點和用詞';

  @override
  String get editorTools17 => '顯示參考譯文';

  @override
  String get editorTools18 => '高亮參考差異';

  @override
  String get editorTools19 => '顯示載入時譯文';

  @override
  String get editorTools20 => '高亮載入后的修改';

  @override
  String get editorTools21 => '保存與導出';

  @override
  String get editorTools22 => '保存到專案';

  @override
  String get editorTools23 => '導出問題報告';

  @override
  String get editorTools24 => '檢查問題';

  @override
  String get editorTools25 => '檢查與替換規則';

  @override
  String get editorTools26 => '填充原文';

  @override
  String get editorTools27 => '規范標點';

  @override
  String get editorTools28 => '批量重排';

  @override
  String get editorTools29 => '清除校對參考';

  @override
  String get editorTools30 => '清空譯文';

  @override
  String get homePage1 => '全部專案';

  @override
  String get homePage2 => '未開始';

  @override
  String get homePage3 => '翻譯中';

  @override
  String get homePage4 => '正文已處理';

  @override
  String get homePage5 => '最近更新';

  @override
  String get homePage6 => '最早更新';

  @override
  String get homePage7 => '檔案名升序';

  @override
  String get homePage8 => '檔案名降序';

  @override
  String get homePage9 => '刪除專案？';

  @override
  String homePage10(String value1) {
    return '將刪除“$value1”的本地翻譯進度。下載快取不會刪除。';
  }

  @override
  String homePage11(String value1) {
    return '刪除專案失敗：$value1';
  }

  @override
  String get homePage12 => '專案管理';

  @override
  String get homePage13 => '導入專案快照';

  @override
  String get homePage14 => '搜索檔案名';

  @override
  String get homePage15 => '篩選專案';

  @override
  String get homePage16 => '排序專案';

  @override
  String get homePage17 => '無法讀取本地專案';

  @override
  String get homePage18 => '重試';

  @override
  String get homePage19 => '沒有符合條件的專案';

  @override
  String homePage20(String value1, String value2) {
    return '顯示 $value1 / $value2 個專案';
  }

  @override
  String get homePage21 => '清除搜索和篩選';

  @override
  String homePage22(String value1, String value2) {
    return '翻譯 · 已處理 $value1 / $value2';
  }

  @override
  String homePage23(String value1) {
    return '校對 · $value1';
  }

  @override
  String get homePage24 => '未導入參考譯文';

  @override
  String get homePage25 => '無可匹配條目';

  @override
  String homePage26(String value1, String value2) {
    return '校對 · $value1 / $value2';
  }

  @override
  String homePage27(String value1) {
    return '參考稿多出 $value1 條';
  }

  @override
  String get homePage28 => '專案操作';

  @override
  String get homePage29 => '分享專案快照';

  @override
  String get homePage30 => '刪除專案';

  @override
  String homePage31(String value1) {
    return '跳到待確認 · $value1 條';
  }

  @override
  String get homePage32 => '暫無已保存專案';

  @override
  String get homePage33 => '打開本地劇本，或從故事目錄下載章節。';

  @override
  String homePage34(String value1, String value2) {
    return '已翻譯 $value1 / $value2';
  }

  @override
  String get homePage35 => '打開劇本';

  @override
  String get homePage36 => '繼續編輯';

  @override
  String get homePage37 => '下載劇本';

  @override
  String get settingsPage1 => '清理下載快取？';

  @override
  String get settingsPage2 => '會刪除已下載劇本和故事目錄快取，不會刪除當前專案。';

  @override
  String get settingsPage3 => '清理';

  @override
  String get settingsPage4 => '下載和目錄快取已清理';

  @override
  String get settingsPage5 => '顯示';

  @override
  String get settingsPage6 => '界面主題';

  @override
  String get settingsPage7 => '跟隨系統';

  @override
  String get settingsPage8 => '淺色';

  @override
  String get settingsPage9 => '深色';

  @override
  String get settingsPage10 => '文字大小';

  @override
  String settingsPage11(String value1) {
    return '$value1 · 與系統字體大小疊加生效';
  }

  @override
  String get settingsPage12 => '內容與存儲';

  @override
  String get settingsPage13 => '清理已下載劇本';

  @override
  String get settingsPage14 => '同時清理故事目錄和下載任務';

  @override
  String get settingsPage15 => '當前跟隨系統設定';

  @override
  String get settingsPage16 => '當前使用淺色主題';

  @override
  String get settingsPage17 => '當前使用深色主題';

  @override
  String get settingsPage18 => '較小';

  @override
  String get settingsPage19 => '較大';

  @override
  String get settingsPage20 => '特大';

  @override
  String get settingsPage21 => '標準';

  @override
  String get dataSourceSetting1 => '故事數據源';

  @override
  String get dataSourceSetting2 => '發現、測速并按可用性切換來源';

  @override
  String get mediaCacheSetting1 => '圖片和語音快取';

  @override
  String get mediaCacheSetting2 => '按最近使用自動清理';

  @override
  String get mediaCacheSetting3 =>
      '打開劇情后會在后臺快取語音。語音下載滿 30 天自動清理，達到容量上限時優先清理最久未使用的資源。正在試聽的檔案會保留到停止播放。';

  @override
  String get mediaCacheSetting4 => '立即清理圖片和語音';

  @override
  String mediaCacheSetting5(String value1) {
    return '無法管理媒體快取：$value1';
  }

  @override
  String get mediaCacheSetting6 => '正在讀取';

  @override
  String get storageRootSetting1 => '檔案根目錄';

  @override
  String get storageRootSetting2 => '當前目錄';

  @override
  String get storageRootSetting3 => '下次啟動使用';

  @override
  String get storageRootSetting4 =>
      '重啟后切換。每個目錄獨立保存專案、下載、快取、設定和日志。原檔案不會移動，切回原目錄可繼續使用。請先完成后臺下載。';

  @override
  String get storageRootSetting5 => '選擇資料夾';

  @override
  String get storageRootSetting6 => '選擇可寫的空資料夾或已使用的根目錄';

  @override
  String get storageRootSetting7 => '使用應用內子目錄';

  @override
  String get storageRootSetting8 => '恢復預設目錄';

  @override
  String get storageRootSetting9 => '選擇檔案根目錄';

  @override
  String get storageRootSetting10 => '應用內子目錄';

  @override
  String get storageRootSetting11 => '資料夾名稱';

  @override
  String get storageRootSetting12 => '使用';

  @override
  String get storageRootSetting13 => '目錄設定已保存，重啟應用后生效';

  @override
  String storageRootSetting14(String value1) {
    return '無法更改目錄：$value1';
  }

  @override
  String storageRootSetting15(String value1) {
    return '重啟后使用 $value1';
  }

  @override
  String get editorLineCard1 => '插入特殊字元';

  @override
  String get editorLineCard2 => '轉換本條譯文中的所有括號和引號';

  @override
  String editorLineCard3(String value1) {
    return '轉換為$value1';
  }

  @override
  String get editorLineCard4 => '事件操作';

  @override
  String editorLineCard5(String value1) {
    return '第 $value1 個事件';
  }

  @override
  String get editorLineCard6 => '轉換括號和引號';

  @override
  String get editorLineCard7 => '查看上下文';

  @override
  String get editorLineCard8 => '移動到上一事件';

  @override
  String get editorLineCard9 => '移動到下一事件';

  @override
  String get editorLineCard10 => '在下方新增對話';

  @override
  String get editorLineCard11 => '與下一事件合并';

  @override
  String get editorLineCard12 => '刪除此事件';

  @override
  String get editorLineCard13 => '新增事件';

  @override
  String get editorLineCard14 => '地點橫幅';

  @override
  String get editorLineCard15 => '地點角標';

  @override
  String get editorLineCard16 => '順序不一致';

  @override
  String get editorLineCard17 => '與參考有差異';

  @override
  String get editorLineCard18 => '參考角色名不同';

  @override
  String get editorLineCard19 => '結束對話框';

  @override
  String get editorLineCard20 => '震動';

  @override
  String editorLineCard21(String value1) {
    return '疑似閃回 · $value1';
  }

  @override
  String get editorLineCard22 => '閃回來源';

  @override
  String get editorLineCard23 => '語音 ID';

  @override
  String get editorLineCard24 => '原文';

  @override
  String get editorLineCard25 => '參考譯文';

  @override
  String get editorLineCard26 => '采用正文';

  @override
  String get editorLineCard27 => '采用譯名';

  @override
  String get editorLineCard28 => '載入時譯文';

  @override
  String get editorLineCard29 => '說話人譯名';

  @override
  String get editorLineCard30 => '場景譯文';

  @override
  String editorLineCard31(String value1) {
    return '無法增加換行，最多 $value1 行';
  }

  @override
  String editorLineCard32(String value1, String value2) {
    return '最長行加權長度 $value1 · 字元數 $value2';
  }

  @override
  String get voicePreview1 => '快取中';

  @override
  String get voicePreview2 => '等待 Wi-Fi';

  @override
  String get voicePreview3 => '已快取';

  @override
  String get voicePreview4 => '快取未完成';

  @override
  String get voicePreview5 => '劇情語音快取';

  @override
  String get voicePreview6 => '暫停預快取';

  @override
  String get voicePreview7 => '重新檢查并快取';

  @override
  String get voicePreview8 => '僅在 Wi-Fi 下自動快取';

  @override
  String get voicePreview9 => '手動試聽仍可使用當前網路';

  @override
  String get voicePreview10 => '無法保存語音快取設定';

  @override
  String voicePreview11(String value1) {
    return '語音 · $value1';
  }

  @override
  String get voicePreview12 => '取消載入語音';

  @override
  String get voicePreview13 => '暫停語音';

  @override
  String get voicePreview14 => '繼續語音';

  @override
  String get voicePreview15 => '重試語音';

  @override
  String get voicePreview16 => '播放語音';

  @override
  String get voicePreview17 => '正在載入原聲';

  @override
  String get voicePreview18 => '播放原聲';

  @override
  String get voicePreview19 => '原聲已暫停';

  @override
  String get voicePreview20 => '原聲播放失敗';

  @override
  String get voicePreview21 => '暫停原聲';

  @override
  String get voicePreview22 => '繼續原聲';

  @override
  String get voicePreview23 => '查看播放錯誤';

  @override
  String get voicePreview24 => '播放失敗';

  @override
  String get voicePreview25 => '關閉播放器';

  @override
  String get voicePreview26 => '語音播放進度';

  @override
  String get areaDialogueFilters1 => '地點';

  @override
  String get areaDialogueFilters2 => '全部地點';

  @override
  String get areaDialogueFilters3 => '篩選方式';

  @override
  String get areaDialogueFilters4 => '篩選條件';

  @override
  String get areaDialogueFilters5 => '編號范圍';

  @override
  String areaDialogueFilters6(String value1, String value2) {
    return '$value1 至 $value2';
  }

  @override
  String get areaDialogueFilters7 => '不限';

  @override
  String get areaDialogueFilters8 => '編號類型';

  @override
  String get areaDialogueFilters9 => '起始編號';

  @override
  String get areaDialogueFilters10 => '結束編號';

  @override
  String get areaDialogueFilters11 => '清除范圍';

  @override
  String get cardArtworkPreview1 => '特訓后';

  @override
  String get cardArtworkPreview2 => '特訓前';

  @override
  String get cardArtworkPreview3 => '卡圖載入失敗，重試';

  @override
  String get cardArtworkPreview4 => '保存卡圖';

  @override
  String get cardArtworkPreview5 => '已保存';

  @override
  String get cardArtworkPreview6 => '分享卡圖';

  @override
  String get catalogTabs1 => '主線';

  @override
  String get catalogTabs2 => '活動';

  @override
  String get catalogTabs3 => '特殊';

  @override
  String get catalogTabs4 => '地圖';

  @override
  String get catalogTabs5 => '語音';

  @override
  String chapterChecklist1(String value1) {
    return '第 $value1 章';
  }

  @override
  String chapterChecklist2(String value1, String value2, String value3) {
    return '$value1  $value2/$value3';
  }

  @override
  String get chapterChecklist3 => '對話';

  @override
  String get chapterChecklist4 => '章節';

  @override
  String get chapterChecklist5 => '切換為年份升序';

  @override
  String get chapterChecklist6 => '切換為年份降序';

  @override
  String get chapterChecklist7 => '取消全選';

  @override
  String get chapterChecklist8 => '全選';

  @override
  String get chapterChecklist9 => '暫無章節';

  @override
  String get chapterChecklist10 => '對話資訊';

  @override
  String get chapterChecklist11 => '章節資訊';

  @override
  String get characterStoryFilters1 => '生日';

  @override
  String characterStoryFilters2(String value1) {
    return '$value1 星';
  }

  @override
  String get characterStoryPickerRow1 => '卡片劇情';

  @override
  String specialStoryPickerRow1(String value1) {
    return '開始  $value1';
  }

  @override
  String storyCardTitle1(String value1) {
    return '結束  $value1';
  }

  @override
  String get storyCardTitle2 => '未提供';

  @override
  String storyCardTitle3(String value1) {
    return '活動序號 $value1';
  }

  @override
  String storyCardTitle4(String value1) {
    return '$value1 個章節';
  }

  @override
  String get languageSetting => '語言';

  @override
  String get languageSettingHint => '切換應用程式顯示語言';
}
