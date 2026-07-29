# Redscript API-Contract Evidence — 2026-07-29

## Scope

This checkpoint adds an advisory Redscript compile path that runs without a
Cyberpunk 2077 installation. It also adds a separate supplied-bundle mode for a
licensed tester. The work does not claim live game compatibility.

## Tool and declaration provenance

- Redscript CLI: `0.5.31`
- CLI SHA-256:
  `cdcbed2e0c943322bbcbbac4a9c62ef29adc5620e4b0934f0d2a31a8282b5b62`
- Public bootstrap bundle SHA-256:
  `16413ac7ccd89d864780a749239e1629889e07864fd984bd0a1d159d29be0d29`
- Public signature snapshot:
  `CDPR-Modding-Documentation/Cyberpunk-Scripts` at `fce9ab7`
- Handwritten declaration digest:
  `8f1c21dc3301f11da7113d2e5dfda2f426dc73196668feaa3de6bf994d065113`

The repository contains no compiler executable, `final.redscripts`, game
cache, proprietary asset, or decompiled game method body. The placeholder
wrapper targets return fixed values and exist only for signature checking.

## Advisory compiler result

The source-only package was extracted to a local Windows path. Its PowerShell
entry point used the pinned compiler inputs and produced:

```text
PASS synthetic-api: artifact=created
PASS positive-control: artifact=created
PASS sanguine-adaptation: artifact=created
PASS syntax-error-control: artifact=not-created
PASS type-error-control: artifact=not-created
PASS missing-member-control: artifact=not-created
PASS wrapped-signature-control: artifact=not-created
PASS advisory-api-contract
```

The stable CLI returns success status even for ordinary compilation errors.
The runner therefore treats creation of the requested output bundle as the
compile signal. A process failure or timeout still fails the check.

The supplied-bundle code path also compiled the mod against the synthetic API
bundle as a plumbing control. This is not licensed-game evidence and is not a
Stage A pass.

## Deterministic validation

```text
python3 -m unittest discover -s tests -v
Ran 35 tests
OK
```

Final package SHA-256 values:

```text
d8b5a1ba5975401127d9e95e384ac1312885f254f6201fd1365bb606625bf5be  sanguine-adaptation-mvp.zip
271b1b8ea453435506345331603b1d3a3058d17b70a0cad84b749c9258f11de6  sanguine-adaptation-diagnostics.zip
8834858ca5d7a2bbbdecfbb42e4fd635eb730442834c8aa52fcc1bbb29f1a4ac  sanguine-adaptation-redscript-contract.zip
322a1f21dbd8f46667ce94dfae3be1916c951aceec77d5b5116668288b5adafd  sanguine-adaptation-alpha-2.zip
```

The game and diagnostic package hashes are unchanged from alpha-1. The new
contract package is source-only. Alpha-2 records its own artifact ID and nests
all three package checksums.

## Alignment classification

- **Required conflict:** resolved. Offline compilation is now described as an
  advisory API-contract check, not as authoritative game compilation.
- **Implementation-defined omission:** resolved. Compiler pins, declaration
  provenance, control behavior, supplied-bundle handling, and source-only
  packaging have tests and current documentation.
- **Documentation-only drift:** resolved. README, Project Specification,
  behavior contract, Development guide, tester guide, report template,
  changelog, manifest, and workpad now describe alpha-2 and the separate
  compile modes.
- **Recommended gap:** open. No tester-owned game bundle or startup result is
  available.
- **Reviewed and unaffected:** gameplay attribution, progression, persistence,
  CET configuration, diagnostics redaction, and the existing visual did not
  change. The new helper is outside the installed mod and does not change those
  runtime surfaces.

## Remaining gates

Stage A remains open until a licensed tester:

1. runs the supplied-bundle check against their own target
   `final.redscripts`;
2. installs through an isolated profile;
3. reaches the main menu;
4. creates and reviews the sanitized diagnostic report.

Stage B remains locked. Public beta, release, Nexus publication, and a support
claim remain unauthorized.
