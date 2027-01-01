# 贡献指南 · Contributing

For SR 1.0.x on RimWorld 1.7, follow the [US consumer design](docs/sr-1.0-zh.md). Keep the RimWorld 1.6 C# implementation at 0.3.4. Its [architecture](docs/project-architecture-contract.md), [settings](docs/settings-ui-product-contract-zh.md) and [VoicePack guide](.github/skills/squeaky-voicepack-authoring/SKILL.md) apply to 1.6.

## Audio / 音频

Maintain the built-in Ogg Vorbis files only in [Common/Sounds/coahuilite.squeakyratkin/SR_OfficialExample_Race/](Common/Sounds/coahuilite.squeakyratkin/SR_OfficialExample_Race/). Both versions load the same [20 SoundDefs](Common/Defs/SoundDefs/SR_OfficialSounds.xml). Target leaf folders so recursive loading keeps adult, juvenile and Easter egg clips separate. The 1.6 pack uses 45 of the 52 files across 15 actions. Its 17-action ABI still allows third-party packs to add `Crying` and `Giggling`.

For new clips, supply the creator, source URL and CC0 evidence in [Notices/AUDIO_RIGHTS.txt](Notices/AUDIO_RIGHTS.txt). Check decoded peaks and keep review copies out of distribution. Reuse a SoundDef where possible. The only permitted duplicate pair is `Attack/attack_02.ogg` and `Wounded/wounded_01.ogg`. Keep both paths.

For a third-party 1.6 pack, use [new-voicepack.ps1](scripts/new-voicepack.ps1) and the VoicePack guide. Keep custom audio in the author's own mod under `Sounds/<lowercase packageId>/<PackDef.defName>/<Action>/`. For 1.7 follow the [US pack guide](https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.6/docs/voice-packs-zh.md).

## Code / 代码

1. Branch from `main`. Maintainer development uses one branch per minor version, such as `1.0.x`.
2. Keep the no-DLC baseline. Prefix Def names with `SR_`, use the `SqueakyRatkin` namespace and localize player-facing strings in English and Simplified Chinese. Reference vanilla assets by Def or path.
3. Run `pwsh -File scripts/verify-local.ps1`. Include the rationale and verification results in your PR to `main`.

## Local test package / 本地测试包

Use PowerShell 7, Git and the .NET 10 SDK. The [1.7 project](Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj) sets the product version and pins the SHA-256 of `UniversalSqueaker.Framework.zip`. The host references Bootstrap 1.0.0.0, compiles three SDK sources into `SqueakyRatkin.dll` and adds a protocol 1 requirement for Framework `[0.8.7, 1.0.0)`.

The standalone host uses the published US v0.8.8 framework archive. To seed the cache, place the matching framework archive in the ignored `dist/` directory and run these commands from the repository root.

```powershell
pwsh -File scripts/prepare-us-framework.ps1 -Archive ./dist/UniversalSqueaker.Framework.zip
pwsh -File scripts/verify-local.ps1 -PackDev
```

Local builds and CI reuse `dist/framework/v0.8.8/UniversalSqueaker.Framework.zip` after verification. Without a valid cache or local import, preparation requests the [v0.8.8 framework asset](https://github.com/Coahuilite/UniversalSqueaker/releases/download/v0.8.8/UniversalSqueaker.Framework.zip). This requires a published asset matching the pin. The player ZIP cannot supply the SDK. For offline use also restore NuGet packages in advance and add `-NoRestore` to the verification command.

Copy `dist/dev/SqueakyRatkin/` to your test installation. For subsequent builds without the full checks, use `pwsh -File scripts/build-dev.ps1`. Follow the [release runbook](docs/release-runbook-zh.md) for the single package shared by Steam and GitHub.

Code contributions are MPL-2.0. Consult the [maintenance status](docs/maintenance-status-zh.md) for evidence and the [project workflow](AGENTS.md) when recording changes.
