# Squeaky Ratkin · 鼠辈啁啾

**English** | [中文](./README.zh-CN.md)

Squeaky Ratkin gives NewRatkinPlus Ratkin short squeaks when you select them, send them to work or draft them. Enable Harmony, Humanoid Alien Races, NewRatkinPlus and Squeaky Ratkin. No official DLC is required.

## RimWorld 1.7

The pack includes 52 Ogg files. Young Ratkin have distinct selection, call, social, recreation and movement sounds. Other actions share recordings across ages. See the [recording credits](Notices/AUDIO_RIGHTS.txt).

- **Standalone** — The bundled Universal Squeaker (US) framework plays Ratkin voices by default on a fresh install. In Mod options, open **Squeaky Ratkin** and clear **Enable Ratkin voices** to turn it off.
- **With Universal Squeaker** — The standalone switch is disabled. Choose **Open Universal Squeaker Settings Panel** in Squeaky Ratkin settings. In **Voice packs**, search for **Ratkin** and click **Assign** beside **Squeaky Ratkin**. Disabling US and restarting restores your standalone preference.
- **Upgrading** — For manual installs, replace the entire SR folder. Merging folders can leave duplicate voice definitions. Keep your settings. Legacy SR settings and third-party VoicePacks are no longer read on 1.7. For new packs see the [US author guide](https://github.com/Coahuilite/UniversalSqueaker/blob/v0.8.6/docs/voice-packs-zh.md). SR has no separate tuning or diagnostics panel on 1.7.

## RimWorld 1.6

The 0.3.4 runtime retains its settings, diagnostics and [third-party VoicePack support](.github/skills/squeaky-voicepack-authoring/SKILL.md). Its 15 built-in actions use 45 level-matched clips, including four additional wounded sounds. All ages share the same sounds on 1.6. The recreation Easter egg is exclusive to 1.7.

## Installation and development

Install the packaged `SqueakyRatkin` folder in `RimWorld/Mods/` or subscribe through the Workshop. Both channels use the same release folder. Build a package before testing a source checkout.

The RimWorld 1.7 standalone host uses the SDK and Framework from the [Universal Squeaker v0.8.8 release](https://github.com/Coahuilite/UniversalSqueaker/releases/tag/v0.8.8). Import the pinned framework ZIP first, then run `pwsh -File scripts/verify-local.ps1 -PackDev` to run the checks and build a local package in `dist/dev/SqueakyRatkin/`. See [build and offline instructions](CONTRIBUTING.md#local-test-package--本地测试包) and [validation status](docs/maintenance-status-zh.md).

Code is licensed under [MPL-2.0](LICENSE). See the [US notice](Notices/UniversalSqueaker-NOTICE.txt) and the [audio rights and credits](Notices/AUDIO_RIGHTS.txt). RimWorld assets are not redistributed.
