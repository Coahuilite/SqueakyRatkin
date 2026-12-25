# 鼠辈啁啾 1.0.0 · RimWorld 1.7

本文记录 1.7 的接入合同。当前发布和实机证据见[维护状态](maintenance-status-zh.md)。0.3.x 的运行记录不能证明新版已经实现或通过验收。

## 玩家体验

SR 是 Universal Squeaker（US）的语音内容包。保留 `coahuilite.squeakyratkin`、`SqueakyRatkin` 和鼠族目标 `Ratkin`。RimWorld 1.6 冻结。1.7 不加载旧版 SR 的运行时、补丁、设置页或诊断，不兼容旧第三方 VoicePack。卸载不在游戏存档中留下永久状态。

| 玩家操作 | 预期结果 |
| --- | --- |
| 启用鼠族和必要依赖，单装 SR，无官方 DLC | 无需打开设置。首次选中符合发声条件的鼠族时，能听到 SR 录音 |
| 关闭唯一的开关，重启游戏 | SR 的包保持关闭。再次勾选后恢复。其他宿主的包不受影响 |
| 官方 US 接管 | SR 设置入口消失。SR 作为普通语音包，由 US 管理分配。SR 不写官方选择，不另行发声 |
| 在 US 中更改分配，再移除 US 并重启 | 恢复 SR 独立开关原值。此前从未独立使用时默认开启 |
| 在已有存档添加、移除 SR | 可继续读档。旧版设置不自动导入，也不覆盖旧文件 |

## 实现与配置

[1.7 工程](../Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj)提供产品版本，构建时获取并校验官方 Framework v0.8.2。单装时 [RatkinVoiceMod](../Source/SqueakyRatkin.1.7/RatkinVoiceMod.cs) 在 US 完成原生音频解析的回调之后应用偏好，使用独立的 RimWorld 设置身份。SR 只保存 `enabled`，默认值可由游戏省略。US 在自己的配置中保存实际包分配。官方管理器和嵌入宿主的分配各自独立。

[鼠族语音声明](../1.7/Content/Defs/RatkinVoice.xml)使用 US 语音包格式。1.6 继续从旧模板生成打包镜像。1.7 仅从 [Audio/1.7](../Audio/1.7/) 装配通过审听的 Ogg Vorbis，选段来源见[随包权利说明](../1.7/AUDIO_RIGHTS.txt)。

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
- 当前共有 52 条录音。音量按动作校准，原生 SoundDef 继续使用相同的音量、音高和听距范围。

## 接入边界

- 使用[公开嵌入协议](https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.2/docs/voice-packs-zh.md)与[宿主示例](https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.2/docs/examples/EmbeddedHost.cs)。随包提供同批 Framework，保留嵌入清单。官方 US 可选。仅引用 Authoring 和 Hosting，无需修改 US。
- [LoadFolders.xml](../LoadFolders.xml) 始终挂载 `1.7/Content` 的语音声明和录音。仅当 `coahuilite.universalsqueaker` 未启用时才挂载 `1.7` 的程序集、内核和设置翻译。这样官方 US 启用时只发现自己的框架，避免两个发行批次的 Authoring 或 Hosting 在绑定前触发 `DiscoveryBuildConflict`。若官方 US 启动失败，SR 也不会另起服务。
- 包名仅用于选择加载目录。独立宿主运行时调用 `UsHost.Attach(content)`，仍以 `IsAccepted`、`IsManaged` 和 `CanWriteSettings` 判断能否应用偏好。
- SR 仅在独立模式保存一个布尔偏好 `enabled`，缺省为 `true`。服务已接纳、就绪且可写时，在游戏线程通过 `UsHostPacks.SetEnabled` 同步自己的包。偏好改变时再次同步。未分配和主动关闭都可能读作 `Disabled`，所以不从分配结果推断首次启动。无需首次运行标记。
- 拒绝接入或暂不可写时不越权、不启动第二套服务。排队不代表已经保存或生效。用实际发声和重启后的选择验收。SR 不自建动作、调音、分配或诊断功能。
- 新录音按 CC0 筛选，保留作者、来源页与许可依据。试听候选与发行素材分开，保持 1.6 音源不变。
