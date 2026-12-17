---
name: sekai-text-release
description: 为 Sekai Text Flutter 项目递增版本、总结中文更新日志、验证 Android 发布包并创建发布提交和标签。用于准备版本或发布新版本，普通功能提交和 Nightly 打包不触发。
---

# Sekai Text 版本发布

从本文件所在目录向上三级进入仓库根目录，阅读 AGENTS.md、[发布说明](../../../docs/RELEASE.md)、[版本计算](../../../tooling/android_version.dart) 和 [发布工作流](../../../.github/workflows/android-release.yml)。

直接调用默认完成本地发布提交及附注标签。仅要求总结、预览或准备版本时按要求缩小范围，预览不写文件。仅在用户明确授权推送或发布到 GitHub 时执行远程操作。

## 确定版本

1. 检查当前分支、git status --short、git remote -v 和本地标签。远程发布时核对目标仓库和远端标签，补齐缺失历史。保留用户改动，不混入无关暂存内容。影响构建的未提交改动先明确归属。
2. 用 git tag --merged HEAD 和提交历史找到当前发布线最近的正式版本标签，兼容 vX.Y.Z 和 X.Y.Z。检查 git log <基线>..HEAD 和 git diff <基线> HEAD。首次无标签时检查全部历史和最终交付内容。没有新增交付内容时报告原因，避免重复发布。
3. 优先采用用户指定的版本。否则以 pubspec.yaml 和当前发布线已发布版本中较高者为起点，按实际影响递增。不兼容变更升主版本，兼容新增功能升次版本，修复升补丁，低位归零。仅工程调整按交付影响判断。首次也递增，除非用户明确指定首次使用当前未发布版本。
4. 使用无前导零的 X.Y.Z，次版本和修订号各限 0 到 99。计算 N = X × 10000 + Y × 100 + Z，核对 1 ≤ N ≤ 2100000000 且高于已发布构建。检查带 v 和不带 v 的标签及对应日志都未占用，冲突时停止，禁止强制覆盖。

## 编写更新日志和验证

- 同步 pubspec.yaml 的 version 和 docs/RELEASE.md 的当前版本为 X.Y.Z+N。检查其他实际使用的版本字段，保留历史记录与示例。
- 新建 docs/releases/X.Y.Z.md，使用 UTF-8 中文 Markdown。第一段概括主要变化，按需使用“## 新增”“## 改进”“## 修复”“## 升级注意事项”。每项写明用户能感知的变化、影响或迁移步骤。合并重复项，排除已撤销改动和内部流水账，不虚构功能。正文直接用于 GitHub Release，无需重复版本标题。对照最终 diff 复核。
- 执行 dart format lib test、dart tooling/check_version.dart、dart tooling/check_platform_contracts.dart、flutter analyze、flutter test --concurrency=1 和 flutter build apk --release --build-name=X.Y.Z --build-number=N。按 AGENTS.md 补充适用检查。用 aapt dump badging 核对 APK 版本，用 apksigner verify --print-certs 核对签名，明确报告调试签名及覆盖安装限制。验证失败先处理，未通过不打标签。

## 提交与发布

1. 只暂存本次版本和更新日志文件。检查 git diff --cached 和 git diff --cached --check，确认没有其他暂存内容，提交 chore(release): 发布 X.Y.Z 版本。核对 git show HEAD --stat 和提交中的日志正文。
2. 将以下占位版本替换为实际值，执行 git tag -a vX.Y.Z -m "Sekai Text X.Y.Z" HEAD，核对 git rev-list -n 1 vX.Y.Z 与 git rev-parse HEAD 一致。重试时若已有相同发布提交或标签，先核实版本、内容及指向，从缺失步骤继续。
3. 已授权远程发布时，仅推送指定分支和本次标签，或按用户范围只推本次标签。禁止推送全部标签。由 Actions 创建 Release，避免重复手动创建。跟踪标签工作流至完成，核对 Release 正文与本版 Markdown 一致、附件为 SekaiText-X.Y.Z.apk。没有远端时保留本地结果，说明阻塞点。
4. 报告版本、基线、变更摘要、日志路径、验证结果、签名、提交和标签。区分本地完成与远程发布，远程成功后附 Release 链接。
