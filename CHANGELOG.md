# Changelog

All notable changes to this project will be documented in this file.

## Unreleased

### Added

- Initial source implementation of the Sanguine Adaptation MVP.
- Per-save firearm, melee, quickhack, and total kill counters.
- One capped health progression track with Hardcore, Balanced, Accelerated, and Custom settings.
- Cyber Engine Tweaks configuration and status UI.
- Deterministic packaging and contract tests.
- Optional source-only Windows diagnostic helper with bounded log extraction,
  personal-data redaction, local preview, and no network upload.
- Separate deterministic diagnostic-helper package.
- Deterministic external alpha tester kit with an exact compatibility manifest,
  nested-package checksums, staged testing guide, and structured report.
- Source-only Redscript API-contract helper with pinned compiler inputs,
  handwritten signature provenance, one positive control, and four negative
  controls.
- Licensed real-bundle compile mode that reads but does not copy or retain a
  tester-owned `final.redscripts`.

### Validation status

- Source-level, diagnostic-security, advisory Redscript compilation, and
  deterministic tests are available.
- The alpha target is recorded, but tester-owned game-bundle compilation and
  live Cyberpunk 2077 testing are still required before release.
