# 贡献指南 · Contributing

For SR 1.0.0 on RimWorld 1.7, follow the [US consumer design](docs/sr-1.0-zh.md). For new audio, provide the source URL, creator and CC0 evidence. Keep review copies out of distribution. The 1.6 implementation and its audio baseline are frozen.

For 1.7, keep approved Ogg Vorbis files under `Audio/1.7/<Action>/` and the recording credits in `1.7/AUDIO_RIGHTS.txt`. Use separate folders for age variants and Easter eggs so a normal `AudioGrain_Folder` cannot draw from the wrong pool. Reuse an existing SoundDef when two actions share a clip. Check decoded peaks after encoding.

## Legacy 0.3.x reference

The audio and code notes below document the frozen 1.6 implementation. Its contracts are [`docs/project-architecture-contract.md`](./docs/project-architecture-contract.md), [`docs/settings-ui-product-contract-zh.md`](./docs/settings-ui-product-contract-zh.md), and the author guide [`.github/skills/squeaky-voicepack-authoring/SKILL.md`](./.github/skills/squeaky-voicepack-authoring/SKILL.md).

## Audio / 音频

The official Example has exactly one manually maintained source:
`Extras/SqueakyRatkinExampleVoices/1.6/Race/Sounds/coahuilite.squeakyratkin.examplevoices/SR_ExampleTemplate_Race/`.
Maintain its current 15-action/41-OGG reference baseline there only: Attack 3, Call 4, Death 2, Draft 3, Eat 2, Equip 2, Joy 3, MentalBreak 1, Move 3, Select 3, Sleep 3, Social 3, Undraft 3, Work 3, and Wounded 3. These counts are a current Example-audio reference, not the runtime ABI: 17 runtime actions are fixed, while `Crying`/`Giggling` deliberately have no built-in Example audio and default to silence unless a VoicePack declares them. Pack totals or per-action counts may vary. `scripts/stage-package.ps1` generates and verifies the built-in mirror. Do not submit a second main-mod audio source.

For a third-party pack, copy `Extras/SqueakyRatkinExampleVoices/`, replace its package identity, PackDefs, SoundDefs, metadata, and audio rights, then follow the author guide. Use `<lowercase packageId>/<PackDef.defName>/<Action>/` for every loaded audio root. The Template's Xenotype directory is TXT-only guidance; it is not an audio placeholder or a loadable pack. Never install or submit third-party custom audio inside the main mod directory.

The Example clips are public-domain material: the project and its contributors claim no copyright or related rights in them, and they may be used, copied, modified, and redistributed. See `AUDIO_RIGHTS.txt`; it does not warrant provenance or status in every jurisdiction. Contributors must provide audio they have the right to publish. Use mono OGG for the official Example (22050 Hz); a third-party pack may use supported real audio formats as documented by the guide.

## Code / 代码

1. Fork and clone the repository; branch from `main`. Maintainer development uses one branch per minor version, such as `0.3.x`.
2. Keep the No-DLC Core baseline, fixed 17-action ABI (with silent-by-default `Crying`/`Giggling`), XML-driven behavior, and VoicePack boundaries intact.
3. Use `SR_` for every Def; C# classes use namespace isolation. Localize player-facing strings in English and Simplified Chinese.
4. Verify the build:

   ```text
   dotnet build Source/SqueakyRatkin/SqueakyRatkin.csproj
   ```

5. Submit a PR to `main` with the change, rationale, and relevant verification. Do not bundle vanilla assets; reference them only by Def/path.

## Local test package / 本地测试包

Use PowerShell 7, Git and the .NET 10 SDK. Run the following command from the repository root.

```powershell
pwsh scripts/verify-local.ps1 -PackDev
```

Copy `dist/dev/SqueakyRatkin/` to your test installation. For subsequent builds without the full checks, use `pwsh scripts/build-dev.ps1`.

The 1.7 host embeds Framework 0.8.7 from [Universal Squeaker v0.8.6](https://github.com/Coahuilite/UniversalSqueaker/releases/tag/v0.8.6) (commit `814ee1f`). It references Bootstrap 1.0.0.0, compiles the three SDK sources into `SqueakyRatkin.dll` and adds its own protocol 1 requirement to the supplied manifest.

`verify-local.ps1`, `build-dev.ps1` and `build-steam.ps1` prepare the same archive as CI. They reuse a verified copy in `dist/framework/v0.8.6/UniversalSqueaker.Framework.zip` or download [UniversalSqueaker.Framework.zip](https://github.com/Coahuilite/UniversalSqueaker/releases/download/v0.8.6/UniversalSqueaker.Framework.zip). The cache script and the [1.7 project](Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj) verify the pinned SHA-256.

For offline use, restore NuGet packages in advance. If you already have the official framework ZIP, supply its path to `-Archive`. This example reads it from the ignored `dist/` directory.

```powershell
pwsh scripts/prepare-us-framework.ps1 -Archive ./dist/UniversalSqueaker.Framework.zip
pwsh scripts/verify-local.ps1 -NoRestore -PackDev
```

The player download `UniversalSqueaker.zip` cannot be used for embedding. The `pack-*.ps1` scripts stage existing builds. Follow the [release runbook](docs/release-runbook-zh.md) for channel-specific builds. The 1.7 project's `<Version>` is the product version.

Code contributions are MPL-2.0. Use the current contracts and [maintenance status](docs/maintenance-status-zh.md) for implementation guidance. Consult release reviews for observations and Git history for earlier decisions. Follow the [project workflow](AGENTS.md) when recording changes.
