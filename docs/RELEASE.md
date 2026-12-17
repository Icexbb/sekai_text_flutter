# 发布准备

## 项目发布技能

调用 [`$sekai-text-release`](../.agents/skills/sekai-text-release/SKILL.md) 默认递增版本、整理中文更新日志、验证构建、提交并创建本地附注标签。可指定版本，例如 `$sekai-text-release 发布 1.2.3 并推送到 origin`。

标签工作流读取该提交的 `docs/releases/1.2.3.md` 作为 GitHub Release 正文。重跑时会同步该文件并替换同名 APK。手动打标签时若没有对应日志或文件为空，新建 Release 使用 GitHub 自动说明，已有 Release 保留原正文。

## GitHub Actions 自动打包

- 推送任意分支后，在 Android Release APK 工作流的 Artifacts 下载 `SekaiText-Nightly.apk`。版本取当前提交可达的正式版本标签和 `pubspec.yaml` 中的较高版本。
- 推送 `v1.0.0` 或 `1.0.0` 格式的标签后，工作流按标签版本构建并发布 GitHub Release，附件为 `SekaiText-1.0.0.apk`。重跑会替换同名附件。
- Android versionCode 按主版本号 × 10000 + 次版本号 × 100 + 修订号计算，例如 `1.2.3` 对应 `10203`。次版本号和修订号各限两位。同一版本的多次构建使用相同的 versionCode。
- 当前 CI 沿用项目的调试签名回退配置。不同运行生成的证书可能不同，无法保证覆盖安装。正式分发前应配置固定的发布密钥。

## 应用信息

- 显示名：`Sekai Text`
- Android applicationId：`com.icexbb.sekaitext`
- iOS bundle identifier：`com.icexbb.sekaitext`
- 当前版本：`1.0.0+1`
- 支持平台：Android、iOS

iOS 工程已包含 CocoaPods 入口，原生插件会在 `flutter pub get` 后由 Flutter/CocoaPods 集成。当前部署目标为 iOS 15.0。

仓库已提供统一的 Android/iOS 应用图标资源，设计源文件为 `assets/app_icon.svg`。如果后续需要替换品牌图标，可在 Windows 上运行 `tooling/generate_app_icons.ps1` 重新生成各平台尺寸。

包标识是当前项目的基础值。正式上架前请确认它与开发者账号、商店应用条目和签名证书一致；一旦发布，不应随意修改。

## 本地验证

```powershell
dart format lib test
dart tooling/check_version.dart
dart tooling/check_platform_contracts.dart
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --debug --no-pub
flutter build appbundle --release --no-pub
```

Windows 上已使用 Android 模拟器完成一轮真实数据验收：从 Sekai Best 目录加载五类分类，下载真实 `.asset` 章节并进入编辑器；同时验证 Android `ACTION_VIEW` 剧本 JSON、项目快照 JSON 打开，以及无附件 `ACTION_SEND` 纯文本分享、译文导入和对齐问题报告。目录包含 `systemLive2ds` 时，主界面语音按角色展示；选择记录会在应用私有下载目录生成标准 GameScript JSON 并直接进入翻译编辑。该验收不能替代 Android 真机、省电策略和不同文件管理器的验证。

未配置 `android/key.properties` 时，App Bundle 会使用 debug signing，仅用于验证 Release 编译和打包流程，不能直接提交应用商店。正式发布前必须配置发布者自己的签名密钥，并重新构建和保存校验值。

Windows 环境不能完成 iOS Xcode 构建和签名验证。iOS 发布前需在 macOS 上执行：

```text
flutter build ios --release
```

并在 Xcode 中配置 Team、Signing & Capabilities、版本号和 App Store 分发证书。

仓库中的 `.github/workflows/flutter.yml` 会在 macOS runner 上执行 iOS no-code-sign 构建，同时执行 Dart、Android debug 和 iOS 构建门禁。正式签名前仍需在带开发者证书的 macOS/Xcode 环境中验证真机和归档。

CI 会保存 Android APK/AAB 和 iOS no-code-sign 构建产物，便于从流水线下载验证；这些产物不代表已完成商店签名。

## 签名

Android 在存在 `android/key.properties` 时会读取正式签名配置；未提供该文件时回退到 debug signing，便于开发验证。正式发布前请参考 `android/key.properties.example` 配置私有签名信息，并确认密钥文件已被 Git 忽略，不要提交仓库。

iOS 的签名由 Xcode 管理。不要将 `.p12`、provisioning profile 或 App Store Connect API 密钥提交到仓库。

## 发布前检查

- 在真实 Android 和 iOS 设备上完成目录加载、下载、取消、导入、编辑、校对、导出和分享。
- 验证 SekaiTools 的 `.asset` 剧本导入，以及自定义 HTTP/HTTPS 下载地址；iOS 仅使用 HTTPS。
- 在 iOS“文件”应用中验证已下载剧本和项目快照可见、可取出并可重新导入。
- 从 Android 文件管理器/分享面板以及 iOS“文件”应用中使用“用 Sekai Text 打开”验证 JSON、TXT、ASSET 文件能进入正确的剧本、项目或翻译处理流程；另用支持纯文本分享的 Android 应用验证无附件文本也能进入翻译/校对导入流程。
- 验证大型剧本滚动、键盘输入、横屏布局和深色模式。
- 验证 Android 13+ 通知权限，以及 Android/iOS 后台下载通知的运行、完成、暂停和失败状态。
- 补充维护者联系方式、正式隐私链接、截图和商店描述；如需正式品牌变更，再替换仓库中的应用图标资源。
- 确认参考数据源的服务条款、版权和再分发范围。
- 使用干净工作区构建，并保存版本号、构建号和校验值。
