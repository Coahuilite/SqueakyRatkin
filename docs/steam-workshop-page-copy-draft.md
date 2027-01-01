# Workshop 页面文案维护源

> 1.0.3 工坊文案维护稿。中英正文的核对范围见 [1.0.2 发布记录](release_review/release-1.0.2-review-zh.md)。历史页面证据见 [0.3.4 记录](release_review/release-0.3.4-review-zh.md)。游戏内 Update 不会自动替换既有页面正文。

两个正文 BBCode 区块可分别粘贴；更新说明维护于 [英文 CHANGELOG](CHANGELOG.md) 与 [中文 CHANGELOG](CHANGELOG.zh-CN.md)，本次 Change Notes 由维护者在游戏内手工录入，不在本文件重复或外部同步。

## 编辑约定

- 中文正式称“鼠族”，玩笑可称“鼠鼠”；本次英文稿统一用 Ratkin，族群复数采用原形。品牌 `鼠辈啁啾` / `Squeaky Ratkin` 不改。
- 披露置顶，中文“3A”指 AI 规划/编程/维护，英文标题 `AI-Generated Work Disclosure`；不使用 `Masterpiece`、`rat-rats`、`mousefolk`。
- 两份 BBCode 独立粘贴，仅用保守标签；不写 packageId、重复依赖栏、音频文件统计、开发者入口、迁移操作或制作步骤。作者内容只链接指南。
- 1.7 仅描述随包提供的动作和 US 管理方式。旧设置和第三方 VoicePack 支持限于 1.6。
- 8000 字符只作编辑目标，不声明为已核实的平台硬上限。改文案后重算字符数；发布前随一次核对确认中英对称、版本/链接、权利措辞及双预览。旧公告是否删除须看实际页面，不能由本文件推断。

## 中文 BBCode

```bbcode
[h2]⚠ 3A 大作声明[/h2]
本模组由 AI 规划、AI 编程、AI 维护，并由人类维护者审查、测试、打包和发布。设置页中的罗蒂插图以 NewRatkinPlus 的叙事者原画为参考，由 AI 辅助重绘。她怀中的物件直接取自该原画。

[h1]鼠辈啁啾[/h1]
[b]模组版本：[/b]1.0.3
[b]适用版本：[/b]RimWorld 1.6 / 1.7

鼠族当然不是不会说话。

鼠辈啁啾为 NewRatkinPlus 鼠族加入基于动作触发的可选声音反馈。呼唤、吃饭、移动、工作、战斗或休息时，符合条件的鼠族会发出短促啁啾；模组不会改变其行为、数值或战斗逻辑。

这里还有一只可爱的鼠鼠……或者不可爱，但谁不喜欢鼠鼠呢？

[h2]RimWorld 1.7[/h2]
[b]无需另装声音框架。[/b]新装默认开启，在「Mod选项 → 鼠辈啁啾」里可以开关鼠族语音。想调音量、回应频率或关闭某个动作的叫声，可以选装 [url=https://steamcommunity.com/workshop/browse/?appid=294100&searchtext=Universal+Squeaker]Universal Squeaker[/url]（US）。

[b]装了 US 后，鼠鼠突然不叫了？[/b]
启用 US 后，独立开关会暂时停用。首次使用时，需要在 US 里手动分配声音包，鼠族才会发声。

[olist]
[*]在「鼠辈啁啾」里点[b]打开 Universal Squeaker 设置面板[/b]。也可以点主菜单的 [b]Universal Squeaker[/b] 或选项里的 [b]US 语音[/b]。
[*]在[b]声音包分配[/b]里搜索「鼠辈啁啾」。找到鼠族（Ratkin）对应的那一行，若未分配，点[b]分配[/b]。若已显示「已分配」，可跳过这一步。
[*]回到游戏，选中一名清醒、未倒地且受你控制的鼠族。还没听见？先检查 US 的播放开关和音量，再打开[b]为什么没响？[/b]，点[b]刷新[/b]查看记录。
[/olist]

无需重装或删除设置。停用 US 并重启游戏后，单装时的选择会恢复。

[h2]不同动作，各有节奏[/h2]
[list]
[*][b]日常与状态：[/b]Call、Eat、Sleep、Wounded。
[*][b]操作与移动：[/b]Select、Move、Draft、Undraft、Equip。
[*][b]生活与关系：[/b]Social、Joy、Work。
[*][b]危险与转折：[/b]Attack、MentalBreak、Death。
[/list]

在 RimWorld 1.7 中，幼年鼠族在选中、呼叫、社交、娱乐和移动时有自己的声音，其余动作由各年龄共用录音。开启彩蛋音效后，成年鼠族玩得开心时，偶尔会漏出一声格外圆润的神秘吱叫——大概是哪位远房毛球亲戚来串了门。

[h2]兼容性[/h2]
适用于 NewRatkinPlus，无需官方 DLC。依赖见本页 Steam 依赖栏。RimWorld 1.6 保留原有设置和第三方 VoicePack 支持，内置包改用校准录音并增加受伤叫声（各年龄共用录音，无娱乐彩蛋）。1.7 不读取旧设置或旧版第三方包。

[h2]下载、指南与反馈[/h2]
[list]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/releases]GitHub Releases[/url]
[*][url=https://github.com/Coahuilite/UniversalSqueaker/blob/main/docs/player-guide-zh.md]US 玩家指南与排障[/url]
[*][url=https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.8/docs/voice-packs-zh.md]语音包作者指南（中文）[/url]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/issues]GitHub Issues：问题反馈[/url]
[/list]

[h2]许可与音频权利[/h2]
模组代码采用 MPL-2.0。录音包括公共领域音频和来自 Freesound 的 CC0 素材。项目与贡献者对公共领域音频不主张版权或相关权利。录音来源、作者与许可说明见随包 Notices/AUDIO_RIGHTS.txt。RimWorld 原版资产不重新分发。

第三方 VoicePack 作者应为自己的音频、文本及其他内容声明适当许可，只发布有权分发的素材。

[i]要是鼠窝里偶尔传出几声格外圆润的响动，嘘——别给《仇恨吱书》添新页。[/i]
```

