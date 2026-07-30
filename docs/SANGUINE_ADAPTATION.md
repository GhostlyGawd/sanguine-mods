# Sanguine Adaptation

## Behavior contract

Sanguine Adaptation records a kill only when all of these conditions are true:

1. An `NPCPuppet` receives its death callback.
2. The death event directly identifies the player as the instigator.
3. The victim is not a civilian, police character, MaxTac character, or player companion.
4. The last attack is classified as firearm, melee, or quickhack.
5. The system has not processed the same victim entity during the current session.
6. The persistent schema version is supported.
7. The mod is enabled.

NPC-on-NPC kills, environmental deaths, duplicate callbacks, and ambiguous attack types do not count.

## Classification

- Quickhack: the last attack type is `Hack` or the last hit has the `QuickHack` flag.
- Melee: the last attack type is `Melee`.
- Firearm: the last attack type is `Ranged`.
- Any other result is ambiguous and does not count.

The classification uses the victim’s final hit data. Damage-over-time, indirect, redirected, and modded attack pipelines require live compatibility testing.

## Persistent state

The Redscript `SanguineAdaptationSystem` is authoritative for:

- schema version
- total eligible kills
- firearm kills
- melee kills
- quickhack kills

These fields are persistent and belong to the current save. The duplicate-victim cache, active player reference, runtime settings, and active health modifier are not persistent.

Schema version 1 is the only supported version. A different nonzero version fails closed: the system does not add counters or apply a health modifier.

## Progression

For enabled compatible state:

```text
milestones = floor(total eligible kills / kills per milestone)
health bonus = min(maximum bonus, milestones × health per milestone)
```

When disabled or incompatible, the applied health bonus is zero. Disabling retains all counters.

| Preset | Kills per milestone | Health per milestone | Maximum bonus |
| --- | ---: | ---: | ---: |
| Hardcore | 50 | 1 | 10 |
| Balanced | 25 | 1 | 20 |
| Accelerated | 10 | 2 | 40 |

Custom bounds are:

- kills per milestone: 5–200
- health per milestone: 1–10
- maximum bonus: 0–100

The system clamps values received from CET to these bounds.

## Runtime modifier

The system derives the bonus from authoritative counters. It removes the previous `Health` modifier before it creates and adds a replacement. A refresh never stacks modifiers. A zero bonus leaves no modifier.

The player attachment callback reapplies the derived modifier after game attachment. The ScriptableSystem detachment callback removes an active modifier when a player reference is available.

## CET control surface

The CET window displays:

- total, firearm, melee, and quickhack counters
- current health bonus
- kills to the next milestone
- schema compatibility
- last attribution decision

It supports:

- enable and disable
- Hardcore, Balanced, and Accelerated preset buttons
- bounded Custom values
- milestone notifications
- debug logging
- a two-step confirmed reset

CET saves global settings to `settings.json` inside its own mod directory. A malformed file fails closed to defaults and is not overwritten until the user changes a setting.

## Compatibility

The death hook wraps `NPCPuppet.OnDeath` and calls the wrapped method exactly once. The player attachment hook also calls its wrapped method exactly once. The implementation does not replace either base method.

The CET update callback polls system status at a low frequency for UI synchronization. It does not poll for kills. Kill recording is event-driven through the death callback.

Money On Kill can remain installed because Sanguine Adaptation has its own namespaces, files, state, and modifier. Live coexistence testing is still required.

The experimental public beta targets Cyberpunk 2077 2.31 on Windows PC with Redscript
0.5.31, RED4ext 1.30.0, and Cyber Engine Tweaks 1.37.1. This target is
unverified until community evidence supplies a real-bundle compile, startup,
and gameplay result. The maintainer has no game installation and has not run
those checks.

The source passes a synthetic Redscript API-contract suite with positive,
syntax-error, type-error, missing-member, and wrapper-signature controls. The
suite uses minimal handwritten declarations. It does not contain game code and
does not establish that those declarations match Cyberpunk 2077 2.31.

## Diagnostic boundary

The gameplay mod does not read the global Redscript or CET logs. The optional
Windows diagnostic helper runs outside the game and CET sandbox. It reads only
the two allowlisted logs and creates a local sanitized report. It does not
change gameplay state or upload data. The separate
[diagnostic contract](DIAGNOSTICS.md) is authoritative for that helper.

## Removal and reset

Disable the mod and load the save once before file removal. This causes the system to remove its active runtime modifier. Saving afterward preserves the counters without the modifier.

The reset command sets all four persistent counters to zero and refreshes the modifier. The CET UI requires two separate button presses to confirm reset.

## Known limits

- No installed-game compilation result exists.
- No supported game installation is available for save/load, attribution, modifier, uninstall, or coexistence tests.
- Civilian and police checks rely on current game APIs and need validation after game updates.
- The MVP does not count nonlethal takedowns.
- The MVP does not provide custom HUD assets, perk trees, contracts, or method-specific rewards.
- Public-beta feedback is manual through Nexus Posts. The mod contains no
  telemetry and performs no upload.
