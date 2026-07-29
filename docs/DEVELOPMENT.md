# Development

## Runtime layout

The install root is `mods/sanguine-adaptation`.

- `r6/scripts/sanguine_adaptation` contains Redscript gameplay behavior.
- `bin/x64/plugins/cyber_engine_tweaks/mods/sanguine_adaptation` contains CET configuration and UI behavior.

Copy the contents below that install root into the Cyberpunk 2077 installation directory for a development install.

## Deterministic checks

Run these commands from the Linux-native repository root:

```sh
pwd -P
python3 --version
python3 -m unittest discover -s tests -v
python3 scripts/package.py
```

Run the advisory API-contract suite from a local Windows PowerShell path:

```powershell
.\tools\redscript-contract\Invoke-SanguineContractCheck.ps1 -Prepare
```

The first run downloads the pinned Redscript 0.5.31 Windows CLI and public
`predef.redscripts` bootstrap bundle into `.tools/redscript-contract`. Both
assets must match `config/redscript-contract.json`. The suite then:

1. compiles the handwritten API declarations;
2. compiles a known-good control;
3. compiles the three Sanguine Adaptation Redscript files;
4. confirms that syntax, type, missing-member, and incorrect-wrapper controls
   fail.

This suite is an API-contract check. It does not prove that the declarations
match a current game bundle and does not prove startup or gameplay behavior.

Run the Windows-specific diagnostic checks from Windows PowerShell 5.1 or
later:

```powershell
.\tests\diagnostics\Run-Tests.ps1
```

The repository has no third-party test dependency. The tests validate the
progression model, source contract, forbidden capabilities, diagnostic
redaction and containment, contract controls, package contents, and
deterministic archive output.

## Package

```sh
python3 scripts/package.py --output dist/sanguine-adaptation-mvp.zip
```

The packager includes only files under these game-relative roots:

- `r6/scripts/sanguine_adaptation`
- `bin/x64/plugins/cyber_engine_tweaks/mods/sanguine_adaptation`

It rejects symbolic links and paths outside the mod install root. It uses fixed ZIP metadata so identical source produces identical archives.

The same command creates `dist/sanguine-adaptation-diagnostics.zip`. That
archive contains only the PowerShell entry point, its source module, and the
diagnostic guide. It contains no executable, DLL, game file, credential, or
upload configuration. The diagnostic archive is separate so installing the
game ZIP does not install the helper.

The command also creates
`dist/sanguine-adaptation-redscript-contract.zip`. This source-only archive
contains the pinned manifest, compiler runner, PowerShell entry point,
handwritten declarations, provenance, control fixtures, and an unchanged copy
of the mod Redscript source. It contains no executable, DLL, `.redscripts`
bundle, game file, credential, or upload configuration.

It also creates `dist/sanguine-adaptation-alpha-2.zip`. The alpha kit nests the
game, diagnostic, and contract packages without changing them. It adds a
compatibility manifest, SHA-256 checksum file, tester guide, and report
template. The archive uses fixed metadata and sorted, fixed entries.

The authoritative alpha target is `config/alpha-compatibility.json`. Changing
any packaged byte requires a new artifact ID and new dated evidence. Do not
silently replace an alpha kit that has already been sent to a tester.

## Live validation gate

The external validation sequence is:

1. Stage A compile-only: a licensed tester runs the contract helper against
   their own `final.redscripts`. The helper does not copy or retain the bundle.
2. Stage A startup: install through an isolated profile, reach the main menu,
   exit, and create a reviewed diagnostic report.
3. Owner review: classify the result as pass, fail, or blocked.
4. Stage B: begin the gameplay matrix only after explicit owner authorization.

Use a disposable save and record:

- Cyberpunk 2077 version
- RED4ext version
- redscript version
- Cyber Engine Tweaks version
- exact source commit

Complete these checks before release:

1. Compile Redscript with no error or warning caused by this mod.
2. Load a save, make one eligible kill in each method, save, exit, and reload.
3. Verify excluded civilians, police, MaxTac, NPC kills, environmental deaths, duplicate callbacks, and ambiguous methods.
4. Verify every preset boundary and the custom minimum and maximum.
5. Toggle the mod repeatedly and verify that health does not stack.
6. Change settings and verify that the previous modifier is removed.
7. Test reset cancellation and confirmation.
8. Test coexistence with the current Money On Kill release.
9. Disable, save, uninstall, reload, and verify that no health modifier remains.
10. Inspect CET and redscript logs for errors.
11. Run the diagnostic helper against the test installation. Inspect the ZIP
    and confirm that it contains only sanitized Sanguine-related information.

Record results in a new dated file under `docs/evidence`. Do not rewrite an older evidence report.

## Source review notes

- Keep kill detection in `NPCPuppet.OnDeath`. Do not add per-frame kill polling.
- Keep persistent state in the ScriptableSystem.
- Keep `settings.json` global and inside the CET mod directory.
- Do not use quest facts, base-attribute mutation, inventory mutation, network access, credentials, or paths outside the mod directory.
- Call every wrapped game method exactly once.
- Keep the optional diagnostic helper outside the CET runtime. It can read only
  the two allowlisted logs and must not upload, persist consent, or alter the
  game installation.
