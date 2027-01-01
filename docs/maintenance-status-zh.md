# SR 维护状态与待裁决

> [SR 1.0.x 合同](sr-1.0-zh.md)另列。本文记录版本状态、待决项和证据边界。历史取舍从 Git 追溯。长期约束见 [架构合同](project-architecture-contract.md)、[设置合同](settings-ui-product-contract-zh.md) 和 [日志协议](logging-protocol.md)。发布步骤见 [runbook](release-runbook-zh.md)。

## 1.0.3 独立宿主修复候选

1.7 单装随包提供 Framework 0.8.8。官方 US 启用时不加载这份副本，需更新官方 US。今后遇到框架修复，分别检查两种模式实际加载的版本。验证持续静音时，在隔离环境延后原生音频池就绪，开局前只恢复原生资源，再核对独立开关、绑定和幼年选中声候选。正常冷启动无法覆盖首次绑定被拒后的恢复。

## 1.0.2 已发布至 GitHub 和 Steam

[正式资产与实机核对记录](release_review/release-1.0.2-review-zh.md)已归档。维护者已确认 Steam 上传成功。工坊中英正文已与[维护稿](steam-workshop-page-copy-draft.md)核对。更新说明与正文分开维护。

### 待核实

- 维护者尚未单独记录 1.0.2 正式包的中文界面、1.6 客户端与有声试听。历史验证范围见下文。
- 核实设置页插图中原版手持物的分发许可记录。
- 遇到已分配却无声的反馈，先区分独立模式与官方 US 管理模式。记录实际加载的 Framework 版本、首条 `audio.binding.rejected` 及之前的音频加载错误，分享前隐去个人路径。单个声音被拒绝不能确定整个声音包失效。

### 可选维护

