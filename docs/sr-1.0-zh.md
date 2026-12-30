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

[1.7 工程](../Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj)提供 SR 产品版本。嵌入包取自 [Universal Squeaker v0.8.6](https://github.com/Coahuilite/UniversalSqueaker/releases/tag/v0.8.6)（`814ee1f`），包含 Framework 0.8.7、Bootstrap 1.0.0.0（协议 1）和配套源码 SDK。构建时按固定 SHA-256 校验 ZIP，再按清单核对 Framework 镜像。详见[接入指南](https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.6/docs/framework-sdk-zh.md)和[构建说明](../CONTRIBUTING.md#local-test-package--本地测试包)。

1.7 独立宿主 [`SqueakyRatkinModStandalone`](../Source/SqueakyRatkin.1.7/SqueakyRatkinModStandalone.cs) 通过原生 `ModSettings` 读写 `SqueakyRatkinSettingsStandalone`。设置文件与 1.6 分开，不迁移早期开发包的开关。只保存 `enabled`，缺省时开启，首次启动无需写文件。仅在允许编辑且 `Scribe.mode == LoadSaveMode.Inactive` 时写盘。SR 不读写 US 产品配置，不导入旧内核分配。启用官方 US 后，由 US 自行保存分配，SR 不读写独立开关。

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

- [LoadFolders.xml](../LoadFolders.xml) 始终挂载 `1.7/Content`。仅当 `coahuilite.universalsqueaker` 未启用时才挂载 `1.7/Standalone`。纯内容路径没有 C# 入口、引导器、候选、需求或委托。官方 US 即使未能启动，SR 也不另起服务。
- 独立运行时，SR 对 US 的静态引用仅有 `UniversalSqueaker.Bootstrap.dll`。`UsClient.cs`、`Configuration.cs`、`Observations.cs` 编入 `SqueakyRatkin.dll`。`UsFramework/Manifest.xml` 原样保留上游 `Candidate`，加入 SR 的 `Requirement`。Framework 采用首个公开的薄 SDK 基线，兼容范围为 `[0.8.7, 1.0.0)`。Bootstrap 按各宿主的需求选举，SR 不要求自己的候选胜出。
- 构造时直接调用 `UsHost.Attach(content)`，获准后立即订阅 `UsClient.OnCatalog`。按规范包 ID 和 `SR_OfficialExample_Race` 找到目录项。使用目录提供的目标地址和包键发布第一份 `UsSnapshot`，之后才能检查 `Ready`。不依赖加载队列次数，不轮询，不注册 Harmony 补丁。
- 开关只改本域的鼠族分配，开启时选择该键，关闭时提交空键列表。`Publish` 内部验证并应用快照，成功才改变偏好。失败保留原值。就绪且有写权时才允许操作。SR 没有接管第三方委托包的管理界面。
- 共存的独立宿主使用同代 Bootstrap。旧 Hosting、Authoring 和 UsKernel 不可与新宿主混载。升级时保留设置和目录名，整包替换旧文件。旧引导器先加载时，主菜单换语言可能仍需重启。
- 新录音按 CC0 筛选，保留作者、来源页与许可依据。试听候选与发行素材分开，保持 1.6 音源不变。
