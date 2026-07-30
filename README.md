# sanguine-mods

Experimental Cyberpunk 2077 mods by Sanguine.

![Sanguine Adaptation promotional artwork with a red cybernetic heart and the public-beta title](docs/assets/nexus/sanguine-adaptation-hero.png)

## Sanguine Adaptation

Sanguine Adaptation rewards confirmed, player-attributed combat kills with a small permanent health bonus. Firearm, melee, and quickhack kills have separate counters, but all three methods contribute to one Adaptation track.

Version 0.1.0 is prepared as an experimental Nexus public beta. The maintainer
does not have a Cyberpunk 2077 installation and has not completed game compile,
startup, save, or gameplay tests. Deterministic source, package, and advisory
API-contract checks pass. Community reports on the Nexus Posts tab will guide
updates.

### Default presets

| Preset | Kills per milestone | Health per milestone | Maximum bonus |
| --- | ---: | ---: | ---: |
| Hardcore | 50 | 1 | 10 |
| Balanced | 25 | 1 | 20 |
| Accelerated | 10 | 2 | 40 |

Custom settings support 5–200 kills per milestone, 1–10 health per milestone, and a 0–100 maximum bonus.

```mermaid
flowchart LR
    A[NPC death event] --> B{Eligible player kill?}
    B -->|No| C[Ignore]
    B -->|Firearm, melee, or quickhack| D[Per-save counters]
    D --> E[Derived capped health bonus]
    E --> F[One removable runtime modifier]
    G[CET global settings and UI] --> D
    G --> E
```

### Requirements

- Cyberpunk 2077
- [RED4ext](https://github.com/WopsS/RED4ext)
- [redscript](https://github.com/jac3km4/redscript)
- [Cyber Engine Tweaks](https://github.com/maximegmd/CyberEngineTweaks)

Use versions that support your installed Cyberpunk 2077 patch. This repository does not bundle these dependencies.

### Install

1. Install the required frameworks.
2. Extract `Sanguine-Adaptation-0.1.0-beta.zip` into the Cyberpunk 2077
   installation directory.
3. Start the game and load a disposable test save.
4. Open the Cyber Engine Tweaks overlay.
5. Open the **Sanguine Adaptation** window and select a preset.

Do not use a valued save for initial testing. The persistent counters use schema version 1, but this source has not completed live save/load validation.

### Build and test

From the repository root:

```sh
python3 -m unittest discover -s tests -v
python3 scripts/package.py
```

On Windows, run the advisory Redscript API-contract check:

```powershell
.\tools\redscript-contract\Invoke-SanguineContractCheck.ps1 -Prepare
```

`-Prepare` downloads only the pinned Redscript 0.5.31 CLI and its public
bootstrap bundle. The helper verifies both SHA-256 digests. Later runs can use
the local cache without network access.

The default package command creates:

- `dist/sanguine-adaptation-mvp.zip`, which contains only game files
- `dist/sanguine-adaptation-diagnostics.zip`, which contains the optional,
  source-only diagnostic helper
- `dist/sanguine-adaptation-redscript-contract.zip`, which contains the
  source-only advisory and licensed-bundle compile helper
- `dist/sanguine-adaptation-alpha-2.zip`, which contains the unverified external
  alpha tester kit and all three packages

See [Development](docs/DEVELOPMENT.md) for the validation workflow.

For the public beta file, run:

```sh
python3 scripts/package.py \
  --output dist/Sanguine-Adaptation-0.1.0-beta.zip
```

### Public beta status

The current compatibility target is Cyberpunk 2077 2.31 on Windows PC with
Redscript 0.5.31, RED4ext 1.30.0, and Cyber Engine Tweaks 1.37.1. These are
unverified public-beta targets, not proven support claims.

The source passes the advisory synthetic API-contract check. That result does
not prove compatibility with the installed game. The maintainer has not run the
game build. Public users are the first live compatibility testers. The
[Nexus listing copy](docs/nexus/LISTING.md) discloses this limit and requests
versioned reports on Nexus Posts.

### Behavior and limits

- The Redscript system owns per-save counters.
- The CET module owns global settings and UI state.
- The health bonus is derived from counters and current settings. It uses one removable runtime modifier.
- Disabling the mod removes the runtime modifier but retains counters.
- Civilians, police including MaxTac, companion/NPC kills, environmental deaths, duplicate death callbacks, and ambiguous attack types do not count.
- The MVP does not support nonlethal takedowns, stealth/environmental chains, contracts, custom HUD assets, or perk trees.
- Money On Kill remains a separate mod. This repository does not import or modify its source.

### Privacy and security

The installed mod does not use network access, credentials, quest facts,
inventory changes, or files outside its own CET mod directory. CET writes only
`settings.json` beside the Sanguine Adaptation Lua files.

The optional diagnostic helper runs separately in Windows PowerShell. It reads
the Redscript and CET logs, retains only Sanguine-related excerpts, removes
common personal data, and creates a local ZIP for the tester to inspect. It
does not upload the report. The helper is not included in the game-file ZIP.
See [Diagnostics](docs/DIAGNOSTICS.md).

The separate Redscript contract helper performs no upload. On explicit
`-Prepare`, it downloads only two pinned public compiler inputs. A licensed
tester can point it at their own `final.redscripts`; the helper does not copy,
package, or retain that game file.

![Sanitized terminal capture of the local diagnostic helper showing one Redscript match, one CET match, and network upload disabled](docs/assets/diagnostic-helper-preview.svg)

![Firearm, melee, and quickhack symbols converging into one permanent-health progression core](docs/assets/nexus/sanguine-adaptation-progression.png)

### Uninstall

1. Disable Sanguine Adaptation in its CET window and load the save once. This removes the active runtime health modifier.
2. Save and exit the game.
3. Remove the Sanguine Adaptation files from the two paths installed by the package.

Per-save counters can remain as inert save data after uninstall. Use the confirmed reset action before removal if you want the counters set to zero.

### Project status

Current worker evidence is in the
[Nexus public-beta preparation report](docs/evidence/2026-07-29-nexus-public-beta-preparation.md).
Real-bundle compilation, startup, and gameplay evidence remain open. A license
has not been selected for the source. The owner can distribute the versioned
package through the Nexus page under its recorded page permissions. Do not
redistribute the source or package elsewhere without the owner’s permission.

For public-beta defects, post on the Nexus Posts tab with the game version,
dependency versions, other relevant mods, and reproduction steps. Include only
a short reviewed Sanguine-related log excerpt. Do not post a valued save, game
bundle, raw log, username, full local path, credential, or unrelated personal
data. The mod does not upload telemetry.
