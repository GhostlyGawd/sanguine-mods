# Nexus Public-Beta Preparation Evidence — 2026-07-29

## Decision

The owner authorized a transparent Nexus public beta without maintainer
gameplay testing. Nexus Posts replace the private Stage A and Stage B handoff
as the active feedback route. Automatic telemetry remains prohibited.

The earlier alpha reports remain historical evidence. They are not rewritten.

## Release identity

- Artifact ID: `sanguine-adaptation-0.1.0-beta`
- Version: `0.1.0`
- Readiness: `experimental-public-beta`
- Main file: `Sanguine-Adaptation-0.1.0-beta.zip`
- Main file SHA-256:
  `d8b5a1ba5975401127d9e95e384ac1312885f254f6201fd1365bb606625bf5be`
- Target: Cyberpunk 2077 2.31 on Windows PC
- Framework target: redscript 0.5.31, RED4ext 1.30.0, CET 1.37.1

The target versions were rechecked on 2026-07-29 against the official
Cyberpunk patch page and the official framework release pages.

## Validation claim

The launch claim is limited to:

- deterministic source and package tests pass;
- the advisory offline Redscript API-contract suite passes its positive and
  negative controls;
- the package contains only the intended game-root paths;
- source-level scans find no gameplay telemetry or network integration.

The maintainer has not run:

- compilation against an installed game bundle;
- game startup;
- save or load;
- kill attribution;
- modifier lifecycle;
- uninstall;
- Money On Kill coexistence.

The listing, launch images, README, specification, manifest, and development
guide disclose this missing evidence.

## Deterministic validation

- Python 3.12.3
- 37 Python tests passed
- 40 Windows diagnostic-helper assertions passed
- Advisory Redscript API-contract controls passed:
  synthetic API, positive fixture, mod source, syntax error, type error,
  missing member, and wrapped-signature error
- The main archive contains seven files under the two approved game-root paths
- The main archive reproduced the SHA-256 recorded above
- The Windows contract entry point was corrected to use the filesystem provider
  path, which supports invocation from the D-backed WSL checkout through UNC

## Media

Four original 1920 × 1080 promotional images were generated and reviewed.
The settings image identifies itself as a stylized mockup. The public-beta card
and media provenance identify promotional art as not an in-game screenshot.

Generation prompts, captions, alt text, finishing script, and checksums are in
`docs/nexus/MEDIA_PROVENANCE.md`.

## Feedback and privacy

- Primary channel: Nexus Posts
- Automatic telemetry: disabled and absent
- Requested data: versions, reproduction steps, other relevant mods, and a
  short reviewed Sanguine log excerpt
- Prohibited data: saves, game bundles, raw logs, usernames, full local paths,
  credentials, and unrelated personal data

## Documentation alignment

- **Changed:** public readiness, release rule, installation language,
  compatibility claims, feedback route, version metadata, media provenance,
  and Nexus listing copy.
- **Historical:** alpha-1, alpha-2, diagnostic, MVP, and API-contract reports.
- **Reviewed and unaffected:** gameplay progression rules, preset values,
  source-only diagnostic behavior, no-network gameplay boundary, and package
  install roots.

## Remaining publication evidence

Append a new dated report after Nexus creates the public page. Record the page
URL, Nexus mod ID, uploaded file ID, file checksum, image count, visible
version, and publication time. Do not edit this preparation record into a
post-publication claim.
