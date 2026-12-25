# Squeaky Ratkin · 鼠辈啁啾

**English** | [中文](./README.zh-CN.md)

Squeaky Ratkin gives NewRatkinPlus Ratkin short squeaks when you select them, send them to work or draft them. Enable Harmony, Humanoid Alien Races, NewRatkinPlus and Squeaky Ratkin. No official DLC is required.

## RimWorld 1.7

Young Ratkin have distinct selection, call, social, recreation and movement sounds. Other actions share recordings across ages. See the [recording credits](1.7/AUDIO_RIGHTS.txt).

- **Standalone** — The included Universal Squeaker (US) kernel enables the Ratkin pack on a fresh install. In Mod options, open **Squeaky Ratkin** and clear **Enable Ratkin voices** to turn it off.
- **With Universal Squeaker** — With US enabled, SR loads only the voice pack. Manage assignments in US. Removing US and restarting restores your standalone preference.
- **Upgrading** — For manual installs, replace the entire SR folder. Merging folders can leave duplicate voice definitions. Keep your settings. Legacy SR settings and third-party VoicePacks are no longer read on 1.7. For new packs see the [US author guide](https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.2/docs/voice-packs-zh.md). SR has no separate tuning or diagnostics panel on 1.7.

## RimWorld 1.6

The frozen 0.3.4 runtime retains its settings, diagnostics and VoicePack support. The [example template](Extras/SqueakyRatkinExampleVoices/README.md) and [legacy author guide](.github/skills/squeaky-voicepack-authoring/SKILL.md) apply only to this version.

## Installation and development

Install the packaged `SqueakyRatkin` folder in `RimWorld/Mods/` or subscribe through the Workshop. Source checkouts need packaging to populate the audio folders.

With PowerShell 7 and .NET 10 SDK, run `pwsh scripts/build-dev.ps1` to build both versions and stage `dist/dev/SqueakyRatkin/`. The first build fetches NuGet dependencies and checks the SHA256 of the official US Framework v0.8.2 archive. Use `pwsh scripts/verify-local.ps1 -PackDev` for local verification. Product version comes from [the 1.7 project](Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj). See [contributing](CONTRIBUTING.md) and [validation status](docs/maintenance-status-zh.md).

Code is licensed under [MPL-2.0](LICENSE). See the [US notice](1.7/UniversalSqueaker-NOTICE.txt) and the [rights and provenance of the public-domain recordings](Extras/SqueakyRatkinExampleVoices/AUDIO_RIGHTS.txt). RimWorld assets are not redistributed.
