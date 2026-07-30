# Sanguine Adaptation Workpad

## Identity and authoritative state

- Repository: `GhostlyGawd/sanguine-mods`
- Branch and baseline: `main` at `48856a057f8126f3ce2c391e82fe52788c18c31b`
- Portfolio state: `inventory-only` in the latest observed portfolio audit.
- Approved outcome: Publish Sanguine Adaptation version 0.1.0 as a transparent
  Nexus public beta with complete listing copy, original launch images, manual
  Nexus Posts feedback, and no telemetry.
- Delivery boundary: Commit validated logical checkpoints and push active
  `agent/` feature branches as work progresses. Nexus page creation, file and
  image upload, and public-beta publication are authorized. Do not merge,
  force-push, create a GitHub release, change repository settings, or choose a
  source license without separate owner authorization.
- Active branch: `agent/sanguine-adaptation-alpha-kit`, tracking its matching
  remote branch.
- Current semantic state: Mod source, local diagnostic helper, advisory
  Redscript API-contract suite, historical alpha-2 kit, public-beta listing
  copy, release metadata, four launch images, and worker validation are
  complete. Installed-game compilation, startup, and gameplay remain open and
  are disclosed to public users.

## Plan

- [x] Confirm the approved direction and implementation contract.
- [x] Confirm the repository, governance state, baseline, and local instructions.
- [x] Implement persistent progression, attribution, derived health, and CET UI.
- [x] Implement deterministic contract, progression, packaging, and evidence tests.
- [x] Align the specification, README, development guide, changelog, and evidence.
- [x] Run all available deterministic validation.
- [x] Record missing live evidence and prepare the human validation handoff.
- [x] Preserve the installed mod's no-network and CET-sandbox boundary.
- [x] Implement a separate source-only Windows diagnostic helper.
- [x] Validate bounded extraction, redaction, cancellation, containment, and
  source-only packaging with synthetic logs.
- [x] Reconcile privacy, setup, packaging, security, visual, and evidence
  documentation.
- [x] Pin the external alpha target and stage authority.
- [x] Build the deterministic alpha kit with nested-package checksums.
- [x] Add the external tester guide and structured report template.
- [x] Preserve the separate authorization boundary for tester contact,
  distribution, Stage B, and publication.
- [x] Implement the advisory Redscript API-contract suite with pinned public
  compiler inputs and positive and negative controls.
- [x] Add a source-only licensed real-bundle compile route that does not copy or
  retain the tester-owned bundle.
- [x] Package the contract helper separately and include it in alpha-2 with a
  nested checksum.
- [x] Replace the private staged handoff with the owner-approved Nexus
  public-beta workflow.
- [x] Create release metadata, listing copy, manual comments workflow, and
  public-beta evidence.
- [x] Generate, inspect, caption, and record provenance for four original Nexus
  launch images.
- [x] Build and checksum the versioned Nexus main file.
- [ ] Create the Nexus page, upload the main file and images, publish, and
  record the public URL.

## Acceptance criteria

Worker-phase criteria:

- Firearm, melee, and quickhack categories contribute to one Adaptation total.
- Presets and custom settings calculate bounded health bonuses.
- Invalid methods, duplicate events, and ineligible victims fail closed.
- The package contains only approved game-root paths.
- The implementation performs no network requests and edits no quest facts or base
  save values.
- Current documentation matches implemented source and tested behavior.
- The diagnostic helper creates only a local, sanitized, three-file report.
- The diagnostic helper performs no upload, persistence, game mutation, or
  background execution.
- The public-beta manifest identifies exact unverified target versions and the
  intended Nexus filename.
- The advisory compile suite proves that the mod is internally consistent with
  its handwritten declarations and that all four negative controls fail.
- The contract package contains no compiler binary, proprietary game bundle,
  decompiled game method body, credential, or upload configuration.
- The listing clearly states that the maintainer has not run compile, startup,
  save, or gameplay checks.
- Nexus Posts are the feedback channel. No automatic telemetry exists.

Post-merge criteria:

- None. No merge or pull request is authorized for this milestone.

Stable-release criteria:

- Compile against a recorded Cyberpunk 2077 and Redscript runtime.
- Validate player attribution, exclusions, per-save isolation, lifecycle behavior,
  Money On Kill coexistence, and uninstall safety in a disposable test save.
- Capture sanitized, versioned UI and milestone screenshots when a community
  tester supplies usable evidence with permission.
- Run the helper against current real Redscript and CET logs, then inspect the
  report for unrelated or personal data.
- Select a source license before granting repository redistribution rights.

## Alignment table

