# Sekai Text 执行项状态

> 最后更新：2026-08-27
> 状态约定：`[x]` 已完成并有当前证据；`[ ]` 待执行；`[ ] 🚫` 阻塞；`[ ] —` 非目标或不在当前路线。

本文件是路线图的执行清单。每完成一个相对独立的模块、验证项或外部验收项，立即更新对应任务状态，并在必要时补充提交号、命令或验收说明。

## 之前已完成的实现项

- [x] 创建 Flutter Android/iOS 基础工程。
- [x] 创建 `AGENT.md` / `AGENTS.md`，写入模块边界、验证要求和 Conventional Commits 规范。
- [x] 按 SekaiTools 组织 GameScript JSON、`Snippets`、`TalkData`、角色/场景/效果元数据。
- [x] 实现 `.asset`/JSON 剧本加载、事件顺序还原和 UTF-8/BOM 处理。
- [x] 实现 PRSK/SekaiTools 角色名译文格式、`\N` 分行导入导出和严格事件对齐。
- [x] 实现翻译、校对、合意三种工作模式以及缺失、多余、错位、文本差异和确认状态。
- [x] 实现逐行编辑、分行增删、事件新增/删除/合并/移动、批量重排、撤销/重做。
- [x] 实现搜索、上下匹配、问题跳转、未翻译/问题/场景/角色筛选、统计、批量替换和标点规范化。
- [x] 实现参考译文采纳、逐行/批量确认、问题报告导出及 PRSK 兼容的 `\N` 导出。
- [x] 编辑器分行输入框使用受控状态，撤销/重做、导入和参考译文操作后可正确刷新，提交 `a2c3590`。
- [x] 编辑器分行控件按事件实例稳定绑定，插入、移动和重排不会串用输入状态，提交 `c8164a8`。
- [x] 实现本地项目快照、最近项目、自动保存、滚动位置恢复、导入/导出/分享和安全项目 ID。
- [x] 实现 SekaiTools 故事目录：主线、活动、活动卡面、初始卡面、特殊卡面、地图对话、特殊剧情、主界面语音。
- [x] 实现 `cardEpisodes.json` 真实卡面章节、初始/特殊卡面发布时间和生日分组。
- [x] 实现地图 ActionSet/地点/角色元数据以及初始、后续年级、追加筛选。
- [x] 实现 `systemLive2ds` 主界面语音按角色/时间浏览、生成可翻译 GameScript 和语音播放。
- [x] 实现 Sekai Best / Haruki NEO 数据源、自定义 URL 下载、来源隔离缓存和离线回退。
- [x] 实现断点/重试下载、后台任务、暂停/继续/取消/清理、批量队列、通知和启动恢复。
- [x] 已下载文件支持作为剧本、译文或校对参考使用，并支持校验路径后单独删除，提交 `8d483b6`。
- [x] 实现 Android/iOS 外部 JSON/TXT/ASSET 文件入口；Android 单文件、多文件、ClipData、无附件纯文本分享。
- [x] 实现角色目录、头像回退、主题设置、缓存清理、隐私/发布文档。
- [x] 实现可持久化移动端文字大小设置（较小/标准/较大/特大），提交 `776defb`。

## 当前已验证项

- [x] `flutter analyze --no-pub` 通过。
- [x] `flutter test --no-pub` 通过，当前 59 项测试。
- [x] `dart format --output=none --set-exit-if-changed lib test tooling` 通过。
- [x] `dart tooling/check_platform_contracts.dart` 通过。
- [x] `dart tooling/check_version.dart` 通过，版本 `1.0.0+1`。
- [x] Android Debug APK 构建成功。
- [x] 下载文件删除功能变更后的 Android Debug APK 构建成功。
- [x] 编辑器输入状态修复后的 Android Debug APK 构建成功。
- [x] Android Release AAB 构建成功（2026-08-27，约 53.9 MB）；当前未配置正式发布签名，仅验证构建。
- [x] Android 模拟器真实目录、卡面分类、章节下载/解析、纯文本分享、外部 JSON、项目快照和主界面语音流程已验证。
- [x] Android 模拟器文字大小选择及重启恢复已验证。
- [x] iOS AppDelegate/SceneDelegate 与当前 Flutter SDK 模板 API、Xcode 工程引用、Info.plist、Podfile、CI 契约已静态核对。

## 之后的执行项

### 当前环境可执行

- [ ] 在 Android 真机完成下载、导入、翻译、校对、导出和后台下载验收。
- [ ] 在 Android 真机验证大剧本滚动、软键盘输入、横屏和较大文字布局。
- [ ] 在可用的 macOS CI 或开发机运行 iOS no-code-sign 构建，并保存 `Runner.app` 产物。
- [ ] 在 macOS 真机验证 Files 打开 JSON/TXT/ASSET、项目快照导入、翻译/校对导入和导出分享。
- [ ] 在 macOS 真机验证后台下载、通知权限、暂停/继续、断点恢复和语音播放。

### 发布者环境执行

- [ ] 配置 Android 正式签名并验证 Play 发布构建。
- [ ] 配置 iOS 证书、Provisioning Profile、Bundle ID 和签名构建。
- [ ] 补充商店截图、描述、隐私链接和维护者联系方式。
- [ ] 在目标商店或内部测试轨道完成安装、升级和卸载数据策略验证。

### 阻塞项

- [ ] 🚫 iOS Xcode 编译/签名/真机验证：当前 Windows 没有 `xcodebuild`/`swiftc` 和 iOS 真机，需要 macOS/Xcode 或 CI 运行结果。

### 非目标

- [ ] — 自动跨设备云同步（当前设计为用户主动导入/导出项目快照，不提供账号和云端同步）。
- [ ] — 复制 SekaiTools/PRSK_Editor 源代码或桌面 UI（仅参考数据结构和交互）。

## 更新记录

- `2026-08-24`：完成主界面语音按时间浏览、Android 多文件分享、初始/特殊卡面目录和移动端文字大小设置；对应提交见 `git log`。
- `2026-08-24`：完成 Android 模拟器真实目录/下载/导入/卡面分类/文字设置持久化复核；iOS 静态契约已核对，真机验收待 macOS。
- `2026-08-24`：完成已下载文件单独删除及路径安全校验；测试增至 58 项，Android Debug 构建通过，提交 `8d483b6`。
- `2026-08-27`：最新代码 Android Release AAB 构建通过；本机 Android 模拟器因用户目录 `.android` 锁文件权限错误未能启动，运行验收不作完成标记。
- `2026-08-27`：修复编辑器分行输入框在撤销/导入等模型更新后的显示不同步问题；测试增至 59 项，Android Debug 构建通过，提交 `a2c3590`。
- `2026-08-27`：补强分行控件与事件实例的稳定绑定，分析和 59 项测试再次通过，提交 `c8164a8`。
