# 项目协作规范

## 项目目标

本项目是面向 Android 和 iOS 的 Flutter 应用，用于 Project Sekai 剧本下载、剧本加载、翻译编辑和翻译校对。

`SekaiTools` 与 `PRSK_Editor` 只作为功能行为、数据格式和兼容性的参考，不直接复制其代码、桌面 UI 或实现结构。Flutter 端应保持移动端优先，并使用适合触控操作的交互。

## 模块边界

优先按相对独立、可验证的模块开发：

- `lib/models.dart`：剧本 JSON、翻译文本、校验和差异模型。
- `lib/services.dart`：文件选择、文件导出、网络下载和本地文件服务。
- `lib/main.dart`：移动端页面、导航和编辑交互。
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

涉及 Android 插件或构建配置时，额外执行 Android debug 构建；涉及 iOS 配置时，在 macOS/Xcode 环境执行对应构建验证。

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