| Contract item | Normative level | Implementation | Test | Docs/example | Status |
|---|---|---|---|---|---|
| Three kill categories and one Adaptation track | Required | Enum, attribution hook, and persistent counters implemented | Source-contract and model tests pass | `docs/PROJECT_SPEC.md` and README flow | Deterministic proof complete; live proof open |
| Presets, custom bounds, and derived health cap | Required | Redscript calculation and CET presets implemented | Boundary, cap, fixture, and source tests pass | `docs/SANGUINE_ADAPTATION.md` | Deterministic proof complete |
| Per-save authoritative progression | Required | Persistent ScriptableSystem fields implemented | Static contract passes; save/load gate is open | `docs/SANGUINE_ADAPTATION.md` | Live proof missing |
| Fail-closed attribution and duplicate rejection | Required | Public civilian, police, companion, player-instigator, invalid-method, and 512-entry session-cache checks implemented | Source-contract tests pass; public API signatures reviewed; live matrix is open | `docs/SANGUINE_ADAPTATION.md` | Offline proof complete; live proof open |
| Disable preserves progress and removes runtime effect | Required | Configure refresh removes modifier without resetting counters | Source-contract test passes; live lifecycle gate is open | `docs/SANGUINE_ADAPTATION.md` | Deterministic proof complete; live proof open |
| Deterministic game-root package | Required | `scripts/package.py` implemented | Package root, rejection, and replay tests pass | `docs/DEVELOPMENT.md` | Proven |
| No network, credentials, quest facts, or base save edits | Required | Neither the gameplay mod nor helper implements network access; gameplay boundaries are unchanged | Mod and helper forbidden-capability scans pass | README security section and `docs/DIAGNOSTICS.md` | Proven at source level |
| Local diagnostic report with explicit authority | Required | Separate PowerShell helper previews and writes locally; the tester owns sharing | Cancellation and noninteractive local-export tests pass | `docs/DIAGNOSTICS.md` | Deterministic proof complete |
| Allowlisted, bounded, sanitized log extraction | Required | Two fixed log paths, bounded tail reads, Sanguine-only excerpts, redaction, and reparse rejection | Synthetic privacy, malformed-input, size, and junction tests pass | `docs/DIAGNOSTICS.md` and dated evidence | Deterministic proof complete; real-log proof open |
| Source-only diagnostic package separate from gameplay ZIP | Required | Deterministic package contains the two PowerShell sources and guide | Exact-content, binary-exclusion, replay, and unchanged-game-package tests pass | README and `docs/DEVELOPMENT.md` | Proven |
| Advisory Redscript API-contract check | Required | Pinned stable compiler inputs, handwritten declarations, source runner, positive control, and four negative controls | Real compiler creates the API, positive, and mod bundles; each negative control creates no bundle | README, Development guide, behavior contract, and dated evidence | Deterministic advisory proof complete; live compatibility remains open |
| Licensed real-bundle compile helper | Required | Source-only runner reads a supplied bundle in place and writes its compiled output only in a temporary directory | Source contract and package binary-exclusion tests pass; licensed bundle execution remains open | Alpha guide and report template | Worker implementation complete; external proof open |
| Sanitized diagnostic terminal visual | Recommended | Synthetic fixture output rendered as a static SVG | SVG path and provenance reviewed | README and dated diagnostic evidence | Proven as synthetic evidence; live visual not claimed |
| Exact external alpha target | Required | Versioned JSON manifest records Windows PC and framework targets | Manifest-schema and exact-value tests pass | README, tester guide, and behavior compatibility section | Proven as a target; runtime support unverified |
| Historical Stage A before Stage B | Historical | Alpha manifest defaults to `not-run` and `locked`; tester guide preserves the old owner promotion decision | Stage-state and documentation contract tests pass | Historical tester guide and report template | Superseded by approved public beta |
| Deterministic alpha kit and nested checksums | Required | Alpha-2 packager nests unchanged mod, diagnostic, and contract ZIPs with SHA-256 manifest | Exact-entry, replay, nested-hash, missing-input, source-only, and binary-exclusion tests pass | `docs/DEVELOPMENT.md` | Proven |
| External tester data boundary | Required | Guide and template prohibit saves, game bundles, raw logs, and personal data | Documentation contract checks pass; live tester compliance remains open | Tester guide, report template, and diagnostics guide | Worker proof complete; external proof open |
| Existing architecture and diagnostic visuals | Reviewed | No runtime UI or architecture changed; current diagram and sanitized terminal capture remain accurate | Referenced assets and surrounding claims reviewed | README visuals | Reviewed and unaffected |
| Feature-branch checkpoints and pushes | Required | Root `AGENTS.md` defines branch, identity, hook, push, cleanup, and handoff policy | Repository-policy contract test and identity hooks | `AGENTS.md`, Project Specification, and this workpad | Active and proven for the current remote branch |
| Nexus public-beta release metadata | Required | `config/nexus-release.json` records version, channel, target, evidence state, filename, and no-telemetry feedback boundary | Release-contract test | Listing, README, Project Specification, and dated evidence | Prepared |
| Original Nexus launch media | Required | Four 1920 × 1080 PNGs and deterministic finishing script | Dimension, hash, caption, and provenance tests | Media provenance and README | Prepared |
| Manual Nexus feedback workflow | Required | Posts template and classification process | Documentation contract test | Listing and comments workflow | Prepared |
| Real screenshots with recorded runtime provenance | Required for stable claim | Not possible without game runtime | Live gate | Dated evidence record | Open |
| Source license | Required for source redistribution | Owner decision required | Not applicable | README permissions section | Open |

