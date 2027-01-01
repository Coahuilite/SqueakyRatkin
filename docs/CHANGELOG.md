# Changelog

Keep Unreleased first and preserve the existing published entries, newest first. Replace the Unreleased heading with the actual UTC+8 release time when publishing and keep both languages synchronized. Later Workshop updates are not an Initial Workshop Upload.

## [Unreleased] Version 1.0.3

- Fixed a RimWorld 1.7 issue where Ratkin could stay silent if their sounds finished loading late. Standalone players can update Squeaky Ratkin and restart the game. Your voice switch setting is preserved.
- If Universal Squeaker manages your voices, update it to 0.8.8 or later as well. Existing assignments are preserved. RimWorld 1.6 is unchanged.

## [2027-01-01 07:38 UTC+8] Version 1.0.2

- On RimWorld 1.7, you can now open Universal Squeaker (US) settings directly from Squeaky Ratkin when US is enabled. Search for **Squeaky Ratkin** in **Voice packs**. If the Ratkin row is unassigned, click **Assign**.
- Playing standalone? The voice switch still works on its own. The optional Workshop button helps you find Universal Squeaker.
- In Simplified Chinese, you can search for either **鼠辈啁啾** or **Squeaky Ratkin**. This update keeps existing assignments, recordings, playback rules and RimWorld 1.6 behavior unchanged.

## [2026-12-31 02:50 UTC+8] Version 1.0.1

- Fixed an issue that could leave the Squeaky Ratkin entry blank in Mod options on standalone RimWorld 1.7 installs.
- RimWorld 1.6 retains the 0.3.4 runtime, settings and third-party VoicePack support. Its built-in pack now uses 45 level-matched clips, including four new wounded sounds. All ages share the same clips, with no recreation Easter egg.
- Both game versions share one set of audio files. Age and action mappings on 1.7 are unchanged. GitHub and Steam use the same release folder. For manual upgrades, replace the entire folder and keep your settings.

## [2026-12-31 00:25 UTC+8] Version 1.0.0

- On RimWorld 1.7, fresh standalone installs play Ratkin voices by default. One checkbox turns the pack on or off.
- When Universal Squeaker is enabled, SR loads only the voice pack so its bundled framework cannot conflict with US. Manage assignments in US. Removing US restores the standalone preference on restart.
- Standalone SR now shares the US Bootstrap with compatible embedded hosts. For a manual upgrade, replace the entire SR folder and keep its name and your settings.
- RimWorld 1.7 retires the old SR voice engine, settings pages, diagnostics and third-party VoicePack format. Legacy settings remain untouched.
- On 1.7, young Ratkin have separate clips for selection, calls, social interactions, recreation and movement. Wounded Ratkin draw from an expanded pool. The recordings have been level-matched by action and the trailing noise in wounded_03 has been trimmed.
- RimWorld 1.6 keeps its 0.3.4 runtime and original recordings.

## [2026-10-14 19:50 UTC+8] Version 0.3.4-tagfix1

- Released solely to update Steam Workshop tags. No gameplay changes.

## [2026-10-14 18:04 UTC+8] Version 0.3.4

- Version bumped to 0.3.4.
- Added support for RimWorld 1.7.

Tynan's modpocalypse couldn't stop the Ratkin from squeaking!

## [2026-09-19 17:26 UTC+8] Version 0.3.3

Race-declared, age-aware VoicePacks; player-triggered voices are limited to controllable, responsive pawns; the author XML contract is frozen and ships with a scaffold + self-contained guide; eating and drug squeaks gain two-level granularity controls.

### Added
- VoicePacks now declare the exact race they serve and only play for that race.
- Per-age voice variants (`Baby`/`Toddler`/`Child`/`Adult`) and per-action pack fallbacks.
- `Crying`/`Giggling` voice entries for Biotech babies (silent unless a pack provides clips).
- Author tooling: `new-voicepack.ps1` scaffold and a self-contained author guide (also usable as an AI skill).
- New setting "Only squeak while actually eating (gaining nutrition)", off by default: the whole eat trip still counts as `Eat` unless the player narrows it to moments of gaining nutrition (zero-nutrition drugs such as smokeleaf joints are excluded).
- New dependent option "Drug use", off by default and only available while the setting above is on: zero-nutrition drugs such as smokeleaf joints and flake then count as `Eat` too, judged at the vanilla chewing/igniting stage and falling back to the whole eat job if that stage cannot be identified.

