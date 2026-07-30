# Sanguine Adaptation — Nexus Listing

## Page fields

- **Name:** Sanguine Adaptation
- **Version:** 0.1.0
- **Category:** Gameplay
- **Summary:** Grow stronger from combat. Firearm, melee, and quickhack kills feed one configurable, capped permanent-health progression track.
- **Tags:** Gameplay; Fair and balanced; English
- **Adult content:** No
- **Primary language:** English
- **Requirements:** RED4ext; redscript; Cyber Engine Tweaks
- **Main file:** `Sanguine-Adaptation-0.1.0-beta.zip`
- **Main file category:** Main Files
- **Main file description:** Experimental public beta. Install all included folders into the Cyberpunk 2077 game directory. Use a disposable save first.

## About this mod

**Sanguine Adaptation — Grow Stronger. Kill by Kill.**

Night City changes you. This mod makes that change permanent.

Sanguine Adaptation turns eligible player-attributed combat kills into one capped health progression track. Firearm, melee, and quickhack kills have separate counters, but every valid kill moves the same Adaptation total forward.

## Public beta notice

This is an **experimental public beta**.

The source and package pass deterministic tests and an offline Redscript API-contract check. The maintainer does not have a Cyberpunk 2077 installation and has not performed a game compile, startup, save, or gameplay test.

Use a disposable save first. If the mod causes a Redscript error or does not behave as described, post a report on the Nexus **Posts** tab. Community reports will guide updates.

The mod contains no telemetry and sends no data. Reports are manual.

## Features

- One permanent-health progression track
- Separate firearm, melee, and quickhack counters
- Player-attributed kills only
- Civilian, police, MaxTac, companion, NPC, environmental, duplicate, and ambiguous kills fail closed
- Three included presets
- Bounded custom settings
- Configurable maximum bonus
- Enable and disable control
- Two-step progress reset
- One removable health modifier that does not intentionally stack
- Lightweight Redscript and CET implementation
- No quest-fact, inventory, or network changes

## Presets

- **Hardcore:** 50 kills per milestone, +1 health per milestone, maximum +10
- **Balanced:** 25 kills per milestone, +1 health per milestone, maximum +20
- **Accelerated:** 10 kills per milestone, +2 health per milestone, maximum +40

Custom settings support 5–200 kills per milestone, +1 to +10 health per milestone, and a maximum bonus from 0 to +100.

## Requirements

Use framework versions that support Cyberpunk 2077 2.31:

- RED4ext 1.30.0
- redscript 0.5.31
- Cyber Engine Tweaks 1.37.1

Phantom Liberty is not required.

## Installation

1. Install RED4ext, redscript, and Cyber Engine Tweaks.
2. Extract the Sanguine Adaptation archive into the main `Cyberpunk 2077` directory.
3. Confirm that Windows merged the included `r6` and `bin` folders with the game folders.
4. Start the game with a disposable save.
5. Open the Cyber Engine Tweaks overlay.
6. Open **Sanguine Adaptation** and select a preset.

The archive installs:

```text
r6/scripts/sanguine_adaptation/
bin/x64/plugins/cyber_engine_tweaks/mods/sanguine_adaptation/
```

## Uninstall

1. Disable Sanguine Adaptation in its CET window.
2. Load the save once so the runtime health modifier can be removed.
3. Save and exit.
4. Remove the two Sanguine Adaptation folders listed above.

Per-save counters can remain as inert save data. Use the confirmed reset action before removal if you want the counters set to zero.

## Compatibility and known limits

- Money On Kill remains a separate mod. The two mods use separate files and namespaces. Live coexistence is not yet verified.
- The mod does not count nonlethal takedowns.
- Damage-over-time, indirect, redirected, and heavily modded attack pipelines need community validation.
- Civilian and police exclusions depend on current game APIs.
- Persistent counters and save isolation are designed but not yet live-verified.
- The listing images are promotional artwork and a stylized settings mockup. They are not in-game screenshots.

## How to report a problem

Post on the Nexus **Posts** tab with:

- Cyberpunk 2077 version
- RED4ext version
- redscript version
- Cyber Engine Tweaks version
- other combat, health, or death-hook mods
- what happened
- steps to reproduce
- a short, reviewed Sanguine-related log excerpt, if available

Do not post save files, `final.redscripts`, raw logs, usernames, full local paths, credentials, or unrelated personal data.

Useful log paths:

```text
r6/logs/redscript_rCURRENT.log
bin/x64/plugins/cyber_engine_tweaks/cyber_engine_tweaks.log
```

## Permissions and credits

Use the same Nexus permission selections as Money On Kill:

- All included assets belong to the author or come from free-to-use resources.
- Do not upload the file to other sites.
- Ask before modifying or reusing included assets.
- Do not convert the file for other games.
- Do not use included assets in sold mods or files.
- Do not earn Donation Points from mods that use these assets.

Promotional artwork was generated for this project and finished with a repository-owned deterministic text-overlay script. No game screenshot, game logo, character, or third-party mod asset is included.

## Version 0.1.0

- Initial experimental public beta.
- Added persistent firearm, melee, quickhack, and total kill counters.
- Added capped health progression, presets, custom settings, CET status, enable/disable, and confirmed reset.
- Added fail-closed exclusions and duplicate-event protection.
- Added a no-telemetry support boundary and Nexus Posts feedback workflow.