## Implementation progress

The repository had only a one-line README before these milestones. No previous
mod source was available for reuse. The working tree now contains the Sanguine
Adaptation Redscript system, CET module, separate Windows diagnostic helper,
source-only Redscript contract helper, deterministic game, diagnostic,
contract, and alpha packagers, tests, user guidance, behavior and data
specifications, external tester materials, development guide, changelog,
visuals, and dated evidence.

## Validation evidence

- Current portfolio context resolved against audit repository commit
  `0ced6f4136b12c6251439ff72ca8f22b6dec9b61`; the repository is observed as
  `inventory-only`. That inventory snapshot reflects the stale default branch,
  not the current feature branch.
- Local repository baseline and clean status were verified before editing.
- Codeweb preflight found no supported source and no graph because the repository
  was empty.
- Dated evidence reports contain exact test totals and artifact hashes. The
  earlier reports remain historical records.
- Earlier Codeweb structural evidence is preserved in the MVP work. The
  Windows-hosted connector now maps the Linux-native repository through its WSL
  path; the current graph has no actionable finding.
- Lua 5.3 syntax parsing passed for all four CET files with `luaparse` 0.3.1.
- The public game-script snapshot at `fce9ab7` confirmed the death hook and
  attribution helper signatures used by the MVP. The review replaced an invalid
  string-to-`CName` civilian comparison with `IsCharacterCivilian()`.
- Offline compatibility evidence is recorded in
  `docs/evidence/2026-07-29-offline-compatibility-pass.md`.
- Diagnostic-helper implementation, test totals, package hashes, alignment
  classifications, and remaining real-log gate are recorded in
  `docs/evidence/2026-07-29-diagnostic-helper.md`.
- Alpha-kit implementation, exact targets, checksums, tests, documentation
  alignment, and external gates are recorded in
  `docs/evidence/2026-07-29-alpha-kit.md`.
- Advisory compiler execution, control results, tool pins, source-only package,
  alpha-2 checksums, and remaining live gates are recorded in
  `docs/evidence/2026-07-29-redscript-api-contract.md`.
- The owner-approved readiness change, release metadata, media provenance,
  listing copy, privacy boundary, and missing runtime evidence are recorded in
  `docs/evidence/2026-07-29-nexus-public-beta-preparation.md`.

## Uncertainties and assumptions

- The exact Cyberpunk 2077 hook signatures and maximum-health stat identifier must
  be compiled and verified against the target runtime.
- The public file will remain explicitly experimental until live evidence
  exists.
- Configuration is installation-global. Progression is designed to be save-local.

## Blockers and required human action

- No Cyberpunk 2077 installation, CET runtime, licensed game bundle, or Money On
  Kill source is available on this machine. The pinned standalone Redscript CLI
  is available for the advisory suite.
- Community users must provide the compatible runtime and live reports through
  Nexus Posts.
- The source remains under default copyright until the owner selects a license.

## Handoff status

The source implementation, local diagnostic helper, API-contract suite,
historical alpha-2 kit, and public-beta materials are maintained on the active
feature branch. Nexus publication is authorized and pending account access.
No backend, merge, or GitHub release action is authorized.

## Next owner, gates, evidence, and resume route

- Current owner: Codex implementation session.
- Next action: build the versioned main file, publish the Nexus page and media,
  and record the public URL.
- Remaining stable gates: installed-game compile, startup, lifecycle matrix,
  compatibility and uninstall tests, real-log review, and real screenshots.
- Evidence destinations: `docs/evidence/2026-07-29-sanguine-adaptation-mvp.md`
  and the later dated evidence reports in the same directory.
- Resume route: read this workpad, run the commands in `docs/DEVELOPMENT.md`,
  use `docs/nexus/LISTING.md` for Nexus publication, then process community
  reports with `docs/nexus/COMMENTS_WORKFLOW.md`.
