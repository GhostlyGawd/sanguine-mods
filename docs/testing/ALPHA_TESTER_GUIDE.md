# Sanguine Adaptation Alpha Tester Guide

> **Historical document:** The owner replaced this private staged handoff with
> the transparent Nexus public-beta workflow in `docs/nexus/LISTING.md`.
> Preserve this guide only as alpha-2 package history.

This kit is an unverified compile-test alpha. It is not a public beta or a
release. The repository owner decides when testing can advance to the next
stage.

## Target environment

Use this exact Windows PC environment:

| Component | Target |
| --- | --- |
| Cyberpunk 2077 | 2.31 |
| Redscript | 0.5.31 |
| RED4ext | 1.30.0 |
| Cyber Engine Tweaks | 1.37.1 |
| Phantom Liberty | Not required |

The target versions were checked on 2026-07-29 against the official
[Cyberpunk 2.31 patch notes](https://www.cyberpunk.net/en/news/51794/patch-2-31),
[Redscript 0.5.31 release](https://github.com/jac3km4/redscript/releases/tag/v0.5.31),
[RED4ext 1.30.0 release](https://github.com/WopsS/RED4ext/releases/tag/v1.30.0),
and [CET 1.37.1 release](https://github.com/maximegmd/CyberEngineTweaks/releases/tag/v1.37.1).

If any installed version differs, record the result as **blocked**. Do not
describe a version mismatch as a mod failure.

## Safety rules

- Use an isolated mod profile.
- Use a disposable save only when Stage B is authorized.
- Do not submit save files, game files, `final.redscripts`, raw logs, screenshots
  with personal information, or framework files.
- Do not continue after a checksum mismatch, Redscript compilation failure, or
  startup failure.
- Inspect every diagnostic report file before sharing it.
- Do not enable Stage B unless the repository owner gives explicit approval.

## Verify the kit

The kit contains two packages under `packages`. From the extracted alpha-kit
directory, run:

```powershell
Get-FileHash .\packages\sanguine-adaptation-mvp.zip -Algorithm SHA256
Get-FileHash .\packages\sanguine-adaptation-diagnostics.zip -Algorithm SHA256
Get-FileHash .\packages\sanguine-adaptation-redscript-contract.zip -Algorithm SHA256
```

Compare all three results with `CHECKSUMS.sha256`. Stop and report **blocked** if a
hash differs.

## Stage A: compile and startup

Stage A does not require gameplay or a save.

1. Record the exact game and framework versions in
   `reports/ALPHA_REPORT_TEMPLATE.md`.
2. Confirm that the checksums match.
3. Extract `packages/sanguine-adaptation-redscript-contract.zip` to a local
   directory outside the game installation.
4. From that directory, run:

   ```powershell
   .\tools\redscript-contract\Invoke-SanguineContractCheck.ps1 `
     -Prepare `
     -GameBundle 'C:\path\to\Cyberpunk 2077\r6\cache\final.redscripts'
   ```

   `-Prepare` downloads the pinned public Redscript CLI and bootstrap bundle.
   It performs no upload. The helper reads the tester-owned game bundle in
   place, writes only to a temporary directory, and does not copy or retain the
   bundle. Do not share the raw compiler output if it contains a personal path.
5. Record the licensed real-bundle compile result. Stop if it fails or is
   blocked.
6. Install `packages/sanguine-adaptation-mvp.zip` through the isolated profile
   or extract its game-root paths into the test installation.
7. Start Cyberpunk 2077.
8. Wait until the main menu appears.
9. Exit the game.
10. Extract `packages/sanguine-adaptation-diagnostics.zip` outside the game
   installation.
11. Follow `DIAGNOSTICS.md` and create a local sanitized report.
12. Inspect `report.json`, `redscript.txt`, and `cet.txt`.
13. Complete the Stage A section of the report template.

Use these results:

- **pass**: the licensed real-bundle helper compiles the source, startup
  Redscript compilation has no error caused by Sanguine Adaptation, CET loads
  the mod, and the game reaches the main menu.
- **fail**: the exact target environment produces a Sanguine-caused compile or
  startup error.
- **blocked**: the environment, checksum, installation, or evidence is not
  suitable for a valid result.

Stop after Stage A. Send only the completed report template and the reviewed
diagnostic ZIP through the channel selected by the repository owner.

## Stage B: controlled gameplay

Stage B is locked until the repository owner approves it after a Stage A pass.
Use a disposable save and test:

1. One eligible firearm kill.
2. One eligible melee kill.
3. One eligible quickhack kill.
4. Civilian, police, MaxTac, companion, NPC, environmental, duplicate, and
   ambiguous-method exclusions.
5. Save, exit, reload, and counter preservation.
6. Repeated enable and disable operations without modifier stacking.
7. Settings changes and replacement of the previous modifier.
8. Reset cancellation and confirmed reset.
9. Disable, save, uninstall, and reload.
10. Reinstall after the uninstall check.
11. A clean profile with only required frameworks.
12. A separate profile with Money On Kill.

Record each result separately. A failure in one check does not convert an
untested check into a pass.

## Cleanup

For Stage A, remove the installed Sanguine Adaptation files through the
isolated profile before returning to normal play.

For Stage B, follow the in-mod disable and save procedure before uninstalling.
Then remove the isolated test profile and disposable save according to the
tester’s local backup policy.