## English BBCode

```bbcode
[h2]⚠ AI-Generated Work Disclosure[/h2]
AI helps plan, program, and maintain this mod. A human maintainer reviews, tests, packages, and publishes it. The AI-assisted illustration of Rotty Milden in the settings panel is based on her NewRatkinPlus storyteller portrait. The item in her arms comes directly from that portrait.

[h1]Squeaky Ratkin[/h1]
[b]Mod version:[/b] 1.0.3
[b]Game version:[/b] RimWorld 1.6 / 1.7

It is not that Ratkin cannot speak.

Squeaky Ratkin adds optional, action-based sound feedback to NewRatkinPlus Ratkin. Eligible Ratkin may make short squeaks while calling, eating, moving, working, fighting, or resting. The mod does not alter their behavior, stats, or combat rules.

And here is an adorable little Ratkin... or perhaps not so adorable, but who does not like Ratkin?

[h2]RimWorld 1.7[/h2]
[b]Squeaky Ratkin works without a separate voice framework.[/b] Voices are on by default for new installs. You can turn them off in Mod options → Squeaky Ratkin. For volume, response frequency and individual action switches, you can also install [url=https://steamcommunity.com/workshop/browse/?appid=294100&searchtext=Universal+Squeaker]Universal Squeaker[/url] (US).

[b]Did your Ratkin go quiet after you enabled US?[/b]
US takes over voice management and disables the standalone switch. Your Ratkin stay silent until you assign their pack in US.

[olist]
[*]In Squeaky Ratkin settings, click [b]Open Universal Squeaker Settings Panel[/b]. You can also open [b]Universal Squeaker[/b] on the main menu or [b]US Voices[/b] in Options.
[*]Under [b]Voice packs[/b], search for [b]Squeaky Ratkin[/b]. If the Ratkin row is unassigned, click [b]Assign[/b]. If it already says [b]Assigned[/b], skip this step.
[*]In game, select an awake Ratkin colonist under your control who isn't downed. Still quiet? Check US playback and volume, then open [b]Why no sound?[/b] and click [b]Refresh[/b].
[/olist]

There’s no need to reinstall or delete your settings. Disabling US and restarting RimWorld restores your standalone choice.

[h2]Different actions, different rhythms[/h2]
[list]
[*][b]Daily life and condition:[/b] Call, Eat, Sleep, and Wounded.
[*][b]Commands and movement:[/b] Select, Move, Draft, Undraft, and Equip.
[*][b]Life and relationships:[/b] Social, Joy, and Work.
[*][b]Danger and turning points:[/b] Attack, MentalBreak, and Death.
[/list]

In RimWorld 1.7, young Ratkin have their own selection, call, social, recreation, and movement sounds. All ages share recordings for the other actions. With Easter eggs enabled, adult Ratkin at play may occasionally let out an unusually round, mysteriously upbeat wheek—perhaps a distant furry cousin stopped by.

[h2]Compatibility[/h2]
Made for NewRatkinPlus. All official DLC are optional. See the Steam dependency panel for requirements. RimWorld 1.6 retains the original settings and third-party VoicePack support. Its built-in pack now uses level-matched clips with more wounded sounds (shared across ages, no recreation Easter egg). RimWorld 1.7 ignores legacy settings and packs.

[h2]Downloads, guide, and feedback[/h2]
[list]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/releases]GitHub Releases[/url]
[*][url=https://github.com/Coahuilite/UniversalSqueaker/blob/main/docs/player-guide.md]US player guide and troubleshooting[/url]
[*][url=https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.8/docs/voice-packs-zh.md]Voice pack author guide (Chinese)[/url]
[*][url=https://github.com/Coahuilite/SqueakyRatkin/issues]GitHub Issues[/url]
[/list]

[h2]License and audio rights[/h2]
The code is licensed under MPL-2.0. Recordings include public-domain clips and CC0 material from Freesound. The project and contributors claim no copyright or related rights in the public-domain clips. See Notices/AUDIO_RIGHTS.txt in the package for sources, credits, and terms. RimWorld assets are not redistributed.

Third-party VoicePack authors should state appropriate licenses for their audio, text, and other content and distribute only material they have the right to share.

[i]Should an unusually round whistle echo from the burrow, keep quiet—no need to give The Book of Squeakudges another page.[/i]
```

## 文案状态

待维护者审阅和预览。按 Unicode 码点统计，LF 换行，去掉代码围栏和尾换行，中文正文 2041 字符，英文正文 4185 字符。