- 下次调整录音时，可评估是否为[攻击与受伤共用的录音](sr-1.0-zh.md#共享音频)增加独立素材。
- 下次维护工作流时，检查构建与发布所用 GitHub Actions 的运行时版本。

## 历史发布与实测

### 1.0.1 已发布

[1.0.1](https://github.com/Coahuilite/SqueakyRatkin/releases/tag/v1.0.1) 已由 [PR #47](https://github.com/Coahuilite/SqueakyRatkin/pull/47) 合入主线。为修复 1.7 单装时模组选项文字消失的问题，该版固定至公开的 [Universal Squeaker v0.8.7](https://github.com/Coahuilite/UniversalSqueaker/releases/tag/v0.8.7)（`3c25fd8`）交付的 `UniversalSqueaker.Framework.zip`（SHA-256 `8547c4d8...`），检查 `UsClient.Resolve` 禁止内联，保留实时写权判断。Framework 仍为 0.8.7，Bootstrap 1.0.0.0（`6e88a1ca...`）逐字节不变。

[问题 #46](https://github.com/Coahuilite/SqueakyRatkin/issues/46) 的打包调整让两个版本共用 [Common 音频](sr-1.0-zh.md#共享音频)。1.6 C# 保持冻结，内置包使用 45 条校准录音。1.7 保留 52 个文件及原动作映射。两个渠道复用同一发行目录。

<a name="待验收"></a>

#### 2026-12-31 · 1.0.1 实机 UI 与双序联测

RW Harness M2 Alpha 在 RimWorld 1.7.5041 rev1065（`--audio null`）上完成 4 轮隔离实机验证（单装 1.0.1 开关/悬停/重开与完整重启读回、`US 0.8.7 + SR 1.0.1 + MK 0.1` 正序与反序加载）：

- 1.7 单装下连续切换开关并反复悬停、重开与重启，ModIcon 与 `"Squeaky Ratkin"` 标题均持久清晰未丢失，设置 XML 正确落盘与读回。
- 1.7 启用官方 US 时（正序与反序），仅由 US 承载 Bootstrap 与 Framework，SR 以纯内容交接且无重复独立设置项，US/SR/MK 均 0 告警、0 错误。
- 本轮未覆盖扬声器有声抽听与 RimWorld 1.6 客户端实机（1.6 已通过 4 套离线 harness、挂载视图与 45 条音频门禁）。

### 1.0.0 发布前验收

RimWorld 1.7 的[独立宿主](sr-1.0-zh.md#接入边界)采用 [Universal Squeaker v0.8.6](https://github.com/Coahuilite/UniversalSqueaker/releases/tag/v0.8.6)（`814ee1f`）正式交付的 Framework 0.8.7、Bootstrap 1.0.0.0（协议 1）和薄 SDK。独立宿主要求 Framework `[0.8.7, 1.0.0)`。启用官方 US 时，SR 只提供语音内容。1.6 沿用冻结的 0.3.4 实现和录音。

#### 2026-12-30 · 双轮隔离冷启动

RW Harness M2 Alpha 在 RimWorld 1.7.5041 rev1065 上对 SR 1.0.0（`377a7fa`）进行两轮隔离冷启动。两轮均启用 Harmony、Core、HAR、Ancot Library、NewRatkinPlus 和 Kiiro Race，均返回 `exitCode=0`、`stderr=0`。使用 `--audio null`，仅核对启动、组件挂载与运行域状态。

| 组合 | 实测结果 |
| --- | --- |
| 单装 SR 1.0.0，无官方 US | `SqueakyRatkinModStandalone` 独立引导 Bootstrap 1.0.0.0（SHA-256 前缀 `6e88a1ca`）与 Framework 0.8.7（`5e812bbc`，`range=[0.8.7,1.0.0)`）。`Ratkin` 自动挂载语音组件，独立域 `coahuilite.squeakyratkin` 为 `ready=True`。SR 和 US 均无警告或错误。仅见 NewRatkinPlus 因缺少 Royalty DLC 产生的 3 条既有补丁错误。 |
| US v0.8.6 + SR 1.0.0 + MK 0.1 | 仅官方 US 载入 Bootstrap 与 Framework 0.8.7。SR 按 `LoadFolders.xml` 仅加载内容，未挂载独立宿主或第二份 Bootstrap。`Ratkin` 和 `Kiiro_Race` 均自动挂载语音组件。官方域 `coahuilite.universalsqueaker` 为 `ready=True`，成员包含 `coahuilite.squeakyratkin`、`coahuilite.universalsqueaker` 和 `saryaki.meowingkiiro`。US、SR、MK 均无新增警告或错误。 |

#### 2026-12-30 至 2026-12-31 · 维护者有声试听

维护者使用 US v0.8.6、SR 1.0.0 和 MK 0.1 三件套候选包，通过真实音频输出确认 **SR 1.0.0 发声正常**，已批准进入 `v1.0.0` 发布流程。结论限于实际试听的场景，尚无全部 15 个动作逐项触发或所有 DLC 组合的验证记录。GitHub 与 Steam 的发布结果待核验。

### 历史实测边界

此前的实测记录（见 `git show 08b1787:docs/maintenance-status-zh.md`）限于当时的开发包。RW Harness M2 Alpha 在 RimWorld 1.7.5041 rev1065 中观察到独立开关跨重启保留、官方 US 换序时只加载 SR 内容、移除 US 后恢复原开关，以及卸载 SR 后可以继续读档。其他宿主的选举结果仅适用于当时的版本范围，不覆盖本次 MK 联合验收。

旧宿主曾出现 `OfficialPairRejected`、`DiscoveryBuildConflict` 和 `ManagementUnavailable`。在程序集发现前通过条件挂载排除 SR 独立宿主后，原组合的这些错误消失。对照环境另有 Harmony 和 NewRatkinPlus 补丁报错。切换语言后出现的贴图缺失在去掉 SR 与 US 后仍可见，根因未确认。

维护者已审听通过 [1.7 分龄录音](sr-1.0-zh.md#动作分配)。52 条 Ogg Vorbis 解码后的最高真峰值为 −2.2 dBTP，与各动作目标的最大瞬时响度偏差为 0.4 LU。此前实机使用空音频设备，仅观察到声音事件，包括成年和幼年 Select、幼年 Move、共用 Draft 与 Wounded。未逐条验证随机录音或全部动作，无法据此判断实际游戏听感。

## 0.3.x 历史版本与渠道

| 面 | 当前口径 | 证据边界 |
| --- | --- | --- |
| 正式版本 | **0.3.4**：2026-10-14 已在 GitHub 与 Steam 发布；运行时行为不变 | 两个渠道的发布观察均见 [0.3.4 记录](release_review/release-0.3.4-review-zh.md)；Steam 玩家侧二进制未下载核验 |
| 维护版本 | **0.3.4-tagfix1**：GitHub prerelease 已发布；维护者报告已完成 Steam 工坊更新，无功能改动，支持 1.6 / 1.7 不变 | 沿用既有游戏验收，未进行本版本新游戏测试；agent 未独立观察 Steam 页面，详见 [本次记录](release_review/release-0.3.4-tagfix1-review-zh.md) |
| 游戏支持 | RimWorld **1.6 / 1.7**，显式共用根目录和 `1.6/` 内容；继续以 net472 / 1.6 引用编译 | 共享目录不代表逐功能、逐 DLC 或逐模组组合均已验收 |
| GitHub Release | **v0.3.4** 正式版与 **v0.3.4-tagfix1** prerelease 均已发布 | Release CI 与公开资产下载核验见 [本次记录](release_review/release-0.3.4-tagfix1-review-zh.md)；Release notes 由 GitHub 根据 PR 自动生成 |
| Steam 更新 | **0.3.4-tagfix1** 工坊更新由维护者报告已完成 | 本轮 agent 未检查公开页面版本、正文、Change Notes、标签或玩家侧二进制；旧 0.3.4 页面证据仍见其原发布记录 |
| 前一版本 | **0.3.3**；历史渠道证据见 [0.3.3 记录](release_review/release-0.3.3-review-zh.md) | 2026-09-19 的页面观察仅适用于当时版本 |
| Workshop 正文 | **0.3.4 历史稿**英文正文与当时草稿 LF/trim 后 4,505 字符逐字符一致；简中代表段落已公开核验 | 这些核验仅适用于 0.3.4。维护者报告已完成更新；当前稿与线上正文一致性未复核，游戏内 Update 不自动替换既有正文 |
| Workshop 标签 | 维护者报告已完成游戏内工坊更新 | agent 未独立检查公开标签；本轮无额外复核任务 |
| 更新说明 | 仅维护于 [英文 CHANGELOG](CHANGELOG.md) 与 [中文 CHANGELOG](CHANGELOG.zh-CN.md) | 不在页面草稿重复；发布时从对应版本条目取用 |
| 本地准备 | 0.3.4-tagfix1 Steam / GitHub 候选、readiness、main、Release 与 closeout CI 已通过 | 76 项历史债务仍存在；渠道状态与证据来源分别记录 |
| 分支规则 | 从 `main` 建每个 minor 的版本分支，经 PR 入受保护 `main`；不使用 `dev` | 不在文档追记移动的 HEAD、ahead 数或推定分支同步 |

0.3.3 撤回重发、R6 修正、资产核验及一次性的实机流程特例只在原发布记录中保留。0.3.1 没有独立正式发布记录；0.3.2 仅有 `v0.3.2-pre1`，相关功能随 0.3.3 正式发布。历史 CHANGELOG 正文与发布记录不重写。

## RimWorld 1.7 兼容性证据（0.3.x）

2026-10-13 的检查对象是 **Steam 0.3.3** 与 **RimWorld 1.7.4977 rev926 / Waylith**。维护者试玩未发现问题；只读日志检查确认两次会话均完成启动、读取原设置，并有 `Move`、`Call`、`Select` 成功派发，未发现 SR 警告或错误。仅记录归纳结论，不保存个人路径、日志原文或 pawn 数据。

1.7 源码核对确认所检查的 `SoundStarter.PlayOneShot`、`ResolvedGrain_Clip`、Selector、MentalState/MentalBreak、设置窗口及进食相关接口仍存在；加载器也允许向下选择版本目录。0.3.4 增加显式的 1.7 加载映射，无需复制内容或改变发声代码。

**维护者裁定（2026-10-13）**：0.3.4 本质上是 0.3.3 的版本号提升，运行时代码不变，允许沿用既有试玩与运行检查作为本次实机验收依据，不另设新包实机门；更新日志记录版本号提升、1.7 支持与维护者指定的庆祝句，中英同步，仅在两份 CHANGELOG 维护。这是验收依据的接受，不是一次新的 0.3.4 游戏启动记录。

**覆盖限制**：其余动作、Eat 三态、Remix、保存/读取、卸载和完整 DLC/模组组合未在 1.7 下逐项验收；1.6 的既有卸载安全证据不自动扩张为 1.7 全覆盖。未来如改动运行时行为，再按变化安排针对性验收。

## RimWorld 1.6 下的 0.3.4 验收

维护者于 2026-10-14 使用 Steam 0.3.4 在 RimWorld **1.6.4871** 测试，未发现问题。最新只读 `Player.log` 无 SR 失败；另有两条原版 `PrefsData` XML 未知窗口位置字段错误，来源未确认。游戏已切回 1.6。本次 1.7 证据仍仅为 1.7.4977 上运行 0.3.3；没有 0.3.4 的新 1.7 实测。

## 旧版遗留问题

| 项 | 当前边界 |
| --- | --- |
| 日志 R4/R5 | v1 `pawn` / `pawn_id` 已有字节锁；pawn label 与旧隐私禁令的冲突仍待裁决。编码不等于匿名化，未经裁决不改冻结协议 |
| 作者 ABI R3 | 字段 add-only、17 键 append-only、fail-closed 承诺有效；“首个携带 0.3.1 ABI 的发行版本”对应的精确 tag 仍未裁定 |
| 可观测性 | 日志 tier 折叠是否细分、Eat 的替代 Dev 面板仍未裁定；当前没有新增日志事件 |
| 低频实机回归 | 原有 Eat 三态、身份门余项和低频场景仍需按实际改动安排验收；不把历史待办改写为已测 |
| Workshop 旧置顶公告 | 0.3.4 中英正文与 Change Notes 当时已核验，旧公告是否仍存在尚未核实。 |

## 迁移与退役

SR 1.0.x 的目标见 [RimWorld 1.7 设计](sr-1.0-zh.md)。保留产品身份，冻结 1.6 C#。1.7 使用 US 公开嵌入方式，官方 US 可选。旧版独立发声、作者 ABI、设置与日志约束限于旧实现。当前待核实事项和历史实测边界见上文。

已核实的旧版本事实限于 1.6：comp 不进存档、缺依赖显示模组列表警告、重复 packageId 被忽略、重复 defName 会影响 PackKey。Kiiro 实验线已删除，未经作者许可不得发布或宣传其兼容内容。

## 历史隐私与证据

历史隐私债务沿用维护者已确认的方案 A（不重写 + known-debt 台账）；方案 B 草案不再维护。旧 revision/tag/命中统计不是当前盘点。扫描通过不等于任意个人信息均已排除，也不证明历史债务消失。

2026-10-14 扩展规则盘点：32 项既有例外加 44 项新增命中（7 项合成脱敏测试、37 项非个人安装路径或文档示例），按维护者“无个人特色则保持历史不变”的裁定登记为 76 项精确例外。既有债务中 25 项包含同一用户名排障目录；维护者已确认继续方案 A（不重写 + known-debt 台账），不把原值写回文档。当前树无隐私命中；此前 265 个可达 revision 与 62 个历史二进制 blob 已检查。PNG 视觉内容由人工与维护者确认；额外历史 PNG 是已停用宣传图，不随当前版本发布。

旧 Claim Pack 仅说明当时证据；其中的全量 CNF/OQ/GAP 编号不是当前任务清单。旧流程复盘与终审文档已按维护者确认删除，必要时可从 Git 历史查阅，不作为现行文档或证据入口。当前裁定优先，合同描述应保持的行为，源码记录实际实现，三者不一致时明确登记。
