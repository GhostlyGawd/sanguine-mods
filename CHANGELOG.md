# Changelog

All notable changes to this project will be documented in this file.

## 0.1.0-beta - 2026-07-29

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
- Windows contract-helper path resolution that works from a WSL checkout
  exposed through a UNC filesystem path.
- Nexus listing copy, four original promotional images, media provenance,
  public-beta metadata, and a manual Nexus Posts feedback workflow.

### Validation status

- Source-level, diagnostic-security, advisory Redscript compilation, and
  deterministic tests are available.
- Cyberpunk 2077 2.31 and current framework targets are recorded. The
  maintainer has not run an installed-game compile, startup, save, or gameplay
  test.
- Version 0.1.0 is an explicitly unverified public beta. It is not described as
  stable or runtime-verified.
- The mod contains no telemetry. Community reports are manual through Nexus
  Posts.
