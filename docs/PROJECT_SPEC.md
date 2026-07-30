# Project Specification

## Purpose

This repository develops focused Cyberpunk 2077 gameplay mods under the Sanguine name. Each mod must remain independently installable and removable.

## Current product

Sanguine Adaptation is the current experimental public beta. It converts
eligible combat kills into one capped health progression track.

The authoritative behavior contract is [Sanguine Adaptation](SANGUINE_ADAPTATION.md). The dated evidence report records validation results. README content is installation and user guidance, not a replacement for the behavior contract.

The repository also contains an optional, source-only Windows diagnostic
helper. It is a support tool, not installed gameplay behavior. Its data and
security contract is [Sanguine Adaptation Diagnostics](DIAGNOSTICS.md).

The current distribution handoff is the Nexus public beta. Its authoritative
release metadata is `config/nexus-release.json`. The owner explicitly accepted
community testing as the first live compile, startup, and gameplay evidence.
Nexus Posts are the primary feedback channel. The earlier alpha kit and staged
documents remain historical artifacts.

The repository also contains a source-only Redscript API-contract helper. Its
authoritative tool and declaration pins are in
`config/redscript-contract.json`. The synthetic check is advisory. It cannot
replace compilation against a tester-owned game bundle or a startup test.

## Product boundaries

- Money On Kill is an independent existing mod.
- This repository does not import or change Money On Kill source.
- The MVP does not create shared services, external infrastructure, network
  integrations, automatic telemetry, or a new repository.
- The installed mod and diagnostic helper perform no network request. The
  separate developer contract helper downloads only pinned public compiler
  inputs when a user explicitly selects `-Prepare`; it performs no upload.
- The repository and alpha package do not contain `final.redscripts`,
  proprietary game data, a compiler executable, or a decompiled game method
  body.
- Normal validated feature-branch commits and pushes are authorized by
  `AGENTS.md`. Merge and GitHub release remain separate owner actions. The
  owner authorized Nexus page creation, file upload, image upload, and public
  beta publication for version 0.1.0.
- Repository visibility, settings, topics, release tags, and licensing require a separate owner decision.

## Release rule

The project can publish an experimental public beta when all deterministic
tests pass and every public surface clearly discloses the missing maintainer
runtime evidence. Do not describe Sanguine Adaptation as stable, verified, or
release-ready until the live validation matrix is complete on a supported game
and dependency set.

## Documentation rule

Behavior, configuration, setup, packaging, privacy, compatibility, and validation status must remain aligned in:

- `README.md`
- `docs/SANGUINE_ADAPTATION.md`
- `docs/DIAGNOSTICS.md`
- `config/nexus-release.json`
- `config/redscript-contract.json`
- `docs/nexus/LISTING.md`
- `docs/nexus/COMMENTS_WORKFLOW.md`
- `docs/nexus/MEDIA_PROVENANCE.md`
- `docs/testing/ALPHA_TESTER_GUIDE.md`
- `docs/testing/ALPHA_REPORT_TEMPLATE.md`
- `docs/DEVELOPMENT.md`
- the current dated evidence report
- the implementation and automated tests

Volatile results belong in dated evidence reports. Timeless documents define intended behavior and gates.
