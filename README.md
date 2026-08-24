# Sekai Text

面向 Android 和 iOS 的 Project Sekai 剧本下载、翻译与校对工具。

本项目主要参考 SekaiTools 的 GameScript 数据结构、事件顺序和数据组织方式，并以 PRSK_Editor 作为翻译/校对交互的备用参考；本项目使用 Flutter 重新实现移动端界面与数据层，不复制参考项目代码。

## 当前能力

- 浏览并缓存主线、活动、特殊剧情、卡面和地图对话目录。
- 参考 SekaiTools 支持活动类型、角色、地图地点和卡面稀有度筛选，并读取 World Bloom 角色章节元数据。
- 故事目录支持按故事或章节标题搜索。
- 下载剧本 JSON，显示实时进度，支持系统后台队列、暂停/继续、断点恢复和离线回退。
- 支持 SekaiTools 风格的 Sekai Best / Haruki NEO 数据源切换与独立目录缓存。
- 导入剧本、译文和校对参考文件，逐事件编辑译文。
- 支持可撤销地用原文填充译文，便于制作日文草稿。
- 支持 `\\N` 分行编辑、分行增删、角色/场景筛选、搜索结果上下跳转和问题跳转。
- 导出时默认保留 `\\N`，也可选择 PRSK 兼容的不保存 `\\N` 模式。
- 编辑器信息标签支持窄屏换行，并可直接编辑和同步角色译名。
- 未启用筛选时支持拖拽调整事件顺序；拖拽后会重新进入校对状态。
- 三方校对、参考译文采纳、逐行/批量确认和问题报告导出。
- 提供“翻译 / 校对 / 合意”工作模式，按模式聚焦待翻译、参考差异和待确认行。
- 本地项目自动保存、系统分享和深色主题。
- 支持从 Android/iOS 系统文件入口打开 JSON、TXT、ASSET，并自动识别剧本、项目快照和翻译用途。
- 语音资源缓存播放、官方角色目录浏览、角色首字母头像和全局错误日志。

## 开发验证

```text
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --debug --no-pub
```

详细使用方法见 [docs/USER_GUIDE.md](docs/USER_GUIDE.md)，发布说明见 [docs/RELEASE.md](docs/RELEASE.md)，路线图见 [docs/ROADMAP.md](docs/ROADMAP.md)。

## 数据与隐私

应用默认将项目、目录缓存和下载文件保存在应用私有目录，不需要登录或自建服务器。网络请求只访问用户选择的下载地址和目录数据源。完整说明见 [docs/PRIVACY.md](docs/PRIVACY.md)。
