# 鼠辈啁啾 1.0.x · RimWorld 1.7

本文记录 1.7 的接入合同及 1.0.1 起两版共用的音频。当前发布和实机证据见[维护状态](maintenance-status-zh.md)。0.3.x 的运行记录不能证明新版已经实现或通过验收。

## 玩家体验

SR 是 Universal Squeaker（US）的语音内容包。保留 `coahuilite.squeakyratkin`、`SqueakyRatkin` 和鼠族目标 `Ratkin`。RimWorld 1.6 的 C# 实现冻结在 0.3.4。1.7 不加载旧版 SR 的运行时、补丁、设置页或诊断，不兼容旧第三方 VoicePack。卸载不在游戏存档中留下永久状态。

| 玩家操作 | 预期结果 |
| --- | --- |
| 启用鼠族和必要依赖，单装 SR，无官方 DLC | 无需打开设置。首次选中符合发声条件的鼠族时，能听到 SR 录音 |
| 关闭唯一的开关，重启游戏 | SR 的包保持关闭。再次勾选后恢复。其他宿主的包不受影响 |
| 官方 US 接管 | SR 设置页禁用独立开关，提供「打开 Universal Squeaker 设置面板」按钮和手动分配说明。US 管理分配，SR 不写官方选择，不另行发声 |
| 在 US 中更改分配，再移除 US 并重启 | 恢复 SR 独立开关原值。此前从未独立使用时默认开启 |
| 在已有存档添加、移除 SR | 可继续读档。旧版设置不自动导入，也不覆盖旧文件 |

两个模式共用[设置页布局](../Source/SqueakyRatkin.1.7/VoiceSettingsView.cs)。罗蒂和头顶的小白鼠向左指，罗蒂指尖与纵向居中的按钮对齐。单装时按钮在创意工坊搜索 Universal Squeaker，接管时直接打开其设置面板。插图缺失时仍保留文字和按钮，不弹窗。

单装页优先展示可用的语音开关及其状态，US 标为可选。接管页先标明管理方，停用的独立开关不显示红叉，以免被误读为当前语音状态。按钮下按操作顺序突出搜索词和「分配」。SR 不查询 US 分配记录，已分配的玩家可跳过提示。恢复独立设置的说明放在操作区外。

[引导插图](../1.7/Textures/UI/SqueakyRatkin/RottyPointing.png)以 Ratkin 的叙事者 Rotty Milden 为原型重绘。手持物直接取自 Ratkin 的 `Storyteller/RK_STORY.png`，保留原有轮廓和明暗。替换插图时按指尖相对画布高度校准 `FingerY`。

## 实现与配置