### Changed
- Selecting a pawn only triggers the select squeak for player-controlled, awake, non-downed pawns; sleeping, mentally broken, hostile, or wild pawns stay silent.
- VoicePack XML is now a public stable contract: fields are add-only, the 17 action keys are append-only, and invalid packs fail closed; `IsEgg` is part of that contract.

### Notes
- The 0.3.1 snapshot and the 0.3.2 work were never released as a stable version; 0.3.2 shipped only as the GitHub prerelease `v0.3.2-pre1`, and its race routing, age/fallback, egg-entry, baby-fits, identity-gating, and XML-ABI work ships together with 0.3.3.
- Diagnostic logging now writes one consolidated route line per action window with sound tier, egg flag, pawn faction, and player-control flag.

## [2026-08-21 09:35 UTC+8] Version 0.3.0

Internal kernel refactor (maintenance update). Functions and settings should behave exactly like 0.2.4; please report any behavioral differences.

### Changed
- Replaced the audio-selection internals with a pure decision kernel; no player-facing behavior change.

### Packaging
- Packages now carry a version.txt identity label (version, build flavor, commit).

### Notes
- Roadmap teaser: the kernel will later be split into a separate prerequisite mod (name TBD); a separate announcement will precede that release.

## [2026-08-18 00:10 UTC+8] Version 0.2.4

### Fixed
- Fixed baby giggling/crying (Biotech BabyFits mental states) being misreported as a mental-break voice: the mental-break hook now targets the game's actual mental-break entry (`MentalBreakWorker.TryStart`), so non-break mental states no longer trigger the break sound. The fix is generic across races and all non-break states.

## [2026-08-17 22:12 UTC+8] Version 0.2.3

Default voice-source policy change (enhancement): fresh installs and configs that never set a voice-source policy now default to the built-in Race Example instead of the pure Vanilla fallback.

### Changed
- Fresh installs enable the built-in Race Example (a 15-action Ratkin voice pack) by default; pristine-default old configs migrate once. Explicit modes and existing pack selections are never overwritten, and the pack can be disabled or switched at any time in settings.

### Fixed
- Fixed baby and toddler Ratkin sounding like guinea pigs under default settings: the default state previously fell through to the Vanilla fallback tier, whose actions (Select/Wounded/Death/Call and others) are mostly built from guinea pig clips — exactly the actions young Ratkin can trigger.

## [2026-08-16 23:17 UTC+8] Version 0.2.2

Internal code-hygiene and readability release; no player-facing behavior changes.

### Changed
- Refactored the internal logging module into a public facade and internal protocol modules; log output, event IDs, and field order are unchanged.
- Deduplicated periodic startup phase math and centralized the social-job marker list in the squeak component.
- Removed an unused internal helper.

### Packaging
- Added `About.xml` `<modVersion>` metadata kept in sync with the csproj version.

## [2026-08-16 01:54 UTC+8] Version 0.2.1

Bug-fix release: NewRatkinPlus fork compatibility, a settings cleanup fix, and the reworked draggable diagnostics panel.

### Fixed
- Removed the `LoadFolders.xml` `IfModActive="Solaris.RatkinRaceMod"` package gate that silently disabled the mod with NewRatkinPlus forks using a different packageId; content now always loads and the squeak comp is injected by the `defName="Ratkin"` XPath target.
- Fixed temporary settings UI state that was not reset after closing Mod Settings.

### Changed
- Diagnostics overlay rework: pawns show a single outlined `●` marker instead of multi-line text; full detail, including the race `defName`, lives in a draggable, non-pausing panel with a responsive two-column grid, wrapped long values, content-adaptive height (no scrollbar), screen-edge collision, and double-Esc close.

## [2026-07-30 00:32 UTC+8] Version 0.2.0

Release of the accepted 0.2.0 feature set.

### Added
- Added 15 fixed one-shot actions, including Draft, Undraft, bounded Core attacks, player-ordered Equip, and Mental Break feedback.
- Added opt-in independent Race and Xenotype VoicePacks, the Off/Fallback/Remix source modes, and exact Xenotype `defName` targeting.
- Added the ordinary built-in Race Example and the separately enableable Extras Template; the Template remains the single maintained Example-audio source.
- Added the immediate settings surface with three regular pages, a seven-click Developer & Diagnostics page, coalesced saving, and close flush.

