# 简体中文界面文本清单

以下是源码中含中文的候选文本与位置，涵盖界面、提示、错误和平台入口。清单也包含少量注释、专名和匹配规则，迁移时应保留用于数据匹配的原值。文件格式标记、剧本原文、文件名和外部目录数据不属于界面翻译资源。

下方是迁移前的盘点记录。简体中文源文案在 `lib/l10n/app_zh.arb`，英语和繁体中文资源分别在 `app_en.arb` 和 `app_zh_Hant.arb`。应用当前固定使用简体中文，部分常量标签及 Android 原生提示仍由简体中文资源生成。修改 ARB 时需同步各语言的消息键和占位符，然后运行 `flutter gen-l10n`、`python tooling/generate_ui_text.py` 和 `dart format lib test`。

重新扫描可运行下方命令。生成文件与 ARB 本身无需扫描。

~~~sh
rg -n '[\p{Han}]' lib android/app/src/main ios/Runner -g '*.dart' -g '*.kt' -g '*.swift' -g '*.xml' -g '*.plist' -g '!app_localizations*.dart'
~~~

~~~text
lib\main.dart:46:                    '无法初始化应用数据目录，请检查设备存储空间和目录权限后重启。\n$error',
lib\models\area_dialogue.dart:41:          '每月对话 · 20${monthly.substring(0, 2)}-${monthly.substring(2)}',
lib\models\area_dialogue.dart:46:    if (april != null) return ('aprilfool:$april', '愚人节 · $april');
lib\models\area_dialogue.dart:49:      return ('anniversary:$anniversary', '$anniversary 周年对话');
lib\models\area_dialogue.dart:51:    if (action['actionSetType'] == 'limited') return ('limited', '其他限定对话');
lib\models\area_dialogue.dart:52:    return ('other', '其他更新／未归类');
lib\models\area_dialogue.dart:85:          label: '第 ${index + 1} 期 · ${names[id]}（ID $id）',
lib\models\area_dialogue.dart:162:            ? ('initial', '初始对话（推断）')
lib\models\area_dialogue.dart:173:  type('对话类型'),
lib\models\area_dialogue.dart:174:  batch('更新批次'),
lib\models\area_dialogue.dart:175:  release('解锁活动'),
lib\models\area_dialogue.dart:176:  addition('追加活动（推断）'),
lib\models\area_dialogue.dart:177:  archive('归档日期');
lib\models\area_dialogue.dart:188:          'normal' => '普通',
lib\models\area_dialogue.dart:189:          'limited' => '限定',
lib\models\area_dialogue.dart:190:          '' => '未分类',
lib\models\area_dialogue.dart:191:          final type => '其他（$type）',
lib\models\area_dialogue.dart:195:      release => _activity(dialogue.releaseActivity, '无活动关联／未归类'),
lib\models\area_dialogue.dart:196:      addition => _activity(dialogue.additionActivity, '初始／特殊批次／未归类'),
lib\models\area_dialogue.dart:198:        final int year => ('$year', '$year 年'),
lib\models\area_dialogue.dart:199:        null => ('unknown', '年份未知'),
lib\models\area_dialogue.dart:220:      archiveDay(value)?.toIso8601String().substring(0, 10) ?? '未设置归档日期';
lib\models\area_dialogue_range.dart:34:          ? '请输入正整数 TalkId，可加 S 前缀'
lib\models\area_dialogue_range.dart:35:          : '请输入正整数 ID';
lib\models\area_dialogue_range.dart:38:      if (first.special != last.special) return 'TalkId 范围两端须同为普通或特殊编号';
lib\models\area_dialogue_range.dart:39:      if (first.number > last.number) return '起始编号不能大于结束编号';
lib\services\background_download.dart:20:        '正在下载：{displayName} · {progress}',
lib\services\background_download.dart:22:      complete: const bd.TaskNotification('Sekai Text', '已完成：{displayName}'),
lib\services\background_download.dart:23:      error: const bd.TaskNotification('Sekai Text', '下载失败：{displayName}'),
lib\services\background_download.dart:24:      paused: const bd.TaskNotification('Sekai Text', '已暂停：{displayName}'),
lib\services\background_download.dart:25:      canceled: const bd.TaskNotification('Sekai Text', '已取消：{displayName}'),
lib\services\background_download.dart:149:        '后台下载失败${update.exception == null ? '' : '：${update.exception}'}',
lib\services\background_download.dart:181:        throw HttpException('后台下载任务不存在');
lib\services\background_download.dart:190:            '后台下载失败${record.exception == null ? '' : '：${record.exception}'}',
lib\app\app_shell.dart:128:            title: const Text('当前项目保存失败'),
lib\app\app_shell.dart:129:            content: const Text('当前译文仍在编辑器中。可以重试保存，或导出项目快照备份。'),
lib\app\app_shell.dart:133:                child: const Text('留在当前项目'),
lib\app\app_shell.dart:137:                child: const Text('导出快照'),
lib\app\app_shell.dart:141:                child: const Text('重试保存'),
lib\app\app_shell.dart:165:      if (script.lines.isEmpty) throw const FormatException('文件没有可编辑的剧本事件');
lib\app\app_shell.dart:172:            .showSnackBar(SnackBar(content: Text('打开剧本失败：$error')));
lib\app\app_shell.dart:205:            SnackBar(content: Text('已从系统文件打开 ${script.lines.length} 个剧本事件')),
lib\app\app_shell.dart:217:            .showSnackBar(SnackBar(content: Text('打开系统文件失败：$error')));
lib\app\app_shell.dart:225:        SnackBar(content: Text('已收到 ${picked.name}，请先打开剧本再加载翻译文件')),
lib\app\app_shell.dart:241:            .showSnackBar(SnackBar(content: Text('加载系统翻译文件失败：$error')));
lib\app\app_shell.dart:250:        title: Text('打开翻译文件：$fileName'),
lib\app\app_shell.dart:251:        content: const Text('请选择这个系统文件在当前剧本中的用途。'),
lib\app\app_shell.dart:255:            child: const Text('取消'),
lib\app\app_shell.dart:259:            child: const Text('加载为译文'),
lib\app\app_shell.dart:263:            child: const Text('加载为校对文件'),
lib\app\app_shell.dart:278:            .showSnackBar(const SnackBar(content: Text('请先打开剧本，再加载译文或校对文件')));
lib\app\app_shell.dart:293:            .showSnackBar(SnackBar(content: Text('加载下载翻译文件失败：$error')));
lib\app\app_shell.dart:321:          title: Text(reference ? '替换校对参考？' : '替换当前译文？'),
lib\app\app_shell.dart:323:            reference ? '当前校对参考将被“$fileName”替换。' : '当前译文将被“$fileName”替换。',
lib\app\app_shell.dart:328:              child: const Text('取消'),
lib\app\app_shell.dart:332:              child: const Text('继续'),
lib\app\app_shell.dart:490:      if (decoded is! Map) throw const FormatException('项目文件顶层必须是对象');
lib\app\app_shell.dart:493:        throw const FormatException('项目文件不是 Sekai Text 项目快照');
lib\app\app_shell.dart:500:            .showSnackBar(SnackBar(content: Text('项目导入失败：$error')));
lib\app\app_shell.dart:513:          title: const Text('覆盖本地项目？'),
lib\app\app_shell.dart:514:          content: Text('本地已有“${project.name}”的项目快照。继续导入会覆盖本地译文、校对状态和滚动位置。'),
lib\app\app_shell.dart:518:              child: const Text('取消'),
lib\app\app_shell.dart:522:              child: const Text('覆盖'),
lib\app\app_shell.dart:534:        throw const FileSystemException('无法写入导入的项目');
lib\app\app_shell.dart:549:        .showSnackBar(SnackBar(content: Text('已导入项目：${project.name}')));
lib\app\app_shell.dart:560:          SnackBar(content: Text(path == null ? '已取消导出' : '项目已导出')),
lib\app\app_shell.dart:566:            .showSnackBar(SnackBar(content: Text('项目导出失败：$error')));
lib\app\app_shell.dart:589:            .showSnackBar(const SnackBar(content: Text('已打开项目快照分享面板')));
lib\app\app_shell.dart:594:            .showSnackBar(SnackBar(content: Text('项目分享失败：$error')));
lib\services\catalog.dart:67:    throw lastError ?? const FormatException('没有可用的故事数据源');
lib\services\catalog.dart:102:        throw FormatException('${entry.key} 不是 JSON 数组');
lib\services\catalog.dart:242:        throw const FormatException('服务器返回的目录不是有效 JSON');
lib\services\catalog.dart:251:      throw Exception('无法加载 $name：$error');
lib\models\characters.dart:35:    'school_refusal' => '25时，在Nightcord。',
lib\services\characters.dart:13:    throw lastError ?? const FormatException('没有可用的角色数据源');
lib\services\characters.dart:35:      throw const FormatException('角色目录不是 JSON 数组');
lib\models\flashback.dart:44:        '卡面剧情',
lib\models\flashback.dart:45:      _ when value.startsWith('ev_') => '活动剧情',
lib\models\flashback.dart:46:      _ when value.startsWith('op_') => '主线序章',
lib\models\flashback.dart:47:      _ when value.startsWith('ms_') || value.startsWith('unit_') => '主线剧情',
lib\models\flashback.dart:48:      _ => '未知剧情',
lib\models\flashback.dart:187:  final title = '第 ${origin.number} 期 · ${origin.title}';
lib\models\flashback.dart:191:      ? '$title · 第 $episode 话'
lib\models\project_snapshot.dart:20:  hidden('关闭', ''),
lib\models\project_snapshot.dart:198:    final name = '${json['name'] ?? '未命名项目'}';
lib\models\project_snapshot.dart:300:    return name.isEmpty ? '未命名项目' : name;
lib\services\download_tasks.dart:199:        task.error = '系统未接受后台下载任务';
lib\models\script_document.dart:49:      return '剧本缺少有效的 ScenarioId';
lib\models\script_document.dart:56:      return '当前事件与原剧本不一致，请恢复原剧本事件或使用旧 TXT';
lib\models\script_document.dart:203:      .replaceAll('欸', '诶');
lib\models\script_document.dart:261:      throw const FormatException('剧本 JSON 顶层必须是对象');
lib\models\script_document.dart:311:            speaker: speaker.isEmpty ? '未知角色' : speaker,
lib\models\script_document.dart:343:              speaker: '场景',
lib\features\settings\settings_page.dart:28:        title: const Text('清理下载缓存？'),
lib\features\settings\settings_page.dart:29:        content: const Text('会删除已下载剧本和故事目录缓存，不会删除当前项目。'),
lib\features\settings\settings_page.dart:33:            child: const Text('取消'),
lib\features\settings\settings_page.dart:37:            child: const Text('清理'),
lib\features\settings\settings_page.dart:47:          .showSnackBar(const SnackBar(content: Text('下载和目录缓存已清理')));
lib\features\settings\settings_page.dart:55:      Text('设置', style: Theme.of(context).textTheme.headlineMedium),
lib\features\settings\settings_page.dart:57:      Text('显示', style: Theme.of(context).textTheme.titleMedium),
lib\features\settings\settings_page.dart:64:              title: const Text('界面主题'),
lib\features\settings\settings_page.dart:72:                      child: Text('跟随系统'),
lib\features\settings\settings_page.dart:74:                    DropdownMenuItem(value: ThemeMode.light, child: Text('浅色')),
lib\features\settings\settings_page.dart:75:                    DropdownMenuItem(value: ThemeMode.dark, child: Text('深色')),
lib\features\settings\settings_page.dart:86:              title: const Text('文字大小'),
lib\features\settings\settings_page.dart:87:              subtitle: Text('${_textScaleLabel(textScale)} · 与系统字体大小叠加生效'),
lib\features\settings\settings_page.dart:108:      Text('内容与存储', style: Theme.of(context).textTheme.titleMedium),
lib\features\settings\settings_page.dart:123:              title: const Text('清理已下载剧本'),
lib\features\settings\settings_page.dart:124:              subtitle: const Text('同时清理故事目录和下载任务'),
lib\features\settings\settings_page.dart:134:    ThemeMode.system => '当前跟随系统设置',
lib\features\settings\settings_page.dart:135:    ThemeMode.light => '当前使用浅色主题',
lib\features\settings\settings_page.dart:136:    ThemeMode.dark => '当前使用深色主题',
lib\features\settings\settings_page.dart:145:  0.85 => '较小',
lib\features\settings\settings_page.dart:146:  1.15 => '较大',
lib\features\settings\settings_page.dart:147:  1.3 => '特大',
lib\features\settings\settings_page.dart:148:  _ => '标准',
lib\models\story_catalog.dart:10:    r'^([^-]+-.+?-(?:(?:第\d+章)?第\d+话|对话\d+|语音\d+|前篇|后篇))-(.+\.json)$',
lib\models\story_catalog.dart:26:  String get category => label.isEmpty ? '其他' : label.split('-').first;
lib\models\story_catalog.dart:35:        '第01话' || '第1话' => '前篇',
lib\models\story_catalog.dart:36:        '第02话' || '第2话' => '后篇',
lib\models\story_catalog.dart:41:      RegExp(r'第0+(\d+)话'),
lib\models\story_catalog.dart:42:      (m) => '第${m[1]}话',
lib\models\story_catalog.dart:136:      r'|活动\s*ID\s*'
lib\models\story_catalog.dart:150:      if (id != null && id > 0 && id != number) '活动 ID $id',
lib\models\story_catalog.dart:306:          _unitNames['${unit['unit']}'] ?? '${unit['unit'] ?? '未知组合'}';
lib\models\story_catalog.dart:327:              episode: '第${chapterIndex + 1}章${_episodeLabel(episodeNumber)}',
lib\models\story_catalog.dart:377:      final eventTitle = eventName.isEmpty ? '活动 ${entry.key}' : eventName;
lib\models\story_catalog.dart:571:                .map((id) => _characterNames[id] ?? '角色$id')
lib\models\story_catalog.dart:583:      final areaLabel = areaNames[areaId] ?? '地图 $areaId';
lib\models\story_catalog.dart:595:            episode: '对话$actionId',
lib\models\story_catalog.dart:662:          episode: '语音$rowId',
lib\models\story_catalog.dart:803:      'spring': '春季语音',
lib\models\story_catalog.dart:804:      'summer': '夏季语音',
lib\models\story_catalog.dart:805:      'autumn': '秋季语音',
lib\models\story_catalog.dart:806:      'winter': '冬季语音',
lib\models\story_catalog.dart:817:      'newyear': '新年语音',
lib\models\story_catalog.dart:818:      'setsubun': '节分语音',
lib\models\story_catalog.dart:819:      'valentine': '情人节语音',
lib\models\story_catalog.dart:820:      'hinamatsuri': '女儿节语音',
lib\models\story_catalog.dart:821:      'whiteday': '白情语音',
lib\models\story_catalog.dart:822:      'aprilfool': '愚人节语音',
lib\models\story_catalog.dart:823:      'tanabata': '七夕语音',
lib\models\story_catalog.dart:824:      'halloween': '万圣节语音',
lib\models\story_catalog.dart:825:      'christmas': '圣诞节语音',
lib\models\story_catalog.dart:826:      'endofyear': '年末语音',
lib\models\story_catalog.dart:838:      final title = lower.contains('birthday') ? '生日语音' : '纪念日语音';
lib\models\story_catalog.dart:849:      title: year > 0 ? '系统语音$suffix' : '系统语音',
lib\models\story_catalog.dart:860:      'rarity_birthday' => '生日卡',
lib\models\story_catalog.dart:876:    return episodeNo > 0 ? '第 $episodeNo 话 · $title' : title;
lib\models\story_catalog.dart:927:    return '第${(value > 0 ? value : fallback).toString().padLeft(2, '0')}话';
lib\models\story_catalog.dart:992:      _characterDisplayNames[_canonicalCharacterId(id)] ?? '角色$id';
lib\models\story_catalog.dart:999:    'school_refusal': '25时、ナイトコードで。',
lib\models\story_catalog.dart:1033:    1: '星乃一歌',
lib\models\story_catalog.dart:1034:    2: '天马咲希',
lib\models\story_catalog.dart:1035:    3: '望月穗波',
lib\models\story_catalog.dart:1036:    4: '日野森志步',
lib\models\story_catalog.dart:1037:    5: '花里实乃理',
lib\models\story_catalog.dart:1038:    6: '桐谷遥',
lib\models\story_catalog.dart:1039:    7: '桃井爱莉',
lib\models\story_catalog.dart:1040:    8: '日野森雫',
lib\models\story_catalog.dart:1041:    9: '小豆泽心羽',
lib\models\story_catalog.dart:1042:    10: '白石杏',
lib\models\story_catalog.dart:1043:    11: '东云彰人',
lib\models\story_catalog.dart:1044:    12: '青柳冬弥',
lib\models\story_catalog.dart:1045:    13: '天马司',
lib\models\story_catalog.dart:1046:    14: '凤笑梦',
lib\models\story_catalog.dart:1047:    15: '草薙宁宁',
lib\models\story_catalog.dart:1048:    16: '神代类',
lib\models\story_catalog.dart:1049:    17: '宵崎奏',
lib\models\story_catalog.dart:1050:    18: '朝比奈真冬',
lib\models\story_catalog.dart:1051:    19: '东云绘名',
lib\models\story_catalog.dart:1052:    20: '晓山瑞希',
lib\models\story_catalog.dart:1053:    21: '初音未来',
lib\models\story_catalog.dart:1054:    22: '镜音铃',
lib\models\story_catalog.dart:1055:    23: '镜音连',
lib\models\story_catalog.dart:1056:    24: '巡音流歌',
lib\services\file_service.dart:40:  String toString() => '下载已取消';
lib\services\file_service.dart:49:      throw const FormatException('只支持 HTTP/HTTPS 下载地址');
lib\services\file_service.dart:52:      throw const FormatException('iOS 仅支持 HTTPS 下载地址');
lib\services\file_service.dart:98:      throw const FormatException('无效的卡图资源包名');
lib\services\file_service.dart:118:      _ => throw const FormatException('不支持的卡图格式'),
lib\services\file_service.dart:149:        return '卡图已保存，无法打开分享菜单：$error';
lib\services\file_service.dart:152:    return saved == null ? null : '已保存到 artwork/$bundle/$name';
lib\services\file_service.dart:158:    String dialogTitle = '导出翻译文件',
lib\services\file_service.dart:164:    String dialogTitle = '导出项目快照',
lib\services\file_service.dart:201:      text: 'Sekai Text 翻译文件：$fileName',
lib\services\file_service.dart:219:      text: 'Sekai Text 项目快照：$fileName',
lib\services\file_service.dart:237:    if (!await folder.exists()) throw const FileSystemException('下载目录不存在');
lib\services\file_service.dart:247:    if (result.exitCode != 0) throw const FileSystemException('无法打开下载目录');
lib\services\file_service.dart:418:        throw HttpException('服务器返回 HTTP ${response.statusCode}');
lib\services\file_service.dart:490:        throw HttpException('服务器返回 HTTP ${response.statusCode}');
lib\services\file_service.dart:496:        throw const FormatException('资源超过大小限制');
lib\services\file_service.dart:503:          throw const FormatException('资源超过大小限制');
lib\services\file_service.dart:580:      throw const FileSystemException('下载文件路径不在应用下载目录内');
lib\models\story_line.dart:6:  untranslated('未译'),
lib\models\story_line.dart:7:  intentionallyEmpty('有意留空'),
lib\models\story_line.dart:8:  original('沿用原文'),
lib\models\story_line.dart:9:  translated('已译');
lib\models\story_line.dart:124:          (speaker == '未知角色' &&
lib\models\story_line.dart:128:    StoryLineKind.dialogue => isNarration ? '旁白' : speaker,
lib\models\story_line.dart:129:    StoryLineKind.scene => '场景',
lib\features\download\catalog_filters.dart:47:      decoration: InputDecoration(labelText: characterPage ? '角色名' : '角色'),
lib\features\download\catalog_filters.dart:49:        const DropdownMenuItem(value: 0, child: Text('全部角色')),
lib\features\download\catalog_filters.dart:66:      decoration: const InputDecoration(labelText: '稀有度'),
lib\features\download\catalog_filters.dart:68:        const DropdownMenuItem(value: '', child: Text('全部稀有度')),
lib\features\download\catalog_filters.dart:92:                child: const Text('清除筛选'),
lib\features\download\catalog_filters.dart:103:          Text('目录筛选', style: Theme.of(context).textTheme.titleSmall),
lib\features\download\catalog_filters.dart:117:                    decoration: const InputDecoration(labelText: '活动类型'),
lib\features\download\catalog_filters.dart:121:                        child: Text('全部活动类型'),
lib\features\download\catalog_filters.dart:150:                  label: const Text('清除筛选'),
lib\features\projects\home_page.dart:40:  all('全部项目'),
lib\features\projects\home_page.dart:41:  untouched('未开始'),
lib\features\projects\home_page.dart:42:  inProgress('翻译中'),
lib\features\projects\home_page.dart:43:  complete('正文已处理');
lib\features\projects\home_page.dart:50:  recent('最近更新'),
lib\features\projects\home_page.dart:51:  oldest('最早更新'),
lib\features\projects\home_page.dart:52:  name('文件名升序'),
lib\features\projects\home_page.dart:53:  nameDescending('文件名降序');
lib\features\projects\home_page.dart:161:        title: const Text('删除项目？'),
lib\features\projects\home_page.dart:162:        content: Text('将删除“${entry.fileName}”的本地翻译进度。下载缓存不会删除。'),
lib\features\projects\home_page.dart:166:            child: const Text('取消'),
lib\features\projects\home_page.dart:170:            child: const Text('删除'),
lib\features\projects\home_page.dart:181:            .showSnackBar(SnackBar(content: Text('删除项目失败：$error')));
lib\features\projects\home_page.dart:223:                          '项目管理',
lib\features\projects\home_page.dart:229:                          label: const Text('导入项目快照'),
lib\features\projects\home_page.dart:239:                        labelText: '搜索文件名',
lib\features\projects\home_page.dart:244:                                tooltip: '清除搜索',
lib\features\projects\home_page.dart:255:                          tooltip: '筛选项目',
lib\features\projects\home_page.dart:272:                          tooltip: '排序项目',
lib\features\projects\home_page.dart:290:                    const Text('无法读取本地项目'),
lib\features\projects\home_page.dart:296:                        child: const Text('重试'),
lib\features\projects\home_page.dart:302:                          ? '没有符合条件的项目'
lib\features\projects\home_page.dart:303:                          : '显示 ${visible.length} / ${projects.length} 个项目',
lib\features\projects\home_page.dart:319:                        label: const Text('清除搜索和筛选'),
lib\features\projects\home_page.dart:358:                Text('翻译 · 已处理 ${entry.processed} / ${entry.total}'),
lib\features\projects\home_page.dart:361:                      ? '校对 · ${project.script.referenceExtras.isEmpty ? '未导入参考译文' : '无可匹配条目'}'
lib\features\projects\home_page.dart:362:                      : '校对 · ${entry.reviewTotal - entry.pendingReview} / ${entry.reviewTotal}',
lib\features\projects\home_page.dart:365:                  Text('参考稿多出 ${project.script.referenceExtras.length} 条'),
lib\features\projects\home_page.dart:374:              tooltip: '项目操作',
lib\features\projects\home_page.dart:386:                PopupMenuItem(value: 'export', child: Text('导出项目快照')),
lib\features\projects\home_page.dart:387:                PopupMenuItem(value: 'share', child: Text('分享项目快照')),
lib\features\projects\home_page.dart:388:                PopupMenuItem(value: 'delete', child: Text('删除项目')),
lib\features\projects\home_page.dart:401:                label: Text('跳到待确认 · ${entry.pendingReview} 条'),
lib\features\projects\home_page.dart:463:              script?.name ?? '翻译编辑',
lib\features\projects\home_page.dart:470:                empty ? '暂无已保存项目' : '打开本地剧本，或从故事目录下载章节。',
lib\features\projects\home_page.dart:475:                '已翻译 $translated / $count',
lib\features\projects\home_page.dart:497:                  child: Text(script == null ? '打开剧本' : '继续编辑'),
lib\features\projects\home_page.dart:506:                  label: const Text('下载剧本'),
lib\features\projects\home_page.dart:513:                    label: const Text('导入项目快照'),
lib\models\story_source.dart:7:    StoryCategory.main => '主线剧情',
lib\models\story_source.dart:8:    StoryCategory.event => '活动剧情',
lib\models\story_source.dart:9:    StoryCategory.special => '特殊剧情',
lib\models\story_source.dart:10:    StoryCategory.character => '角色剧情',
lib\models\story_source.dart:11:    StoryCategory.area => '地图对话',
lib\models\story_source.dart:12:    StoryCategory.greet => '主界面语音',
lib\models\story_source.dart:52:  static const automatic = '自动';
lib\features\download\catalog_selection.dart:33:            title: '地图对话',
lib\features\download\catalog_selection.dart:157:    'marathon' => '马拉松活动',
lib\features\download\catalog_selection.dart:158:    'cheerful_carnival' => '欢乐嘉年华',
lib\features\download\catalog_view.dart:50:                  catalog == null ? '目录暂不可用' : '目录刷新失败',
lib\features\download\catalog_view.dart:54:                Text(catalog == null ? '检查连接后可以重新载入。' : '仍可浏览上次加载的目录。'),
lib\features\download\catalog_view.dart:62:                      label: const Text('重新载入'),
lib\features\download\catalog_view.dart:68:                          title: const Text('目录加载详情'),
lib\features\download\catalog_view.dart:74:                              child: const Text('关闭'),
lib\features\download\catalog_view.dart:79:                      child: const Text('查看详情'),
lib\features\download\catalog_view.dart:121:                      hintText: '搜索故事或章节',
lib\features\download\catalog_view.dart:132:                              tooltip: '清除搜索',
lib\features\download\catalog_view.dart:148:                    tooltip: _filtersExpanded ? '收起筛选' : '目录筛选',
lib\features\download\catalog_view.dart:171:              label: Text('全部加入下载列表（${chapters.length}）'),
lib\features\download\catalog_view.dart:175:            ListTile(title: Text(isArea ? '没有匹配的地图对话' : '没有匹配的故事'))
lib\features\download\catalog_view.dart:191:                          label: '预览故事图片',
lib\features\download\catalog_view.dart:249:                                      label: '放大活动横幅',
lib\features\download\catalog_view.dart:264:                                  message: '选择故事',
lib\features\download\catalog_previews.dart:11:      if (chapter.scenarioId.isNotEmpty) '场景 ${chapter.scenarioId}',
lib\features\download\catalog_previews.dart:12:      if (chapter.assetName.isNotEmpty) '资源包 ${chapter.assetName}',
lib\features\download\catalog_previews.dart:14:        if (dialogue.talkId case final id?) '对话编号 $id',
lib\features\download\catalog_previews.dart:19:          '解锁：${activity.label}',
lib\features\download\catalog_previews.dart:21:          '追加（推断）：${activity.label}',
lib\features\download\catalog_previews.dart:23:          '归档：${AreaDialogueFilter.archiveDate(chapter.archivePublishedAt)}',
lib\features\download\catalog_previews.dart:25:      if (chapter.scriptId.isNotEmpty) '脚本 ${chapter.scriptId}',
lib\features\download\catalog_previews.dart:26:      if (chapter.isNextGrade) '后续年级',
lib\features\download\catalog_previews.dart:27:      if (chapter.releaseConditionId > 0) '解锁条件 ${chapter.releaseConditionId}',
lib\features\download\catalog_previews.dart:28:      if (chapter.voiceId.isNotEmpty) '语音 ${chapter.voiceId}',
lib\features\download\catalog_previews.dart:67:              fallback: const Center(child: Text('暂未载入图片')),
lib\features\download\catalog_previews.dart:125:          ? (group == -1 ? '年份未知' : '$group 年')
lib\features\download\catalog_previews.dart:179:                                  StoryCategory.event => '搜索活动',
lib\features\download\catalog_previews.dart:180:                                  StoryCategory.special => '搜索特殊剧情',
lib\features\download\catalog_previews.dart:181:                                  _ => '搜索故事',
lib\features\download\catalog_previews.dart:193:                                ? '从高到低，切换为从低到高'
lib\features\download\catalog_previews.dart:194:                                : '从低到高，切换为从高到低',
lib\features\download\catalog_previews.dart:225:                          0: '全部',
lib\features\download\catalog_previews.dart:235:                        ? const Center(child: Text('没有匹配的项目'))
lib\models\translation_document.dart:33:    final kind = asReference ? '校对参考' : '译文';
lib\models\translation_document.dart:35:      '匹配 $matchedCount',
lib\models\translation_document.dart:36:      if (typeMismatchCount > 0) '类型不一致 $typeMismatchCount',
lib\models\translation_document.dart:37:      if (missingCount > 0) '缺失 $missingCount',
lib\models\translation_document.dart:38:      if (extraCount > 0) '多出 $extraCount',
lib\models\translation_document.dart:40:    return '已加载$kind：原稿 $sourceCount 行，文件 $importedCount 行（${details.join('，')}）';
lib\models\translation_document.dart:105:          throw FormatException('TXT v2 第 ${i + 1} 行：$message');
lib\models\translation_document.dart:110:          if (raw.trim().isNotEmpty) fail('正文前缺少条目标记');
lib\models\translation_document.dart:124:        if (tag != '@version:2') fail('第一条有效行必须是 @version:2');
lib\models\translation_document.dart:129:        if (scenario) fail('@scenario 重复或位置不合法');
lib\models\translation_document.dart:131:          fail('剧本标识不匹配，当前剧本为 ${script.scenarioId}');
lib\models\translation_document.dart:136:      if (!scenario) fail('缺少 @scenario');
lib\models\translation_document.dart:138:      if (match == null) fail('未知标签或条目标记格式错误');
lib\models\translation_document.dart:145:        fail('条目编号或说话人格式错误');
lib\models\translation_document.dart:149:      if (entries.containsKey(key)) fail('重复条目 @$key');
lib\models\translation_document.dart:150:      if (!source.containsKey(key)) fail('条目 @$key 的类型或编号与原剧本不匹配');
lib\models\translation_document.dart:154:    if (!scenario) throw const FormatException('TXT v2 缺少版本或剧本标识');
lib\models\translation_document.dart:158:    if (missing != null) throw FormatException('TXT v2 缺少条目 @$missing');
lib\models\translation_document.dart:206:        throw FormatException('对话 $number 的说话人包含换行');
lib\models\translation_document.dart:234:          : '场景';
lib\models\translation_document.dart:293:          ? importedLine.speaker != '场景'
lib\models\translation_document.dart:294:          : importedLine.speaker == '场景';
lib\features\settings\widgets\storage_root_setting.dart:26:      title: '文件根目录',
lib\features\settings\widgets\storage_root_setting.dart:29:        const Text('当前目录'),
lib\features\settings\widgets\storage_root_setting.dart:33:          const Text('下次启动使用'),
lib\features\settings\widgets\storage_root_setting.dart:37:        const Text('重启后切换。每个目录独立保存项目、下载、缓存、设置和日志。原文件不会移动，切回原目录可继续使用。请先完成后台下载。'),
lib\features\settings\widgets\storage_root_setting.dart:42:            title: const Text('选择文件夹'),
lib\features\settings\widgets\storage_root_setting.dart:43:            subtitle: const Text('选择可写的空文件夹或已使用的根目录'),
lib\features\settings\widgets\storage_root_setting.dart:51:              title: const Text('使用应用内子目录'),
lib\features\settings\widgets\storage_root_setting.dart:58:            title: const Text('恢复默认目录'),
lib\features\settings\widgets\storage_root_setting.dart:71:            dialogTitle: '选择文件根目录',
lib\features\settings\widgets\storage_root_setting.dart:81:              title: const Text('应用内子目录'),
lib\features\settings\widgets\storage_root_setting.dart:86:                  labelText: '文件夹名称',
lib\features\settings\widgets\storage_root_setting.dart:94:                  child: const Text('取消'),
lib\features\settings\widgets\storage_root_setting.dart:98:                  child: const Text('使用'),
lib\features\settings\widgets\storage_root_setting.dart:110:            .showSnackBar(const SnackBar(content: Text('目录设置已保存，重启应用后生效')));
lib\features\settings\widgets\storage_root_setting.dart:115:            .showSnackBar(SnackBar(content: Text('无法更改目录：$error')));
lib\features\settings\widgets\storage_root_setting.dart:127:      title: const Text('文件根目录'),
lib\features\settings\widgets\storage_root_setting.dart:137:            Text('重启后使用 ${next.path}')
lib\services\media_store.dart:53:        if (!_isImage(bytes)) throw const FormatException('服务器未返回图片');
lib\services\media_store.dart:61:    throw error ?? const FormatException('没有可用的图片地址');
lib\models\translation_rules.dart:14:      throw const FormatException('请填写匹配规则和检查提示');
lib\features\settings\widgets\media_cache_setting.dart:44:      title: '图片和语音缓存',
lib\features\settings\widgets\media_cache_setting.dart:47:          title: Text('按最近使用自动清理'),
lib\features\settings\widgets\media_cache_setting.dart:49:            '打开剧情后会在后台缓存语音。语音下载满 30 天自动清理，'
lib\features\settings\widgets\media_cache_setting.dart:50:            '达到容量上限时优先清理最久未使用的资源。正在试听的文件会保留到停止播放。',
lib\features\settings\widgets\media_cache_setting.dart:66:            title: const Text('立即清理图片和语音'),
lib\features\settings\widgets\media_cache_setting.dart:89:            .showSnackBar(SnackBar(content: Text('无法管理媒体缓存：$error')));
lib\features\settings\widgets\media_cache_setting.dart:99:        ? '正在读取'
lib\features\settings\widgets\media_cache_setting.dart:103:      title: const Text('图片和语音缓存'),
lib\features\download\download_file_actions.dart:6:    await _runTask(task, successMessage: '已完成下载：${task.displayName}');
lib\features\download\download_file_actions.dart:11:      if (mounted) _update(() => _message = '当前下载请先暂停，再移除任务');
lib\features\download\download_file_actions.dart:21:        title: Text(active ? '取消下载任务？' : '移除下载记录？'),
lib\features\download\download_file_actions.dart:24:              ? '将取消“${task.title.isEmpty ? task.displayName : task.title}”的后台任务，并移除任务记录。'
lib\features\download\download_file_actions.dart:25:              : '只移除任务记录，不删除已下载文件。',
lib\features\download\download_file_actions.dart:30:            child: const Text('取消'),
lib\features\download\download_file_actions.dart:34:            child: Text(active ? '取消并移除' : '移除'),
lib\features\download\download_file_actions.dart:42:    if (mounted) _update(() => _message = '已移除下载任务记录');
lib\features\download\download_file_actions.dart:50:        () => _message = count == 0 ? '没有已完成的任务记录' : '已清理 $count 条已完成任务记录',
lib\features\download\download_file_actions.dart:56:    DownloadTaskStatus.pending => '待下载',
lib\features\download\download_file_actions.dart:57:    DownloadTaskStatus.queued => '等待中',
lib\features\download\download_file_actions.dart:58:    DownloadTaskStatus.downloading => '上次运行中断',
lib\features\download\download_file_actions.dart:59:    DownloadTaskStatus.paused => '已暂停',
lib\features\download\download_file_actions.dart:60:    DownloadTaskStatus.completed => '已完成',
lib\features\download\download_file_actions.dart:61:    DownloadTaskStatus.failed => '失败',
lib\features\download\download_file_actions.dart:62:    DownloadTaskStatus.cancelled => '已取消',
lib\features\download\download_file_actions.dart:77:        _update(() => _message = '已打开 ${origin.fileName}');
lib\features\download\download_file_actions.dart:82:      if (mounted) _update(() => _message = '该文件不是可识别的剧本 JSON：$error');
lib\features\download\download_file_actions.dart:91:        title: const Text('删除下载文件？'),
lib\features\download\download_file_actions.dart:92:        content: Text('将从应用下载目录删除“$name”，不会影响本地翻译项目。'),
lib\features\download\download_file_actions.dart:96:            child: const Text('取消'),
lib\features\download\download_file_actions.dart:100:            child: const Text('删除'),
lib\features\download\download_file_actions.dart:110:        _update(() => _message = '已删除 $name');
lib\features\download\download_file_actions.dart:113:      if (mounted) _update(() => _message = '删除文件失败：$error');
lib\features\download\download_file_actions.dart:131:        _update(() => _message = '${share ? '分享文件' : '打开文件夹'}失败：$error');
lib\features\download\download_file_actions.dart:143:          (Icons.folder_open, '打开文件夹', () => _fileAction(file, share: false)),
lib\features\download\download_file_actions.dart:145:          (Icons.share_outlined, '分享文件', () => _fileAction(file, share: true)),
lib\features\download\download_file_actions.dart:147:          (Icons.menu_book_outlined, '作为剧本打开', () => _openDownloaded(file)),
lib\features\download\download_file_actions.dart:151:            '加载为译文',
lib\features\download\download_file_actions.dart:156:            '加载为校对文件',
lib\features\download\download_file_actions.dart:160:        (Icons.delete_outline, '删除下载文件', () => _deleteDownloaded(file)),
lib\features\download\download_execution.dart:16:          _message = count == 0 ? '匹配条目已在下载列表中' : '已加入 $count 条待下载任务';
lib\features\download\download_execution.dart:20:      if (mounted) _update(() => _message = '加入下载列表失败：$error');
lib\features\download\download_execution.dart:42:              '已处理 $submitted 条下载，失败 ${pending.length - submitted} 条',
lib\features\download\download_execution.dart:46:      if (mounted) _update(() => _message = '下载失败：$error');
lib\features\download\download_execution.dart:64:      if (mounted) _update(() => _message = '下载失败：$error');
lib\features\download\download_execution.dart:87:      successMessage: '已下载并打开：${chapter.title}',
lib\features\download\download_execution.dart:131:      _message = '正在生成：${chapter.title}';
lib\features\download\download_execution.dart:153:      if (mounted) _update(() => _message = '已生成并打开：${chapter.title}');
lib\features\download\download_execution.dart:155:      if (mounted) _update(() => _message = '已生成章节，可从文件列表打开');
lib\features\download\download_execution.dart:157:      if (mounted) _update(() => _message = '生成失败：$error');
lib\features\download\download_execution.dart:239:            ? '已提交 $submitted 个下载任务'
lib\features\download\download_execution.dart:240:            : '已下载 $submitted 个章节',
lib\features\download\download_execution.dart:241:      if (generated > 0) '已生成 $generated 个剧本',
lib\features\download\download_execution.dart:242:      if (skipped > 0) '跳过 $skipped 个已完成或下载中的章节',
lib\features\download\download_execution.dart:243:      if (failed > 0) '失败 $failed 个',
lib\features\download\download_execution.dart:257:    if (mounted) _update(() => _message = '正在取消下载…');
lib\features\download\download_execution.dart:300:      _message = '正在下载：${task.title}';
lib\features\download\download_execution.dart:323:                  throw const FormatException('剧本没有可编辑事件');
lib\features\download\download_execution.dart:357:            _message = '正在从备用源下载：${attempt.title}';
lib\features\download\download_execution.dart:378:      if (mounted) _update(() => _message = '已下载章节，可从文件列表打开');
lib\features\download\download_execution.dart:383:              ? '已暂停下载，可在任务列表中继续'
lib\features\download\download_execution.dart:384:              : '下载失败：$error',
lib\services\media_cache.dart:101:            if (bytes.isEmpty) throw const FormatException('媒体资源为空');
lib\features\settings\widgets\data_source_setting.dart:33:      title: '故事数据源',
lib\features\settings\widgets\data_source_setting.dart:39:            title: const Text('自动'),
lib\features\settings\widgets\data_source_setting.dart:40:            subtitle: const Text('发现、测速并按可用性切换来源'),
lib\features\settings\widgets\data_source_setting.dart:70:    title: const Text('故事数据源'),
lib\models\translation_validation.dart:36:    messages.add('译文为空');
lib\models\translation_validation.dart:40:    messages.add('译文超过 ${line.translationLineLimit} 行');
lib\models\translation_validation.dart:43:    messages.add('校对参考超过 ${line.translationLineLimit} 行');
lib\models\translation_validation.dart:52:          messages.add('第 ${index + 1} 行：${rule.value}');
lib\models\translation_validation.dart:61:        messages.add('第 ${index + 1} 行为空');
lib\models\translation_validation.dart:69:      messages.add('第 ${index + 1} 行省略号应使用六个半角句号“$translationEllipsis”');
lib\models\translation_validation.dart:72:      messages.add('第 ${index + 1} 行建议使用全角括号“（）”');
lib\models\translation_validation.dart:75:      messages.add('第 ${index + 1} 行建议使用中文标点');
lib\models\translation_validation.dart:77:    if (text.contains('欸')) {
lib\models\translation_validation.dart:78:      messages.add('第 ${index + 1} 行建议将“欸”改为“诶”');
lib\models\translation_validation.dart:82:      messages.add('第 ${index + 1} 行句尾缺少标点');
lib\models\translation_validation.dart:87:      messages.add('第 ${index + 1} 行括号/引号前缺少标点');
lib\models\translation_validation.dart:90:      messages.add('第 ${index + 1} 行标点重复');
lib\models\translation_validation.dart:94:      messages.add('第 ${index + 1} 行加权长度超过 $limit');
lib\models\translation_validation.dart:97:      messages.add('第 ${index + 1} 行破折号建议使用“——”');
lib\features\download\download_lists.dart:8:        title: Text('暂无下载任务'),
lib\features\download\download_lists.dart:9:        subtitle: Text('在故事目录选择要下载的章节'),
lib\features\download\download_lists.dart:15:            child: Text('下载任务', style: Theme.of(context).textTheme.titleMedium),
lib\features\download\download_lists.dart:20:              child: const Text('清理已完成'),
lib\features\download\download_lists.dart:30:          label: const Text('下载全部待处理任务'),
lib\features\download\download_lists.dart:75:                    tooltip: '继续下载',
lib\features\download\download_lists.dart:83:                    tooltip: '移除任务记录',
lib\features\download\download_lists.dart:115:        const ListTile(leading: Icon(Icons.folder_open), title: Text('暂无已下载文件'))
lib\features\download\download_lists.dart:120:              tooltip: '按类别筛选',
lib\features\download\download_lists.dart:128:                    child: Text(category.isEmpty ? '全部类别' : category),
lib\features\download\download_lists.dart:137:                    Text(selected.isEmpty ? '全部类别' : selected),
lib\features\download\download_lists.dart:144:            Text('${visible.length} 个文件'),
lib\features\download\download_lists.dart:156:              tooltip: '文件操作',
lib\features\editor\editor_navigation.dart:65:    _update(() => _message = warning ? '没有带提示的条目' : '没有未译条目');
lib\features\editor\editor_navigation.dart:80:        _update(() => _message = '没有待确认条目');
lib\features\editor\editor_navigation.dart:121:          ? '已显示全部条目，定位到第 ${target.sourceIndex + 1} 条'
lib\features\editor\editor_page.dart:27:  translate('翻译'),
lib\features\editor\editor_page.dart:28:  proofread('校对');
lib\features\editor\editor_page.dart:36:  pending('正在保存项目…'),
lib\features\editor\editor_page.dart:37:  saved('已保存到项目'),
lib\features\editor\editor_page.dart:38:  failed('项目保存失败，点此重试');
lib\features\editor\editor_page.dart:328:    setState(() => _message = '已撤销上一步编辑');
lib\features\editor\editor_page.dart:337:    setState(() => _message = '已重做上一步编辑');
lib\features\editor\editor_page.dart:462:          const ListTile(title: Text('翻译编辑')),
lib\features\editor\editor_page.dart:494:      '已译 $translatedCount / ${script.lines.length} · 问题 $issueCount',
lib\features\editor\editor_page.dart:500:        tooltip: '撤销',
lib\features\editor\editor_page.dart:505:        tooltip: '重做',
lib\features\editor\editor_page.dart:559:                  child: const Text('保存'),
lib\features\editor\editor_page.dart:564:                  tooltip: '编辑工具',
lib\features\editor\editor_page.dart:582:                  child: const Text('导入'),
lib\features\editor\editor_page.dart:588:                    tooltip: '跳转到下一条',
lib\features\editor\editor_page.dart:593:                      PopupMenuItem(value: false, child: Text('下一未译')),
lib\features\editor\editor_page.dart:594:                      PopupMenuItem(value: true, child: Text('下一提示')),
lib\features\editor\editor_page.dart:600:                    child: const Text('下一未译'),
lib\features\editor\editor_page.dart:604:                    child: const Text('下一提示'),
lib\features\editor\editor_page.dart:624:                      labelText: compactToolbar ? '搜索' : '搜索角色或文本',
lib\features\editor\editor_page.dart:625:                      hintText: '也可输入条目编号',
lib\features\editor\editor_page.dart:629:                              tooltip: '清除搜索关键词',
lib\features\editor\editor_page.dart:642:                    tooltip: '筛选与工作模式',
lib\features\editor\editor_page.dart:655:                      tooltip: _cardLayout ? '切换到列表模式' : '切换到卡片模式',
lib\features\editor\editor_page.dart:672:                      child: Text(_cardLayout ? '卡片模式' : '列表模式'),
lib\features\editor\editor_page.dart:749:                          child: Center(child: Text('没有匹配的行')),
lib\features\editor\editor_page.dart:780:            showDropHint ? '拖入剧本 JSON 或 ASSET 开始工作' : '导入一个剧本 JSON 开始工作',
lib\features\editor\editor_page.dart:787:            label: const Text('导入剧本'),
lib\features\editor\editor_rules.dart:8:      title: '翻译检查与替换规则',
lib\features\editor\editor_rules.dart:46:                  title: const Text('内置标点和用词检查'),
lib\features\editor\editor_rules.dart:57:                  title: const Text('内置规范替换'),
lib\features\editor\editor_rules.dart:71:                      '${rule.kind == TranslationRuleKind.check ? '检查' : '替换'} · ${rule.value}',
lib\features\editor\editor_rules.dart:78:                      tooltip: '删除规则',
lib\features\editor\editor_rules.dart:85:                  label: const Text('添加规则'),
lib\features\editor\editor_rules.dart:109:          title: Text(original == null ? '添加翻译规则' : '编辑翻译规则'),
lib\features\editor\editor_rules.dart:116:                decoration: const InputDecoration(labelText: '规则类型'),
lib\features\editor\editor_rules.dart:120:                    child: Text('匹配时提示'),
lib\features\editor\editor_rules.dart:124:                    child: Text('匹配时替换'),
lib\features\editor\editor_rules.dart:135:                  labelText: '正则表达式',
lib\features\editor\editor_rules.dart:145:                      ? '提示文字'
lib\features\editor\editor_rules.dart:146:                      : '替换文字',
lib\features\editor\editor_rules.dart:148:                      ? r'可用 $1 引用捕获组'
lib\features\editor\editor_rules.dart:155:                title: const Text('匹配整条译文'),
lib\features\editor\editor_rules.dart:164:              child: const Text('取消'),
lib\features\editor\editor_rules.dart:179:                  refresh(() => error = '检查正则表达式和必填内容');
lib\features\editor\editor_rules.dart:182:              child: const Text('保存规则'),
lib\features\editor\editor_files.dart:17:        throw const FormatException('文件没有可载入的剧本事件');
lib\features\editor\editor_files.dart:20:      _update(() => _message = '已加载 ${script.lines.length} 个剧本事件');
lib\features\editor\editor_files.dart:24:      if (mounted) _update(() => _message = '读取剧本失败：$error');
lib\features\editor\editor_files.dart:41:      _update(() => _message = '请先加载剧本 JSON');
lib\features\editor\editor_files.dart:57:                ? '没有可载入的翻译条目'
lib\features\editor\editor_files.dart:58:                : '翻译条目与剧本不匹配（原稿 ${preview.sourceCount} 行，'
lib\features\editor\editor_files.dart:59:                      '文件 ${preview.importedCount} 行，'
lib\features\editor\editor_files.dart:60:                      '类型不一致 ${preview.typeMismatchCount} 行）',
lib\features\editor\editor_files.dart:91:      if (mounted) _update(() => _message = '读取翻译文件失败：$error');
lib\features\editor\editor_files.dart:101:        title: Text(reference ? '替换校对参考？' : '替换当前译文？'),
lib\features\editor\editor_files.dart:103:          reference ? '当前校对参考、参考角色名和多余行将被新文件替换。' : '当前译文、角色译名和多余行将被新文件替换。',
lib\features\editor\editor_files.dart:108:            child: const Text('取消'),
lib\features\editor\editor_files.dart:112:            child: const Text('继续'),
lib\features\editor\editor_files.dart:129:      if (unavailable == null) TranslationExportFormat.v2: 'TXT v2（推荐）',
lib\features\editor\editor_files.dart:130:      TranslationExportFormat.legacy: r'旧 TXT（保留 \N）',
lib\features\editor\editor_files.dart:131:      TranslationExportFormat.legacyWithoutMarkers: r'旧 TXT（不保存 \N）',
lib\features\editor\editor_files.dart:170:          title: Text(share ? '分享译文' : '导出译文'),
lib\features\editor\editor_files.dart:176:              Text('未译回退 $untranslated 条 · 有意留空 $empty 条'),
lib\features\editor\editor_files.dart:177:              Text('有提示 $problems 条${extras == 0 ? '' : ' · 多余条目 $extras 条'}'),
lib\features\editor\editor_files.dart:179:                const Text('旧 TXT 会将有意留空的正文回退为原文。'),
lib\features\editor\editor_files.dart:194:                  for (final tag in const ['', '翻译', '校对', '合意'])
lib\features\editor\editor_files.dart:196:                      label: Text(tag.isEmpty ? '无标签' : tag),
lib\features\editor\editor_files.dart:205:                  labelText: '导出标题',
lib\features\editor\editor_files.dart:219:              child: const Text('取消'),
lib\features\editor\editor_files.dart:223:              child: Text(share ? '继续分享' : '继续导出'),
lib\features\editor\editor_files.dart:244:        if (mounted) _update(() => _message = '已打开系统分享面板');
lib\features\editor\editor_files.dart:251:          _update(() => _message = path == null ? '已取消导出' : '已导出译文 TXT');
lib\features\editor\editor_files.dart:255:      if (mounted) _update(() => _message = '${share ? '分享' : '导出'}失败：$error');
lib\features\editor\editor_files.dart:275:      _update(() => _message = '请先加载剧本 JSON');
lib\features\editor\editor_files.dart:284:      ..writeln('Sekai Text 校对问题报告')
lib\features\editor\editor_files.dart:285:      ..writeln('剧本：${script.name}')
lib\features\editor\editor_files.dart:286:      ..writeln('问题行：${issues.length}')
lib\features\editor\editor_files.dart:287:      ..writeln('参考文件多出：${script.referenceExtras.length} 行')
lib\features\editor\editor_files.dart:288:      ..writeln('当前译文多出：${script.translationExtras.length} 行')
lib\features\editor\editor_files.dart:293:        ..writeln('第 ${line.sourceIndex + 1} 行 · ${line.label}')
lib\features\editor\editor_files.dart:294:        ..writeln('原文：${line.sourceText.replaceAll('\n', r'\N')}')
lib\features\editor\editor_files.dart:295:        ..writeln('译文：${line.translation.replaceAll('\n', r'\N')}')
lib\features\editor\editor_files.dart:296:        ..writeln('参考：${line.reference.replaceAll('\n', r'\N')}')
lib\features\editor\editor_files.dart:298:          '问题：${[...check.messages, if (line.mismatch) '角色/顺序不一致', if (line.hasReferenceDifference) '与参考译文不同'].join('；')}',
lib\features\editor\editor_files.dart:304:        ..writeln('校对文件多余行：')
lib\features\editor\editor_files.dart:310:        ..writeln('当前译文多余行：')
lib\features\editor\editor_files.dart:317:      dialogTitle: '导出校对问题报告',
lib\features\editor\editor_files.dart:320:      _update(() => _message = path == null ? '已取消导出' : '已导出校对问题报告');
lib\features\editor\editor_card_progress.dart:74:      _CardStatus.untranslated => '未翻译',
lib\features\editor\editor_card_progress.dart:75:      _CardStatus.translated => '已翻译',
lib\features\editor\editor_card_progress.dart:76:      _CardStatus.warning => '有规范问题',
lib\features\editor\editor_card_progress.dart:82:        label: '条目进度',
lib\features\editor\editor_card_progress.dart:83:        value: '第 ${current + 1} 条，共 ${widget.status.length} 条，$label',
lib\features\editor\editor_card_progress.dart:84:        increasedValue: canIncrease ? '第 ${positions[index + 1] + 1} 条' : null,
lib\features\editor\editor_card_progress.dart:85:        decreasedValue: canDecrease ? '第 ${positions[index - 1] + 1} 条' : null,
lib\services\voice_playback.dart:13:    if (clean.isEmpty) throw const FormatException('语音 ID 为空');
lib\services\voice_playback.dart:17:        throw const FormatException('系统语音 ID 格式无效');
lib\services\voice_playback.dart:43:        _ => throw const FormatException('无法识别短语音角色'),
lib\services\voice_playback.dart:54:        _ => throw const FormatException('无法识别短语音组合'),
lib\services\voice_playback.dart:339:            HandshakeException() => '无法建立安全连接（TLS 握手失败）',
lib\services\voice_playback.dart:340:            SocketException() => '无法连接到服务器',
lib\services\voice_playback.dart:341:            TimeoutException() => '连接或读取超时',
lib\services\voice_playback.dart:351:          failures.isEmpty ? '没有可用的语音资源地址' : failures.join('\n'),
lib\features\editor\editor_review.dart:12:        title: const Text('批量替换译文'),
lib\features\editor\editor_review.dart:19:              decoration: const InputDecoration(labelText: '查找内容'),
lib\features\editor\editor_review.dart:24:              decoration: const InputDecoration(labelText: '替换为'),
lib\features\editor\editor_review.dart:31:            child: const Text('取消'),
lib\features\editor\editor_review.dart:38:            child: const Text('替换'),
lib\features\editor\editor_review.dart:48:      _update(() => _message = '查找内容不能为空');
lib\features\editor\editor_review.dart:54:    _update(() => _message = count == 0 ? '没有找到匹配译文' : '已替换 $count 处译文');
lib\features\editor\editor_review.dart:63:        title: const Text('清空全部译文？'),
lib\features\editor\editor_review.dart:64:        content: const Text('此操作会清空当前项目的全部译文，但可以使用撤销恢复。'),
lib\features\editor\editor_review.dart:68:            child: const Text('取消'),
lib\features\editor\editor_review.dart:72:            child: const Text('清空'),
lib\features\editor\editor_review.dart:81:    _update(() => _message = count == 0 ? '当前没有译文' : '已清空 $count 行译文');
lib\features\editor\editor_review.dart:90:        title: const Text('清除校对参考？'),
lib\features\editor\editor_review.dart:91:        content: const Text('会移除参考译文、参考角色名和多余参考行；当前译文不会改变。'),
lib\features\editor\editor_review.dart:95:            child: const Text('取消'),
lib\features\editor\editor_review.dart:99:            child: const Text('清除'),
lib\features\editor\editor_review.dart:108:    _update(() => _message = count == 0 ? '当前没有校对参考' : '已清除 $count 条校对参考');
lib\features\editor\editor_review.dart:117:        title: const Text('用原文填充译文？'),
lib\features\editor\editor_review.dart:118:        content: const Text('会覆盖当前译文和角色译名，填充后的内容可以使用撤销恢复。'),
lib\features\editor\editor_review.dart:122:            child: const Text('取消'),
lib\features\editor\editor_review.dart:126:            child: const Text('填充'),
lib\features\editor\editor_review.dart:135:    _update(() => _message = count == 0 ? '原文已经填充' : '已用原文填充 $count 行');
lib\features\editor\editor_review.dart:144:    _update(() => _message = count == 0 ? '没有需要规范的对白标点' : '已规范 $count 行对白');
lib\features\editor\editor_review.dart:155:        if (line.mismatch) '角色/顺序不一致',
lib\features\editor\editor_review.dart:156:        if (line.hasReferenceDifference) '与参考译文不同',
lib\features\editor\editor_review.dart:162:        '译文多出条目': script.translationExtras,
lib\features\editor\editor_review.dart:163:      if (script.referenceExtras.isNotEmpty) '校对文件多出条目': script.referenceExtras,
lib\features\editor\editor_review.dart:168:        title: Text('检查结果（${issues.length} 行）'),
lib\features\editor\editor_review.dart:173:              ? const Center(child: Text('没有发现问题'))
lib\features\editor\editor_review.dart:191:                        '第 ${entry.key.sourceIndex + 1} 行 · ${entry.key.label}',
lib\features\editor\editor_review.dart:201:            child: const Text('关闭'),
lib\features\editor\editor_review.dart:266:    _update(() => _message = '已在第 ${index + 1} 行后新增对话');
lib\features\editor\editor_review.dart:276:        title: const Text('删除事件？'),
lib\features\editor\editor_review.dart:277:        content: Text('将删除第 ${index + 1} 行“${line.label}”及其当前译文。'),
lib\features\editor\editor_review.dart:281:            child: const Text('取消'),
lib\features\editor\editor_review.dart:285:            child: const Text('删除'),
lib\features\editor\editor_review.dart:294:    _update(() => _message = '已删除事件');
lib\features\editor\editor_review.dart:303:      _update(() => _message = '只能合并相邻且角色相同的事件');
lib\features\editor\editor_review.dart:307:    _update(() => _message = '已合并当前事件与下一事件');
lib\features\editor\editor_review.dart:316:      _update(() => _message = offset < 0 ? '已经是第一行' : '已经是最后一行');
lib\features\editor\editor_review.dart:320:    _update(() => _message = offset < 0 ? '已上移当前事件' : '已下移当前事件');
lib\features\editor\editor_review.dart:332:                () => _message = offset < 0 ? '所选事件无法继续上移' : '所选事件无法继续下移',
lib\features\editor\editor_review.dart:338:            _update(() => _message = offset < 0 ? '已批量上移所选事件' : '已批量下移所选事件');
lib\features\editor\editor_review.dart:342:            title: Text('批量重排（已选 ${selected.length} 行）'),
lib\features\editor\editor_review.dart:374:                child: const Text('上移所选'),
lib\features\editor\editor_review.dart:378:                child: const Text('下移所选'),
lib\features\editor\editor_review.dart:382:                child: const Text('完成'),
lib\features\editor\editor_review.dart:405:        title: const Text('角色统计'),
lib\features\editor\editor_review.dart:409:              ? const Text('暂无角色对话')
lib\features\editor\editor_review.dart:420:                        '${stat.translated}/${stat.lines} 行已翻译 · ${stat.characters} 字',
lib\features\editor\editor_review.dart:429:            child: const Text('关闭'),
lib\features\download\download_page.dart:32:  catalog('故事', '故事目录'),
lib\features\download\download_page.dart:33:  tasks('任务', '下载任务'),
lib\features\download\download_page.dart:34:  files('文件', '已下载文件');
lib\features\download\download_page.dart:121:      if (mounted) setState(() => _message = '未能保存同名文件设置');
lib\features\download\download_page.dart:169:                      '同名文件：${_conflictPolicy == DownloadConflictPolicy.skip ? '跳过' : '替换'}',
lib\features\download\download_page.dart:178:                      child: Text('同名文件：跳过'),
lib\features\download\download_page.dart:182:                      child: Text('同名文件：替换'),
lib\features\download\download_page.dart:188:                    tooltip: '刷新目录',
lib\features\download\download_page.dart:341:                      ? '暂停下载'
lib\features\download\download_page.dart:343:                      ? '正在处理章节…'
lib\features\download\download_page.dart:345:                          0 => '请勾选章节',
lib\features\download\download_page.dart:346:                          1 => '下载并打开章节',
lib\features\download\download_page.dart:347:                          _ => '下载所选 $chapterCount 个章节',
lib\services\storage_root.dart:51:          throw const FileSystemException('找不到已选目录');
lib\services\storage_root.dart:58:      store.warning = '已选目录不可用，暂时使用默认目录。原文件仍在原目录。';
lib\services\storage_root.dart:66:      store.warning = '默认目录不可写，已改用应用支持目录。';
lib\services\storage_root.dart:78:        store.warning = '旧媒体缓存未迁移，图片和语音将按需重新下载。';
lib\services\storage_root.dart:126:      warning = '部分旧项目或下载未能复制，原文件仍保留在文档目录。';
lib\services\storage_root.dart:151:      throw const FileSystemException('请选择可直接读写的本地目录');
lib\services\storage_root.dart:162:        throw const FileSystemException('不能使用项目或缓存目录作为根目录');
lib\services\storage_root.dart:168:      throw const FileSystemException('请选择空文件夹或曾使用过的 Sekai Text 根目录');
lib\services\storage_root.dart:192:      throw const FormatException('请输入不含路径分隔符的文件夹名称');
lib\features\editor\editor_tools.dart:10:      title: '筛选与工作模式',
lib\features\editor\editor_tools.dart:37:                  title: const Text('只看未翻译'),
lib\features\editor\editor_tools.dart:43:                  title: const Text('只看问题'),
lib\features\editor\editor_tools.dart:49:                  title: const Text('只看差异'),
lib\features\editor\editor_tools.dart:55:                  title: const Text('只看场景'),
lib\features\editor\editor_tools.dart:65:                    title: const Text('只看疑似闪回'),
lib\features\editor\editor_tools.dart:73:                  decoration: const InputDecoration(labelText: '角色'),
lib\features\editor\editor_tools.dart:75:                    const DropdownMenuItem(value: '', child: Text('全部角色')),
lib\features\editor\editor_tools.dart:93:                      child: const Text('重置'),
lib\features\editor\editor_tools.dart:98:                      child: const Text('完成'),
lib\features\editor\editor_tools.dart:113:      title: '导入',
lib\features\editor\editor_tools.dart:115:        (Icons.folder_open, '打开其他剧本', _pickScript),
lib\features\editor\editor_tools.dart:116:        (Icons.translate, '导入译文', () => _pickTranslation(reference: false)),
lib\features\editor\editor_tools.dart:119:          '导入参考译文',
lib\features\editor\editor_tools.dart:133:    title: '字号与录入',
lib\features\editor\editor_tools.dart:150:                decoration: const InputDecoration(labelText: '编辑区字号'),
lib\features\editor\editor_tools.dart:168:                decoration: const InputDecoration(labelText: '正文换行标记'),
lib\features\editor\editor_tools.dart:187:      title: '显示与比较',
lib\features\editor\editor_tools.dart:201:                  title: const Text('同步相同场景译文'),
lib\features\editor\editor_tools.dart:211:                  title: const Text('同步相同说话人译名'),
lib\features\editor\editor_tools.dart:221:                  title: const Text('自动规范标点和用词'),
lib\features\editor\editor_tools.dart:226:                  title: const Text('显示参考译文'),
lib\features\editor\editor_tools.dart:231:                  title: const Text('高亮参考差异'),
lib\features\editor\editor_tools.dart:242:                  title: const Text('显示载入时译文'),
lib\features\editor\editor_tools.dart:248:                  title: const Text('高亮载入后的修改'),
lib\features\editor\editor_tools.dart:267:    title: '保存与导出',
lib\features\editor\editor_tools.dart:270:        (Icons.save_outlined, '保存到项目', save),
lib\features\editor\editor_tools.dart:271:      (Icons.ios_share, '导出译文', () => _export()),
lib\features\editor\editor_tools.dart:272:      (Icons.share_outlined, '分享译文', () => _export(share: true)),
lib\features\editor\editor_tools.dart:273:      (Icons.description_outlined, '导出问题报告', _exportIssueReport),
lib\features\editor\editor_tools.dart:280:      title: '编辑工具',
lib\features\editor\editor_tools.dart:282:        (Icons.visibility_outlined, '显示与比较', _showComparisonOptions),
lib\features\editor\editor_tools.dart:283:        (Icons.text_fields, '字号与录入', _showInputOptions),
lib\features\editor\editor_tools.dart:284:        (Icons.fact_check_outlined, '检查问题', _showIssues),
lib\features\editor\editor_tools.dart:285:        (Icons.rule, '检查与替换规则', _showTranslationRules),
lib\features\editor\editor_tools.dart:286:        (Icons.bar_chart, '角色统计', () => _showSpeakerStats(script)),
lib\features\editor\editor_tools.dart:287:        (Icons.find_replace, '批量替换译文', _showReplaceDialog),
lib\features\editor\editor_tools.dart:288:        (Icons.language, '填充原文', _fillSourceTranslations),
lib\features\editor\editor_tools.dart:289:        (Icons.auto_fix_high_outlined, '规范标点', _normalizeTranslations),
lib\features\editor\editor_tools.dart:291:          (Icons.reorder, '批量重排', () => _showBatchReorder(script)),
lib\features\editor\editor_tools.dart:299:          (Icons.clear_outlined, '清除校对参考', _clearReference),
lib\features\editor\editor_tools.dart:300:        (Icons.delete_outline, '清空译文', _clearTranslations),
lib\features\editor\editor_drop.dart:23:    if (_busy) return '正在载入文件，请稍后重试';
lib\features\editor\editor_drop.dart:24:    if (!isScript && widget.script == null) return '请先拖入剧本，再载入翻译文件';
lib\features\editor\editor_drop.dart:59:      if (file == null) throw const FormatException('文件不可读取或不是 UTF-8 文本');
lib\features\editor\editor_drop.dart:84:      return _region(context, '松开以载入剧本', Icons.description_outlined, true);
lib\features\editor\editor_drop.dart:98:                '载入校对参考',
lib\features\editor\editor_drop.dart:104:              child: _region(context, '载入当前译文', Icons.translate, !hover.upper),
lib\features\editor\editor_card_pager.dart:344:                  tooltip: '上一张卡片',
lib\features\editor\editor_card_pager.dart:363:                  tooltip: '下一张卡片',
lib\features\editor\widgets\editor_line_card.dart:199:    title: '插入特殊字符',
lib\features\editor\widgets\editor_line_card.dart:217:    title: '转换本条译文中的所有括号和引号',
lib\features\editor\widgets\editor_line_card.dart:220:        (Icons.format_quote, '转换为$pair', () => _convertBrackets(pair)),
lib\features\editor\widgets\editor_line_card.dart:389:                tooltip: '事件操作',
lib\features\editor\widgets\editor_line_card.dart:393:                  title: '第 ${line.sourceIndex + 1} 个事件',
lib\features\editor\widgets\editor_line_card.dart:395:                    (Icons.text_fields, '插入特殊字符', _showSpecialCharacters),
lib\features\editor\widgets\editor_line_card.dart:397:                      (Icons.format_quote, '转换括号和引号', _showBracketOptions),
lib\features\editor\widgets\editor_line_card.dart:413:                    (Icons.view_agenda_outlined, '查看上下文', widget.onShowContext),
lib\features\editor\widgets\editor_line_card.dart:414:                    (Icons.arrow_upward, '移动到上一事件', onMoveUp),
lib\features\editor\widgets\editor_line_card.dart:415:                    (Icons.arrow_downward, '移动到下一事件', onMoveDown),
lib\features\editor\widgets\editor_line_card.dart:416:                    (Icons.add, '在下方新增对话', onInsertLine),
lib\features\editor\widgets\editor_line_card.dart:417:                    (Icons.merge, '与下一事件合并', onMergeLine),
lib\features\editor\widgets\editor_line_card.dart:418:                    (Icons.delete_outline, '删除此事件', onRemoveLine),
lib\features\editor\widgets\editor_line_card.dart:436:                  if (line.inserted) '新增事件',
lib\features\editor\widgets\editor_line_card.dart:441:                  if (line.effectType == 8) '地点横幅',
lib\features\editor\widgets\editor_line_card.dart:442:                  if (line.effectType == 18) '地点角标',
lib\features\editor\widgets\editor_line_card.dart:443:                  if (line.mismatch) '顺序不一致',
lib\features\editor\widgets\editor_line_card.dart:444:                  if (isDifferent) '与参考有差异',
lib\features\editor\widgets\editor_line_card.dart:446:                    '参考角色名不同',
lib\features\editor\widgets\editor_line_card.dart:447:                  if (line.closeWindow) '结束对话框',
lib\features\editor\widgets\editor_line_card.dart:448:                  if (line.shake) '震动',
lib\features\editor\widgets\editor_line_card.dart:463:                  '疑似闪回 · ${widget.flashbackOrigins.values.join('；')}',
lib\features\editor\widgets\editor_line_card.dart:467:                  title: '闪回来源',
lib\features\editor\widgets\editor_line_card.dart:478:                        title: const Text('语音 ID'),
lib\features\editor\widgets\editor_line_card.dart:489:              title: '原文',
lib\features\editor\widgets\editor_line_card.dart:507:              title: '参考译文',
lib\features\editor\widgets\editor_line_card.dart:529:                    child: const Text('采用正文'),
lib\features\editor\widgets\editor_line_card.dart:537:                    child: const Text('采用译名'),
lib\features\editor\widgets\editor_line_card.dart:553:                        line.hasEmptyReference ? '有意留空' : line.reference,
lib\features\editor\widgets\editor_line_card.dart:569:              title: '载入时译文',
lib\features\editor\widgets\editor_line_card.dart:619:                  decoration: editDecoration('说话人译名'),
lib\features\editor\widgets\editor_line_card.dart:695:                line.isDialogue ? '译文' : '场景译文',
lib\features\editor\widgets\editor_line_card.dart:696:                errorText: _lineLimitRejected ? '无法增加换行，最多 $lineLimit 行' : null,
lib\features\editor\widgets\editor_line_card.dart:704:              '最长行加权长度 $longest · 字符数 ${line.translation.characters.length}',
android/app/src/main\kotlin\com\icexbb\sekaitext\MainActivity.kt:123:                ?: throw IllegalStateException("无法读取外部文件")
lib\features\editor\widgets\voice_preview.dart:21:      VoicePrefetchPhase.caching => '缓存中',
lib\features\editor\widgets\voice_preview.dart:22:      VoicePrefetchPhase.paused => '已暂停',
lib\features\editor\widgets\voice_preview.dart:23:      VoicePrefetchPhase.waitingForWifi => '等待 Wi-Fi',
lib\features\editor\widgets\voice_preview.dart:24:      VoicePrefetchPhase.complete => '已缓存',
lib\features\editor\widgets\voice_preview.dart:25:      VoicePrefetchPhase.incomplete => '缓存未完成',
lib\features\editor\widgets\voice_preview.dart:40:      title: '剧情语音缓存',
lib\features\editor\widgets\voice_preview.dart:64:                    label: Text(caching ? '暂停预缓存' : '重新检查并缓存'),
lib\features\editor\widgets\voice_preview.dart:73:            title: const Text('仅在 Wi-Fi 下自动缓存'),
lib\features\editor\widgets\voice_preview.dart:74:            subtitle: const Text('手动试听仍可使用当前网络'),
lib\features\editor\widgets\voice_preview.dart:93:                          const SnackBar(content: Text('无法保存语音缓存设置')),
lib\features\editor\widgets\voice_preview.dart:122:            label: Text('语音 · ${_label(progress)}'),
lib\features\editor\widgets\voice_preview.dart:142:          VoicePreviewPhase.loading => '取消加载语音',
lib\features\editor\widgets\voice_preview.dart:143:          VoicePreviewPhase.playing => '暂停语音',
lib\features\editor\widgets\voice_preview.dart:144:          VoicePreviewPhase.paused => '继续语音',
lib\features\editor\widgets\voice_preview.dart:145:          VoicePreviewPhase.failed => '重试语音',
lib\features\editor\widgets\voice_preview.dart:146:          null => '播放语音',
lib\features\editor\widgets\voice_preview.dart:183:                        VoicePreviewPhase.loading => '正在加载原声',
lib\features\editor\widgets\voice_preview.dart:184:                        VoicePreviewPhase.playing => '播放原声',
lib\features\editor\widgets\voice_preview.dart:185:                        VoicePreviewPhase.paused => '原声已暂停',
lib\features\editor\widgets\voice_preview.dart:186:                        VoicePreviewPhase.failed => '原声播放失败',
lib\features\editor\widgets\voice_preview.dart:197:                          ? '暂停原声'
lib\features\editor\widgets\voice_preview.dart:198:                          : '继续原声',
lib\features\editor\widgets\voice_preview.dart:208:                      tooltip: '查看播放错误',
lib\features\editor\widgets\voice_preview.dart:212:                        title: '播放失败',
lib\features\editor\widgets\voice_preview.dart:217:                    tooltip: '关闭播放器',
lib\features\editor\widgets\voice_preview.dart:236:                      semanticsLabel: '语音播放进度',
lib\features\download\widgets\area_dialogue_filters.dart:43:            child: _field('角色', character, {
lib\features\download\widgets\area_dialogue_filters.dart:44:              0: '全部角色',
lib\features\download\widgets\area_dialogue_filters.dart:49:          Expanded(child: _field('地点', place, {0: '全部地点', ...places}, onPlace)),
lib\features\download\widgets\area_dialogue_filters.dart:56:            child: _field('筛选方式', mode, {
lib\features\download\widgets\area_dialogue_filters.dart:62:            child: _field('筛选条件', option, {'': '全部', ...options}, onOption),
lib\features\download\widgets\area_dialogue_filters.dart:67:        title: const Text('编号范围'),
lib\features\download\widgets\area_dialogue_filters.dart:71:                    '${range.start.isEmpty ? '不限' : range.start} 至 ${range.end.isEmpty ? '不限' : range.end}',
lib\features\download\widgets\area_dialogue_filters.dart:76:            '编号类型',
lib\features\download\widgets\area_dialogue_filters.dart:95:                  '起始编号',
lib\features\download\widgets\area_dialogue_filters.dart:109:                  '结束编号',
lib\features\download\widgets\area_dialogue_filters.dart:130:              child: const Text('清除范围'),
lib\features\download\widgets\card_artwork_preview.dart:63:      message = '${share ? '分享' : '保存'}失败：$error';
lib\features\download\widgets\card_artwork_preview.dart:78:                label: Text(value ? '特训后' : '特训前'),
lib\features\download\widgets\card_artwork_preview.dart:102:              label: const Text('卡图加载失败，重试'),
lib\features\download\widgets\card_artwork_preview.dart:123:                      label: const Text('保存卡图'),
lib\features\download\widgets\card_artwork_preview.dart:126:                    const Text('已保存'),
lib\features\download\widgets\card_artwork_preview.dart:131:                      label: const Text('分享卡图'),
lib\features\download\widgets\catalog_tabs.dart:23:      StoryCategory.main => '主线',
lib\features\download\widgets\catalog_tabs.dart:24:      StoryCategory.event => '活动',
lib\features\download\widgets\catalog_tabs.dart:25:      StoryCategory.special => '特殊',
lib\features\download\widgets\catalog_tabs.dart:26:      StoryCategory.character => '角色',
lib\features\download\widgets\catalog_tabs.dart:27:      StoryCategory.area => '地图',
lib\features\download\widgets\catalog_tabs.dart:28:      StoryCategory.greet => '语音',
lib\features\download\widgets\chapter_checklist.dart:63:        rows.add(year == 0 ? '年份未知' : '$year 年');
lib\features\download\widgets\chapter_checklist.dart:71:          rows.add('第 $number 章');
lib\features\download\widgets\chapter_checklist.dart:93:                  '${dialogues ? '对话' : '章节'}  $count/${chapters.length}',
lib\features\download\widgets\chapter_checklist.dart:99:                  tooltip: widget.descending ? '切换为年份升序' : '切换为年份降序',
lib\features\download\widgets\chapter_checklist.dart:110:                  child: Text(allSelected ? '取消全选' : '全选'),
lib\features\download\widgets\chapter_checklist.dart:116:          const ListTile(title: Text('暂无章节'))
lib\features\download\widgets\chapter_checklist.dart:177:                                    '第 $episode 话 · ${chapter.title}',
lib\features\download\widgets\chapter_checklist.dart:230:                            tooltip: dialogues ? '对话信息' : '章节信息',
lib\features\download\widgets\character_story_filters.dart:31:          decoration: const InputDecoration(labelText: '角色名'),
lib\features\download\widgets\character_story_filters.dart:33:            const DropdownMenuItem(value: 0, child: Text('全部角色')),
lib\features\download\widgets\character_story_filters.dart:53:          decoration: const InputDecoration(labelText: '稀有度'),
lib\features\download\widgets\character_story_filters.dart:55:            const DropdownMenuItem(value: '', child: Text('全部稀有度')),
lib\features\download\widgets\character_story_filters.dart:70:  if (value == 'rarity_birthday') return '生日';
lib\features\download\widgets\character_story_filters.dart:72:  return match == null ? value : '${match.group(1)} 星';
lib\features\download\widgets\character_story_picker_row.dart:46:                            story.cardTitle.isEmpty ? '卡片剧情' : story.cardTitle,
lib\features\download\widgets\story_card_title.dart:26:          story?.displayTitle ?? '选择故事',
lib\features\download\widgets\story_card_title.dart:45:              '开始  ${formatStoryTime(story.startAt)}',
lib\features\download\widgets\story_card_title.dart:50:              '结束  ${formatStoryTime(story.endAt)}',
lib\features\download\widgets\story_card_title.dart:61:  if (value == null) return '未提供';
lib\features\download\widgets\story_card_title.dart:94:            label: '活动序号 $number',
lib\features\download\widgets\story_card_title.dart:109:            '活动 ID $eventId',
lib\features\download\widgets\story_card_title.dart:114:        if (chapterCount case final count?) Text('$count 个章节', style: caption),
lib\features\download\widgets\download_header_title.dart:22:          Text('下载', style: text.headlineSmall?.copyWith(color: titleColor)),
lib\features\download\widgets\special_story_picker_row.dart:52:                            '开始  ${formatStoryTime(story.startAt)}',
~~~
