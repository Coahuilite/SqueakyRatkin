# AGENTS.md — Squeaky Ratkin

## Identity and product principles

- Preserve the brands **鼠辈啁啾 / Squeaky Ratkin**, permanent `packageId` `coahuilite.squeakyratkin`, and C# namespace `SqueakyRatkin`. Use `鼠族` for the Ratkin race in ordinary Simplified Chinese prose; identifiers, paths, logs and proper names are exempt.
- For SR 1.0.0 on RimWorld 1.7 follow [the consumer contract](docs/sr-1.0-zh.md). Freeze the 1.6 implementation. Do not apply legacy authoring or diagnostic requirements to the new consumer.
- Legacy only: routing follows the VoicePack's exact `raceDefName`, without built-in race special-casing. Discovery failures must degrade without crashing; discovery mechanics do not override declared product dependencies.
- Uninstall safety is mandatory: no permanent mod state in saves. Preserve legacy author XML compatibility and frozen log bytes on 1.6; distinguish verified behavior from assumptions.
- Read implementation from source and use the maintained scripts. Do not recreate obsolete tooling or duplicate implementation summaries here.

## Authoritative sources

- Legacy behavior: `docs/project-architecture-contract.md`, `docs/settings-ui-product-contract-zh.md`, `docs/logging-protocol.md`.
- Release process and privacy decisions: `docs/release-runbook-zh.md`. Evidence and unresolved rulings: `docs/maintenance-status-zh.md`; historical release evidence: `docs/release_review/`.
- Workshop body: `docs/steam-workshop-page-copy-draft.md`. Release notes belong in `docs/CHANGELOG.md` and `docs/CHANGELOG.zh-CN.md`, without duplication in the page draft. Legacy VoicePack authoring: `.github/skills/squeaky-voicepack-authoring/SKILL.md`.

## Working with work-like-a-magpie-zh

- Start with the target version, relevant contract, maintenance status and affected callers. Use `scope-change` for new commitments, `trace-subsystem` when the implementation is unclear, `verify-change` to check outcomes and `curate-project-memory` at handoff. Follow the maintainer's limits on tests, delegation and publishing.
- Record current behavior and rationale in the relevant contract. Keep release observations in `docs/release_review/` and open decisions in `docs/maintenance-status-zh.md`. Use issues for active work where available. Look up earlier decisions in Git. Do not keep parallel memory, backlog or archive files.
- Follow explicit maintainer decisions first, then the versioned contracts and release runbook. Separate approved targets from observed behavior. Check applicable lessons if available. Keep raw logs and local review material out of Git.
- Branch from `main` per minor version and return via PR. Make focused Conventional Commits. For behavior, rules and tooling, explain the trigger, decision, checks actually run and material gaps. Do not backfill old commits.

## Privacy and scope

- Default file scope is this repository. Respect task-specific access authorized by the user; otherwise obtain authorization for the needed outside path without broadening the search.
- Standing read-only log exception: RimWorld's troubleshooting directory, limited to root `Player*.log` and `Logs/Player*.log`. Verify the version and session; this does not cover Config, saves or other personal data.
- Do not place expanded personal paths, raw diagnostic logs, pawn data, credentials or Workshop item ID values in Git, documentation or release artifacts. Keep `PublishedFileId.txt` outside the repository and package.
- Scan the complete reachable history before pushing, following the runbook. A green scan does not prove all possible private data is absent.
- Known history debt stays explicit and narrowly scoped; never silently broaden exceptions. If a real secret becomes reachable, stop, revoke or rotate it, and obtain authorization for incident-specific history cleanup.
