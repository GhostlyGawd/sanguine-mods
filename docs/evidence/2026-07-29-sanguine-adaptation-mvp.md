# Sanguine Adaptation MVP Evidence — 2026-07-29

## Scope

This report covers the first source implementation. It separates deterministic repository evidence from live Cyberpunk 2077 evidence.

## Environment

- Repository: `GhostlyGawd/sanguine-mods`
- Branch at task start: `main`
- Baseline commit: `48856a0`
- Runtime workspace: D-backed Ubuntu WSL, Linux-native repository path
- Game installation: unavailable
- Redscript compiler: unavailable
- Cyber Engine Tweaks runtime: unavailable

## Evidence matrix

| Sequence | Failure injection | Expected semantic outcome | Durable evidence | Test |
| --- | --- | --- | --- | --- |
| First eligible firearm kill | Direct player ranged death | Firearm and total counters increase by one | Source contract and fixture | `test_firearm_classification_contract` |
| First eligible melee kill | Direct player melee death | Melee and total counters increase by one | Source contract and fixture | `test_melee_classification_contract` |
| First eligible quickhack kill | Direct player hack death | Quickhack and total counters increase by one | Source contract and fixture | `test_quickhack_classification_contract` |
| Excluded victim | Civilian, police, MaxTac, or companion | Counters and bonus do not change | Attribution source checks | `test_exclusion_contract` |
| Wrong instigator | NPC or missing player instigator | Counters and bonus do not change | Attribution source checks | `test_player_attribution_contract` |
| Duplicate callback | Same entity appears twice in cache | Only the first event can count | System cache source | `test_duplicate_guard_contract` |
| Ambiguous attack | Attack type is outside the three categories | Counters and bonus do not change | Classification default | `test_ambiguous_attack_fails_closed` |
| Threshold boundary | Total changes from threshold minus one to threshold | Bonus increases by one configured milestone value | Progression fixture | `test_preset_boundaries` |
| Cap boundary | Computed bonus reaches or exceeds cap | Bonus equals cap | Progression fixture | `test_preset_caps` |
| Disable after progress | Enabled changes from true to false | Modifier is removed and counters remain | System lifecycle source | `test_disable_retains_counters_contract` |
| Repeated refresh | Configuration or attachment refresh repeats | Previous modifier is removed before replacement | Health source | `test_modifier_is_idempotent_contract` |
| Unsupported schema | Nonzero schema version is not 1 | Recording and modifier application stop | System schema checks | `test_schema_mismatch_fails_closed` |
| Reset cancelled | First reset button only | Counters remain unchanged | CET UI two-step state | `test_reset_requires_confirmation` |
| Reset confirmed | Second reset button | All counters become zero and modifier refreshes | CET and system source | `test_reset_requires_confirmation` |
| Package attempt | Source tree contains allowed files | Archive contains only approved game-relative roots | Package inspection | `test_package_contains_only_install_roots` |
| Package replay | Same source packaged twice | Archive SHA-256 values match | Temporary package artifacts | `test_package_is_deterministic` |
| Save/load | Exit and reload after progress | Per-save counters and derived bonus return | Live evidence missing: game unavailable | Integration skipped — Cyberpunk 2077, redscript, and CET |
| Money On Kill coexistence | Both mods installed | Both hooks work and rewards do not interfere | Live evidence missing: game and existing mod unavailable | Integration skipped — Cyberpunk 2077 and Money On Kill |
| Uninstall | Disable, save, remove files, reload | No Sanguine health modifier remains | Live evidence missing: game unavailable | Integration skipped — Cyberpunk 2077, redscript, and CET |

## Deterministic result

The repository checks ran from
`/home/<linux-user>/src/GhostlyGawd/sanguine-mods` with Python 3.12.3:

```text
python3 -m unittest discover -s tests -v
Ran 24 tests
OK
```

The package command completed:

```text
python3 scripts/package.py
SHA-256 6fca1fb03e6bf470013f6501e45ed85304ff662837c5004d46d2ab526002e1bc
```

The package SHA applies to the working tree at the time of this report. The archive is ignored build output, not a release artifact.

Codeweb mapped the implemented Python and Lua source as 36 symbols and 11 edges. Its structural review found no new duplication, cycle, lost-caller, or orphan regression. Codeweb does not parse the Redscript files in this repository, so manual and live Redscript review remains necessary.

## Live result

Required live validation is missing because the game, redscript compiler, and CET runtime are not installed in this environment. The implementation is not release-ready.

## Classification

- Required/proven: 24 deterministic progression, contract, documentation-alignment, and package tests; approved package roots; package replay determinism; source-level capability exclusions.
- Required/missing: Redscript compilation, save/load, live attribution, modifier lifecycle, coexistence, and uninstall.
- Recommended/proven: deterministic archive generation and a sanitized Mermaid architecture flow in the README.
- Integration skipped: Cyberpunk 2077, RED4ext, redscript, CET, and Money On Kill are unavailable.
- Implementation-defined/tested: preset boundaries, caps, custom bounds, attribution guard structure, duplicate guard structure, schema fail-closed behavior, two-step reset, no kill polling, and modifier replacement order.
