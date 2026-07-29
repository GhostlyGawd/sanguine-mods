# Sanguine Adaptation MVP Workpad

## Identity and authoritative state

- Repository: `GhostlyGawd/sanguine-mods`
- Branch and baseline: `main` at `48856a057f8126f3ce2c391e82fe52788c18c31b`
- Portfolio state: `untracked`
- Approved outcome: Build the Sanguine Adaptation vertical slice, opt-in local
  diagnostic helper, and controlled external alpha tester kit.
- Delivery boundary: Commit validated logical checkpoints and push active
  `agent/` feature branches as work progresses. Do not merge, force-push,
  release, publish packages, change repository settings, or choose a license
  without separate owner authorization.
- Active branch: `agent/sanguine-adaptation-alpha-kit`, tracking its matching
  remote branch.
- Current semantic state: Mod source, local diagnostic helper, advisory
  Redscript API-contract suite, deterministic alpha-2 kit, and worker
  validation are complete. Tester-owned game-bundle compilation and startup
  remain open; Stage B is locked.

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
- The alpha kit identifies exact unverified target versions and package hashes.
- The advisory compile suite proves that the mod is internally consistent with
  its handwritten declarations and that all four negative controls fail.
- The contract package contains no compiler binary, proprietary game bundle,
  decompiled game method body, credential, or upload configuration.
- Stage A covers compile and startup only. Stage B remains locked until owner
  authorization.

Post-merge criteria:

- None. No merge or pull request is authorized for this milestone.

Closeout criteria:

- Compile against a recorded Cyberpunk 2077 and Redscript runtime.
- Validate player attribution, exclusions, per-save isolation, lifecycle behavior,
  Money On Kill coexistence, and uninstall safety in a disposable test save.
- Capture sanitized, versioned UI and milestone screenshots.
- Run the helper against current real Redscript and CET logs, then inspect the
  report for unrelated or personal data.
- Select a license before any public release.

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
| Stage A before Stage B | Required | Manifest defaults to `not-run` and `locked`; tester guide requires an owner promotion decision | Stage-state and documentation contract tests pass | Tester guide and report template | Deterministic proof complete; external Stage A open |
| Deterministic alpha kit and nested checksums | Required | Alpha-2 packager nests unchanged mod, diagnostic, and contract ZIPs with SHA-256 manifest | Exact-entry, replay, nested-hash, missing-input, source-only, and binary-exclusion tests pass | `docs/DEVELOPMENT.md` | Proven |
| External tester data boundary | Required | Guide and template prohibit saves, game bundles, raw logs, and personal data | Documentation contract checks pass; live tester compliance remains open | Tester guide, report template, and diagnostics guide | Worker proof complete; external proof open |
| Existing architecture and diagnostic visuals | Reviewed | No runtime UI or architecture changed; current diagram and sanitized terminal capture remain accurate | Referenced assets and surrounding claims reviewed | README visuals | Reviewed and unaffected |
| Feature-branch checkpoints and pushes | Required | Root `AGENTS.md` defines branch, identity, hook, push, cleanup, and handoff policy | Repository-policy contract test and identity hooks | `AGENTS.md`, Project Specification, and this workpad | Active and proven for the current remote branch |
| Real screenshots with recorded runtime provenance | Required for release | Not possible without game runtime | Live gate | Dated evidence record | Blocked |
| License | Required for release | Owner decision required | Not applicable | README readiness section | Blocked |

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
  `b0fb7f62471f507000d8d871fa20d86c003b6c09`; the repository remains
  `untracked`.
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

## Uncertainties and assumptions

- The exact Cyberpunk 2077 hook signatures and maximum-health stat identifier must
  be compiled and verified against the target runtime.
- The source will remain explicitly experimental until live evidence exists.
- Configuration is installation-global. Progression is designed to be save-local.

## Blockers and required human action

- No Cyberpunk 2077 installation, CET runtime, licensed game bundle, or Money On
  Kill source is available on this machine. The pinned standalone Redscript CLI
  is available for the advisory suite.
- A trusted external tester must provide the compatible runtime and execute the
  live gameplay and real-log validation gates.
- The owner must select a license before public release.

## Handoff status

The source implementation, local diagnostic helper, API-contract suite, and
alpha-2 kit are maintained on the active feature branch. Distribution to
testers and all external validation still require separate owner action. No
backend, merge, release, or package publication action was performed.

## Next owner, gates, evidence, and resume route

- Current owner: Codex implementation session.
- Next owner decision: select and authorize a trusted external Stage A tester
  and delivery channel.
- Remaining gates: tester-owned game-bundle compile, Stage A startup, owner
  promotion decision, Stage B lifecycle matrix, compatibility and uninstall
  tests, real-log review, screenshots, and license decision.
- Evidence destinations: `docs/evidence/2026-07-29-sanguine-adaptation-mvp.md`
  and the later dated evidence reports in the same directory.
- Resume route: read this workpad, run the commands in `docs/DEVELOPMENT.md`, then
  execute the missing live matrix in the dated evidence record.
