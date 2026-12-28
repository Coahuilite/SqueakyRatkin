# 鼠辈啁啾 · Squeaky Ratkin

[English](./README.md) | **中文**

选中鼠族、派它们去工作或下令征召时，你可能会听到短促的啁啾。请启用 Harmony、Humanoid Alien Races、NewRatkinPlus 和鼠辈啁啾。无需官方 DLC。

## RimWorld 1.7

幼年鼠族在选中、呼叫、社交、娱乐和移动时有自己的声音。其余动作由各年龄共用录音。详见[动作分配](docs/sr-1.0-zh.md#动作分配)和[录音来源](1.7/AUDIO_RIGHTS.txt)。

- **单装**　随包提供 Universal Squeaker（US）内核。新装默认开启，无需手动分配。想关掉时，在模组选项中打开鼠辈啁啾，取消唯一的勾选即可。
- **启用官方 US**　SR 只加载语音包。首次使用请在 US 中将 Squeaky Ratkin 分配给鼠族，并确认已开启播放。SR 保留单装时的选择。移除 US 并重启后恢复该选择。
- **从旧版升级**　手动安装时请整体替换 SR 目录，保留设置。合并目录可能留下重复的语音定义。1.7 不读取旧版设置，不再支持旧第三方 VoicePack。SR 不再提供调音和诊断面板。制作新包请读 [US 作者指南](https://github.com/Coahuilite/UniversalSqueaker/blob/88497eb7fd013489b44ea0b0560ae3f5ee616a58/docs/voice-packs-zh.md)。

## RimWorld 1.6

沿用冻结的 0.3.4 实现，保留原设置、诊断和 VoicePack 支持。[旧模板](Extras/SqueakyRatkinExampleVoices/README.md)和[旧作者指南](.github/skills/squeaky-voicepack-authoring/SKILL.md)仅适用于该版本。

## 安装与开发

通过创意工坊订阅，或将发行包中的 `SqueakyRatkin` 目录放进 `RimWorld/Mods/`。源码需先打包生成音频目录。

当前 1.0.0 是本地开发候选，使用 US 0.8.6 的 Framework 0.8.7。新检出请按[构建说明](CONTRIBUTING.md#local-test-package--本地测试包)准备开发包，再在同一 PowerShell 7 会话执行 `pwsh scripts/verify-local.ps1 -PackDev`。产物在 `dist/dev/SqueakyRatkin/`。开发签名仅供测试。另见[实测范围](docs/maintenance-status-zh.md)。

代码采用 [MPL-2.0](LICENSE)。另见 [US 许可说明](1.7/UniversalSqueaker-NOTICE.txt)和[公共领域录音的来源与权利说明](Extras/SqueakyRatkinExampleVoices/AUDIO_RIGHTS.txt)。不分发 RimWorld 原版资产。