[1.7 工程](../Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj)提供 SR 产品版本。1.0.3 的独立宿主使用 Universal Squeaker v0.8.8 发布包。Framework 0.8.8 会在启动收尾、开局和读档时复查此前被拒绝的音效，恢复已就绪的播放候选。Bootstrap 仍为 1.0.0.0（协议 1）。按工程固定的 SHA-256 校验框架 ZIP，按清单核对 Framework 镜像。详见[构建说明](../CONTRIBUTING.md#local-test-package--本地测试包)。

.NET 10 的动态 PGO 可能将 `SettingsCategory → CanEdit → UsClient.CanWrite` 内联到游戏程序集，使 `UsHostBinding.Resolve` 识别错调用方，导致设置入口文字消失。新版 SDK 将所有绑定查询集中到禁止内联的 `UsClient.Resolve`。每次显示、操作和保存仍取当前写权，撤权后立即停止编辑。

1.7 独立宿主 [`SqueakyRatkinModStandalone`](../Source/SqueakyRatkin.1.7/SqueakyRatkinModStandalone.cs) 通过原生 `ModSettings` 读写 `SqueakyRatkinSettingsStandalone`。设置文件与 1.6 分开，不迁移早期开发包的开关。只保存 `enabled`，缺省时开启，首次启动无需写文件。仅在允许编辑且 `Scribe.mode == LoadSaveMode.Inactive` 时写盘。SR 不读写 US 产品配置，不导入旧内核分配。启用官方 US 后，由 US 自行保存分配，SR 不读写独立开关。

## 共享音频

[LoadFolders.xml](../LoadFolders.xml) 按以下顺序挂载目录。启用官方 US 时跳过 1.7 的独立宿主。

| 版本和模式 | 目录 |
| --- | --- |
| 1.6 | `/`、`Common`、`1.6` |
| 1.7 交接 | `/`、`Common`、`1.7/Managed`、`1.7` |
| 1.7 独立宿主 | `/`、`Common`、`1.7/Standalone`、`1.7` |

两个版本共用 [20 个 SoundDef](../Common/Defs/SoundDefs/SR_OfficialSounds.xml) 和 [52 个 Ogg Vorbis 文件](../Common/Sounds/coahuilite.squeakyratkin/SR_OfficialExample_Race/)。`Attack/attack_02.ogg` 和 `Wounded/wounded_01.ogg` 使用相同录音，保留两个动作路径。来源见[随包权利说明](../Notices/AUDIO_RIGHTS.txt)。

- [1.6 内置包](../1.6/Defs/SoundDefs/SqueakyRatkin_OfficialExample_Race.xml)的 15 个基本动作可选 45 条录音，含原 41 条的校准版和 4 条新增受伤叫声。`Call`、`Select`、`Move`、`Social`、`Joy` 只引用指向 `Adult` 叶目录的 SoundDef，避免 `AudioGrain_Folder` 递归读入幼年录音或彩蛋。各年龄使用相同录音。原版 fallback 和第三方 VoicePack 机制不变。
- [1.7 语音声明](../1.7/Defs/RatkinVoice.xml)仅定义 `UsVoicePackDef`，沿用以下分龄和动作映射。

## 动作分配

US 根据游戏提供的年龄选择变体。幼年涵盖 `Baby`、`Toddler` 和 `Child`。下表规定某动作已经触发时可用的录音，不改变触发条件。沿用 US 的年龄调制与动作控制。

| 动作 | 成年 Adult | 幼年 |
| --- | --- | --- |
| Select 选中 | select_01–03 | Y01、N01、N05 |
| Call 呼叫 | call_01–04 | Y03 |
| Social 社交 | social_01–03 | Y02、Y03 等权 |
| Joy 娱乐 | joy_01–03，另有彩蛋 S04 | Y02 |
| Move 移动 | move_01–03 | Y04 |

- `Wounded` 共用 wounded_01–03、S03、S10、N08、N11。wounded_03 缩短尾音，attack_03 保持原有音形。
- `Attack`、`Death`、`Draft`、`Eat`、`Equip`、`MentalBreak`、`Sleep`、`Undraft`、`Work` 也使用各自的全年龄组。没有为幼年另加行为或开关。
- S04 单独存放，仅在 US 允许彩蛋时进入成年娱乐抽选，变体权重 0.05，普通组权重 1。默认关闭。幼年短音 Y04 用于移动回应。Y02、Y03 各自只存一份，社交复用它们的 SoundDef。长母段 S01 不随包分发。
- 音量按动作校准，原生 SoundDef 继续使用相同的音量、音高和听距范围。

## 接入边界

- 当 `coahuilite.universalsqueaker` 启用时，语音包由 US 管理，简中名称同时保留英文检索词。独立宿主不加载。[只读设置入口](../Source/SqueakyRatkin.Managed/SqueakyRatkinModManaged.cs) 通过游戏的 `Dialog_ModSettings` 打开官方 US，不加载自带引导器、候选或 SDK，不读写独立开关或官方偏好。找不到可用的 US 入口时给出页内提示。官方 US 即使未能启动，SR 也不另起服务。
- 独立运行时，SR 对 US 的静态引用仅有 `UniversalSqueaker.Bootstrap.dll`。`UsClient.cs`、`Configuration.cs`、`Observations.cs` 编入 `SqueakyRatkin.dll`。`UsFramework/Manifest.xml` 原样保留上游 `Candidate`，加入 SR 的 `Requirement`。Framework 采用首个公开的薄 SDK 基线，兼容范围为 `[0.8.7, 1.0.0)`。Bootstrap 按各宿主的需求选举，SR 不要求自己的候选胜出。排查静音时核对实际加载的版本，旧版 0.8.7 缺少上述恢复逻辑。
- 独立宿主构造时直接调用 `UsHost.Attach(content)`，获准后订阅 `UsClient.OnCatalog`。订阅异常留在宿主内处理，收到目录后按包 ID 和 `SR_OfficialExample_Race` 查找语音包。找不到时只警告一次 `VoicePackMissing`。使用目录提供的目标地址和包键发布第一份 `UsSnapshot`，之后才能检查 `Ready`。不依赖加载队列次数，不轮询，不注册 Harmony 补丁。
- 开关只改本域的鼠族分配，开启时选择该键，关闭时提交空键列表。`Publish` 内部验证并应用快照，成功才改变偏好。失败保留原值。就绪且有写权时才允许操作。SR 没有接管第三方委托包的管理界面。
- 共存的独立宿主使用同代 Bootstrap。旧 Hosting、Authoring 和 UsKernel 不可与新宿主混载。升级时保留设置和目录名，整包替换旧文件。旧引导器先加载时，主菜单换语言可能仍需重启。
- 新录音按 CC0 筛选，保留作者、来源页与许可依据。试听候选与发行素材分开。
