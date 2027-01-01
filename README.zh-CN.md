# 鼠辈啁啾 · Squeaky Ratkin

[English](./README.md) | **中文**

选中鼠族、派它们去工作或下令征召时，你可能会听到短促的啁啾。请启用 Harmony、Humanoid Alien Races、NewRatkinPlus 和鼠辈啁啾。无需官方 DLC。

## RimWorld 1.7

随包提供 52 个 Ogg 文件。幼年鼠族在选中、呼叫、社交、娱乐和移动时有自己的声音。其余动作由各年龄共用录音。详见[动作分配](docs/sr-1.0-zh.md#动作分配)和[录音来源](Notices/AUDIO_RIGHTS.txt)。

- **单装**　随包提供 Universal Squeaker（US）框架。新装默认开启，无需手动分配。想关掉时，在模组选项中打开鼠辈啁啾，取消唯一的勾选即可。
- **启用官方 US**　独立开关暂时停用。在鼠辈啁啾设置里点**打开 Universal Squeaker 设置面板**，进入**声音包分配**，搜索「鼠辈啁啾」或 Ratkin，核对鼠族后点**分配**。停用 US 并重启后恢复单装时的选择。
- **从旧版升级**　手动安装时请整体替换 SR 目录，保留设置。合并目录可能留下重复的语音定义。1.7 不读取旧版设置，不再支持旧第三方 VoicePack。SR 不再提供调音和诊断面板。制作新包请读 [US 作者指南](https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.6/docs/voice-packs-zh.md)。

## RimWorld 1.6

沿用 0.3.4 运行时，保留原设置、诊断和[第三方 VoicePack 支持](.github/skills/squeaky-voicepack-authoring/SKILL.md)。内置 15 个动作使用 45 条校准录音，含新增的 4 条受伤叫声。各年龄共用录音，娱乐彩蛋仅限 1.7。

## 安装与开发

通过创意工坊订阅，或将发行包中的 `SqueakyRatkin` 目录放进 `RimWorld/Mods/`。两个渠道使用同一份发行目录。测试源码前请先构建并打包。

RimWorld 1.7 的独立宿主使用 [Universal Squeaker v0.8.7 正式版](https://github.com/Coahuilite/UniversalSqueaker/releases/tag/v0.8.7)提供的 SDK 和 Framework。先导入指定框架 ZIP，再执行 `pwsh -File scripts/verify-local.ps1 -PackDev` 运行检查并生成本地测试包 `dist/dev/SqueakyRatkin/`。另见[构建与离线说明](CONTRIBUTING.md#local-test-package--本地测试包)和[实测范围](docs/maintenance-status-zh.md)。

代码采用 [MPL-2.0](LICENSE)。另见 [US 许可说明](Notices/UniversalSqueaker-NOTICE.txt)和[录音来源与权利说明](Notices/AUDIO_RIGHTS.txt)。不分发 RimWorld 原版资产。