### Changed
- Made the No-DLC Core baseline end-to-end: Xenotype features are optional deltas while Race and Vanilla fallback remain available.
- Moved mood pitch/volume modulation to runtime SoundInfo factors and retained XML-driven action, cooldown, probability, and distance behavior.
- Standardized third-party audio roots as `<lowercase packageId>/<PackDef.defName>/<Action>/`.

### Fixed
- Made vocal-organ rejection and successful playback consume attempt cooldowns; Death remains exempt only from the Talking chance gate.
- Bounded attack and equipment triggers to their supported Core/player-command paths.
- Prevented HAR-only official Xenotypes from appearing as standalone settings candidates, and added an explicit confirmed action to forget unavailable Xenotype settings.
- Made successful-dispatch result motes follow their recording switch while the DebugAction menu remains gated by RimWorld Dev Mode.

### Breaking
- Removed the legacy `1.6/Sounds/Squeak/` audio tree and Pure/custom-only source model.
- Third-party audio is now supplied as an independent VoicePack rather than installed in the main mod.
- Legacy audio-selection values are not automatically migrated. This entry makes no claim about retention of other settings.

### Packaging
- Updated the built-in and Template Example voice set to the 41-clip public-domain delivery, normalized as 22.05 kHz mono Ogg Vorbis: Attack 3, Call 4, Death 2, Draft 3, Eat 2, Equip 2, Joy 3, MentalBreak 1, Move 3, Select 3, Sleep 3, Social 3, Undraft 3, Work 3, Wounded 3.
- Staging mirrors the 15-action/41-OGG Template source into the built-in Example and verifies action keys, exact per-action counts, and SHA-256 identity.
- Local testing remains dist-only; packaging uses the Dev, Steam, GitHub, and shared staging scripts without deployment by builds.

## [2026-07-04 18:35 UTC+8] Version 0.1.0

First public release.

### Added
- Added the full data-driven squeak system for Ratkin pawns.
- Added squeak triggers for idle calls, eating, sleeping, wounds, selection, movement, social time, joy, and death.
- Added action cooldowns and per-pawn global cooldown control.
- Added mood-based runtime pitch and volume modulation.
- Added vanilla guinea-pig fallback sounds.
- Added custom audio folder support.
- Added custom-only audio mode.
- Added distance volume fade presets and custom attenuation bands.
- Added time-speed cooldown scaling to reduce high-speed trigger density.
- Added Talking-capacity frequency scaling.
- Added death feedback.
- Added the mood modulation workbench with exact inputs, presets, and preview.
- Added DebugAction overlay toggles and camera height indicator.
- Added English and Simplified Chinese localization.
- Added Dev, GitHub, and Steam build flavors.
- Added packaging scripts for local test, GitHub release, and Steam staging.

### Fixed
- Fixed startup patch binding issues.
- Fixed XML range parsing.
- Fixed mote definition errors.
- Fixed high-speed volume loss.
- Cleaned release package contents.

## [2026-07-05 08:14 UTC+8] Version 0.1.1

Patch release for release-build troubleshooting and localization polish.

### Changed
- Removed the incorrect Dev-only compile gate from player-facing DebugActions.
- DebugActions now ship in GitHub and Steam builds.
- Overlay toggles and the camera height indicator are still gated by RimWorld Dev Mode and active-map state.
- Added localized in-game mod name and description support.
- About.xml remains the English fallback for mod metadata.
- Renamed the distance settings section to `Distance volume fade`.
- Added the 3A disclosure to the README: AI-designed, AI-developed, and AI-illustrated.
- Custom audio rights are now declared by audio providers, not by this mod.

### Fixed
- Fixed missing DebugActions in release builds.
- Fixed early language-load translation errors for localized mod metadata.
- Removed local debug path data from release DLLs.

## [2026-07-05 08:14 UTC+8] Initial Workshop Upload

Initial Steam Workshop upload for Squeaky Ratkin.

### Included
- Includes all features from Version 0.1.0.
- Includes the Version 0.1.1 release-build DebugAction fix.
- Includes localized in-game mod name and description support.
- Includes the final Steam flavor package prepared for Workshop upload.

### Notes
- The mod uses vanilla guinea-pig audio as fallback by reference only.
- No vanilla audio assets are redistributed.
- Custom audio files, if added later, are licensed by their own providers.
