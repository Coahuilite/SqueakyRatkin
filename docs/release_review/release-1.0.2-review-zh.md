# Squeaky Ratkin 1.0.2 发布记录

GitHub 于 2027-01-01 07:38 UTC+8 发布正式版。维护者随后确认 Steam 工坊更新上传成功。

| 项目 | 结果 |
| --- | --- |
| 源码 | [PR #48](https://github.com/Coahuilite/SqueakyRatkin/pull/48) 从 1.0.x 压缩合入 main。标签 [v1.0.2](https://github.com/Coahuilite/SqueakyRatkin/releases/tag/v1.0.2) 指向 57e8a6ead0664f094e1f4d8abc53381bbe677d5b，文件树与验收候选 16117b741833 一致。 |
| 自动检查 | [版本分支](https://github.com/Coahuilite/SqueakyRatkin/actions/runs/53014428057)、[PR](https://github.com/Coahuilite/SqueakyRatkin/actions/runs/53055774321)、[main](https://github.com/Coahuilite/SqueakyRatkin/actions/runs/53056085953) 与 [Release](https://github.com/Coahuilite/SqueakyRatkin/actions/runs/53056424598) 均通过。Release 已验证标签、两个游戏版本、目录与 ZIP、完整历史隐私。 |
| GitHub 资产 | 重新下载 [SqueakyRatkin-v1.0.2.zip](https://github.com/Coahuilite/SqueakyRatkin/releases/download/v1.0.2/SqueakyRatkin-v1.0.2.zip)，3,157,674 字节，SHA-256 为 3C25F317BE4B6FA8E78071BA0E9C5AEC36C19B883C5FC8AFCEFC064C7C46D65E，与 GitHub 资产摘要一致。 |
| 发行目录 | 79 个文件，共 3,793,421 字节，与 main 构建产物逐文件一致。version.txt 记录 SqueakyRatkin 1.0.2、build=release、commit=57e8a6ead066。两份 1.7 宿主产品版本均为 v1.0.2+57e8a6ead066。 |
| 本机验证 | 候选执行 verify-local.ps1、pack-release.ps1、check-pack-readiness.ps1 和完整历史隐私检查通过。正式标签推送前再次通过 privacy-audit.ps1 -FullHistory -PrePush 和自动钩子，沿用 76 条既有历史例外。 |
| 实机范围 | 在 RimWorld 1.7.5041 rev1065 静音运行英文候选。单装开关及恢复、US 0.8.7 接管、窗口跳转、搜索和已有分配均符合预期。对照组复现翻译和快捷键警告。中文实机使用开发包。 |
| 差异 | 与英文实测候选相比，正式包仅版本文件和两份 1.7 宿主 DLL 变化。排除提交标识、PE 时间戳与 MVID 后宿主逐字节一致。1.6 和共用音频与 GitHub 1.0.1 一致。 |
| Workshop | 隔离上传副本除条目标识外与正式资产一致。维护者已确认上传完成。2027-01-01 复核时，中英文维护稿与上传用 BBCode 一致。去掉排版标记和空白后，两种语言各 33 行正文均能在对应语言的公开页面中找到。未逐项核对链接地址、视觉排版和 Change Notes。 |
| 待核实 | 未重跑正式 ZIP 的中文界面、1.6 客户端和有声试听。工坊文案已注明罗蒂手持物来自 NewRatkinPlus 原图，素材分发许可记录尚未核实。 |

## 程序集

| 文件 | 文件版本 | SHA-256 |
| --- | --- | --- |
| 1.6/Assemblies/SqueakyRatkin.dll | 0.3.4.0 | 0888DD6B78980341FE37E932E21C1D2C7BFD8155ED291965EA0E20E13611D545 |
| 1.7/Managed/Assemblies/SqueakyRatkin.Managed.dll | 1.0.2.0 | 3D5D33C46819B3BFBB66EE3BB589E005BB1A5FDD06B1A2E7FFE19DE64C99C6A9 |
| 1.7/Standalone/Assemblies/SqueakyRatkin.dll | 1.0.2.0 | D6ED5C924C1BC0E147274643A45226228EF23DA6F3382C9431368D25122F6255 |
| 1.7/Standalone/Assemblies/UniversalSqueaker.Bootstrap.dll | 1.0.0.0 | 6E88A1CA259543D422B9767E4D39CD3E71B09D803410996FF6D4FBD5BA8FE4BC |
| 1.7/Standalone/UsFramework/UniversalSqueaker.Framework.dll | 0.8.7.0 | 099223534296D7882AB173C2C108A766912220F5DBABDB785C56CFB1AC058B19 |
