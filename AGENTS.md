# 项目协作规范

## 项目目标

Sekai Text 是面向 Android 和 iOS 的 Flutter 应用，主要供竖屏手机用户下载 Project Sekai 剧本、编辑译文和校对交稿。

## 设计与兼容性

- 优先保证单列阅读和软键盘弹出后的编辑空间。复用现有主题、工具栏和底部面板，常用操作应能通过触控完成。
- 以 SekaiTools 为剧本结构和事件顺序的主要参考，以 PRSK_Editor 为翻译、校对流程的参考。先核对本项目现有能力，再判断差异。不要照搬桌面布局或复制参考项目代码。
- 修改导入导出时区分旧 TXT 的事件顺序和 TXT v2 的条目标识，检查说话人、换行、未译与有意留空的往返行为。修改项目快照时验证旧项目仍能载入。
- 编辑操作应沿用已有撤销、校对状态更新和自动保存流程。批量操作要明确作用范围，避免覆盖无关译文。

## 模块边界

优先按相对独立、可验证的模块开发：

- `lib/main.dart` 是启动入口，`lib/app/` 管理应用外壳、导航、主题和生命周期。
- `lib/models.dart` 与 `lib/models/` 管理剧本、译文、校验、差异和项目快照。
- `lib/services.dart` 与 `lib/services/` 管理文件、项目存储、目录、下载源、后台任务和媒体缓存。
- `lib/features/` 按 `projects`、`download`、`editor`、`settings` 组织页面和交互。通用控件放在 `lib/shared/widgets/`。
- `test/`：模型、格式转换和界面测试。
- `android/`、`ios/`：平台构建配置和插件适配。

一个模块达到可使用状态后，应完成对应测试和静态检查，再进行一次独立 Git 提交。不要把多个互不相关的功能长期堆积到同一个提交中。

## 验证要求

提交前至少执行：

```text
dart format lib test
flutter analyze
flutter test
```

界面变更应覆盖窄屏竖屏交互（例如 360 × 640 逻辑像素），检查长文本、弹窗滚动和按钮可达性。涉及输入时检查键盘遮挡。涉及 Android 插件或构建配置时，额外执行 `flutter build apk --debug`。涉及 iOS 配置时，在 macOS/Xcode 环境执行对应构建验证。

## 文档维护

- `README.md` 提供项目概览、快速上手和开发入口。`docs/USER_GUIDE.md` 面向手机用户，按实际按钮名称说明操作、结果和可能覆盖的数据。
- 功能、菜单、文件格式或默认行为变更时同步核对相关文档。区分已实现功能和路线图，避免把内部实现细节写成用户操作步骤。
- 更新文档后检查相对链接、菜单路径和格式示例。发布流程见 `docs/RELEASE.md`，数据与隐私说明见 `docs/PRIVACY.md`。

## Git 提交规范

Git 提交信息必须遵循 Conventional Commits 格式：

```text
<type>(<scope>): <中文描述>
```

- `type` 使用小写英文，常用类别：`feat`、`fix`、`docs`、`refactor`、`perf`、`test`、`build`、`ci`、`chore`、`revert`。
- `scope` 可选，使用简短的小写英文标识影响范围，例如 `ui`、`subtitle`、`download`、`settings`、`build`。
- 冒号后的提交描述必须使用中文，并简洁说明本次提交完成的变更。
- 存在破坏性变更时，在类型或作用域后添加 `!`，并在提交正文或页脚说明影响。

示例：

```text
feat(ui): 增加历史记录筛选功能
fix(download): 修复剧本下载失败后的状态恢复
docs(git): 补充提交信息规范
refactor(subtitle)!: 调整字幕生成配置结构
```

提交前检查暂存区内容，避免提交密钥、临时文件、构建产物和与当前模块无关的改动。
