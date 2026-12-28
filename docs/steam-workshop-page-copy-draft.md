# Workshop 页面文案维护源

> SR 1.0.0 待审稿，尚未发布。历史页面证据见 [0.3.4 记录](release_review/release-0.3.4-review-zh.md)。游戏内 Update 不会自动替换既有页面正文。

两个正文 BBCode 区块可分别粘贴；更新说明维护于 [英文 CHANGELOG](CHANGELOG.md) 与 [中文 CHANGELOG](CHANGELOG.zh-CN.md)，本次 Change Notes 由维护者在游戏内手工录入，不在本文件重复或外部同步。

## 编辑约定

- 中文正式称“鼠族”，玩笑可称“鼠鼠”；本次英文稿统一用 Ratkin，族群复数采用原形。品牌 `鼠辈啁啾` / `Squeaky Ratkin` 不改。
- 披露置顶，中文“3A”指 AI 规划/编程/维护，英文标题 `AI-Generated Work Disclosure`；不使用 `Masterpiece`、`rat-rats`、`mousefolk`。
- 两份 BBCode 独立粘贴，仅用保守标签；不写 packageId、重复依赖栏、音频文件统计、开发者入口、迁移操作或制作步骤。作者内容只链接指南。
- 1.7 仅描述随包提供的动作和 US 管理方式。旧模板和旧设置限于 1.6。
- 8000 字符只作编辑目标，不声明为已核实的平台硬上限。改文案后重算字符数；发布前随一次核对确认中英对称、版本/链接、权利措辞及双预览。旧公告是否删除须看实际页面，不能由本文件推断。

## 中文 BBCode

```bbcode
[h2]⚠ 3A 大作声明[/h2]
本模组由 AI 规划、AI 编程、AI 维护，并由人类维护者审查、测试、打包和发布。

[h1]鼠辈啁啾[/h1]
[b]模组版本：[/b]1.0.0
[b]适用版本：[/b]RimWorld 1.6 / 1.7

鼠族当然不是不会说话。

鼠辈啁啾为 NewRatkinPlus 鼠族加入基于动作触发的可选声音反馈。呼唤、吃饭、移动、工作、战斗或休息时，符合条件的鼠族会发出短促啁啾；模组不会改变其行为、数值或战斗逻辑。

这里还有一只可爱的鼠鼠……或者不可爱，但谁不喜欢鼠鼠呢？

[h2]不同动作，各有节奏[/h2]
[list]
[*][b]日常与状态：[/b]Call、Eat、Sleep、Wounded。
[*][b]操作与移动：[/b]Select、Move、Draft、Undraft、Equip。
[*][b]生活与关系：[/b]Social、Joy、Work。
[*][b]危险与转折：[/b]Attack、MentalBreak、Death。
[/list]

[h2]RimWorld 1.7[/h2]
幼年鼠族在选中、呼叫、社交、娱乐和移动时有自己的声音。其余动作由各年龄共用录音。

单装时，新装默认有声。打开模组选项里的「鼠辈啁啾」，就能用「启用鼠族语音」开关控制声音。

装有 Universal Squeaker 时，请在它的语音包页面为鼠族分配 Squeaky Ratkin。鼠辈啁啾会隐藏自己的设置入口。移除 Universal Squeaker 并重启后，单装时的选择会恢复。

[h2]兼容性[/h2]
适用于 NewRatkinPlus，无需官方 DLC。依赖见本页 Steam 依赖栏。RimWorld 1.6 保留原有设置和第三方 VoicePack 支持。1.7 不读取旧设置或旧版第三方包。

[h2]下载、指南与反馈[/h2]
[list]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/releases]GitHub Releases[/url]
[*][url=https://github.com/Coahuilite/UniversalSqueaker/blob/88497eb7fd013489b44ea0b0560ae3f5ee616a58/docs/voice-packs-zh.md]1.7 US 语音包作者指南（中文）[/url]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/issues]GitHub Issues：问题反馈[/url]
[/list]

[h2]许可与音频权利[/h2]
模组代码采用 MPL-2.0。1.7 的新增录音来自 CC0 素材，作者和来源见随包权利说明。Example 音频是代码许可之外的公共领域素材，项目与贡献者不对其主张版权或相关权利；可用于试听或独立 VoicePack 的起点，完整来源、权利状态及法域说明见仓库权利文件。RimWorld 原版资产不重新分发。

第三方 VoicePack 作者应为自己的音频、文本及其他内容声明适当许可，只发布有权分发的素材。

[i]躲避泰南耀斑的鼠鼠们正在窃窃私语。[/i]
```

## English BBCode

```bbcode
[h2]⚠ AI-Generated Work Disclosure[/h2]
This mod was planned, programmed, and maintained by AI, and is reviewed, tested, packaged, and published by a human maintainer.

[h1]Squeaky Ratkin[/h1]
[b]Mod version:[/b] 1.0.0
[b]Game version:[/b] RimWorld 1.6 / 1.7

It is not that Ratkin cannot speak.

Squeaky Ratkin adds optional, action-based sound feedback to NewRatkinPlus Ratkin. Eligible Ratkin may make short squeaks while calling, eating, moving, working, fighting, or resting. The mod does not alter their behavior, stats, or combat rules.

And here is an adorable little Ratkin... or perhaps not so adorable, but who does not like Ratkin?

[h2]Different actions, different rhythms[/h2]
[list]
[*][b]Daily life and condition:[/b] Call, Eat, Sleep, and Wounded.
[*][b]Commands and movement:[/b] Select, Move, Draft, Undraft, and Equip.
[*][b]Life and relationships:[/b] Social, Joy, and Work.
[*][b]Danger and turning points:[/b] Attack, MentalBreak, and Death.
[/list]

[h2]RimWorld 1.7[/h2]
Young Ratkin have their own selection, call, social, recreation and movement sounds. All ages share recordings for the other actions.

Ratkin voices are on by default for new standalone installs. Open Squeaky Ratkin in Mod options and toggle Enable Ratkin voices to change this.

If you use Universal Squeaker, assign Squeaky Ratkin to Ratkin on its Voice packs page. The separate Squeaky Ratkin settings entry disappears. Removing Universal Squeaker and restarting restores your standalone choice.

[h2]Compatibility[/h2]
Made for NewRatkinPlus. All official DLC are optional. See the Steam dependency panel for requirements. RimWorld 1.6 retains the original settings and third-party VoicePack support. RimWorld 1.7 ignores legacy settings and packs.

[h2]Downloads, guide, and feedback[/h2]
[list]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/releases]GitHub Releases[/url]
[*][url=https://github.com/Coahuilite/UniversalSqueaker/blob/88497eb7fd013489b44ea0b0560ae3f5ee616a58/docs/voice-packs-zh.md]1.7 US Voice Pack Guide (Chinese)[/url]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/issues]GitHub Issues[/url]
[/list]

[h2]License and audio rights[/h2]
The code is licensed under MPL-2.0. Additional recordings on 1.7 use CC0 sources credited in the package. Example clips are public-domain material outside the code license; the project and contributors claim no copyright or related rights in them. They may be used for listening or as a starting point for an independent VoicePack. See the repository's rights notices for provenance, full status, and jurisdiction details. RimWorld assets are not redistributed.

Third-party VoicePack authors should state appropriate licenses for their audio, text, and other content and distribute only material they have the right to share.

[i]The Ratkin are whispering among themselves after dodging Tynan's modpocalypse.[/i]
```

## 文案状态

待维护者审阅和预览。按 Unicode 码点统计，LF 换行，去掉代码围栏和尾换行，中文正文 1392 字符，英文正文 2880 字符。
