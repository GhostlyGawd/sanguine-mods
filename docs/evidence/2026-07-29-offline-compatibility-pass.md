# Sanguine Adaptation Offline Compatibility Pass — 2026-07-29

## Scope

This report adds offline compatibility evidence without changing the live-validation status of the MVP.

## Tool and source provenance

- Stable redscript CLI: version 0.5.31
- Stable CLI SHA-256: `cdcbed2e0c943322bbcbbac4a9c62ef29adc5620e4b0934f0d2a31a8282b5b62`
- Public game-script snapshot: `CDPR-Modding-Documentation/Cyberpunk-Scripts` at `fce9ab7`
- Lua parser: `luaparse` 0.3.1

## Findings

The stable redscript CLI requires a Cyberpunk `final.redscripts` bundle for its `lint` and `compile` commands. The stable standalone CLI does not include the newer parser-only formatter command. Full Redscript type checking therefore remains unavailable without game data.

Public game-script source review confirmed:

- `NPCPuppet.OnDeath` is the death callback used by the attribution wrapper.
- `NPCPuppet.IsPlayerCompanion()` is public.
- `ScriptedPuppet.IsCharacterCivilian()` and `IsCharacterPolice()` are public.
- `NPCPuppet.GetLastHitAttackType()` and `HasLastHitFlag()` are private. The MVP accesses them through an added `NPCPuppet` method.
- `AIActionHelper.GetReactionPresetGroup()` returns `String`, not `CName`.

The last finding exposed an invalid comparison in the initial MVP source. The implementation now calls `victim.IsCharacterCivilian()` directly. This preserves the approved exclusion behavior and removes the type mismatch.

All four CET Lua files passed a Lua 5.3 syntax parse:

```text
npx --yes luaparse@0.3.1 -q <four CET Lua files>
exit 0
```

The complete deterministic suite passed after the compatibility fix:

```text
python3 -m unittest discover -s tests -v
Ran 24 tests
OK
```

The rebuilt package has SHA-256 `d8b5a1ba5975401127d9e95e384ac1312885f254f6201fd1365bb606625bf5be`.

## Evidence classification

- Required/proven: CET Lua syntax; referenced public game-script signatures; corrected civilian exclusion call.
- Required/missing: Redscript type checking against `final.redscripts`; CET runtime binding checks; save/load; in-game attribution; health modifier lifecycle.
- Recommended/proven: stable CLI download digest verification and source-snapshot provenance.
- Integration skipped: Cyberpunk 2077 runtime and proprietary compiled script bundle are unavailable.
- Implementation-defined/tested: direct public civilian predicate is covered by the source-contract test.

## Readiness

This pass improves offline confidence. It does not make the mod release-ready. Live closeout gates remain unchanged.
