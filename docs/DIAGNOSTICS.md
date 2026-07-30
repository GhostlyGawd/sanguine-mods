# Sanguine Adaptation Diagnostics

The diagnostic helper creates a local, sanitized report for a Sanguine
Adaptation defect. It does not upload the report or contact a network service.
The tester decides whether to share the resulting ZIP.

## Contents

The helper reads these files under a selected Cyberpunk 2077 installation:

- `r6/logs/redscript_rCURRENT.log`
- `bin/x64/plugins/cyber_engine_tweaks/cyber_engine_tweaks.log`

It retains only Sanguine-related lines and limited surrounding context. It
removes absolute paths, usernames in paths, email addresses, IP addresses, and
credential-like values. Each input and output has a strict size limit.

The report ZIP contains exactly:

- `report.json`
- `redscript.txt`
- `cet.txt`

The report can include the Sanguine Adaptation, game, Redscript, and CET
versions when the helper can detect them. It also includes a random report ID
and the UTC creation time. It does not include save files, screenshots, crash
dumps, hardware identifiers, account identifiers, or a mod list.

## Create a report

1. Extract `sanguine-adaptation-diagnostics.zip` outside the Cyberpunk 2077
   installation.
2. Open Windows PowerShell in the extracted directory.
3. Run:

   ```powershell
   .\Collect-SanguineDiagnostics.ps1 -GameRoot "D:\Games\Cyberpunk 2077"
   ```

4. Review the preview. Enter `y` only if you want to create the local report.
5. Open the resulting ZIP and inspect all three files before sharing it.

The helper writes to `SanguineDiagnostics` on the current user's desktop by
default. Use `-OutputDirectory` to select a different location outside the game
installation.

If Windows reports that either downloaded PowerShell file is not digitally
signed, inspect both source files first. Then remove the downloaded-file marker
from only these two files:

```powershell
Unblock-File .\Collect-SanguineDiagnostics.ps1
Unblock-File .\SanguineDiagnostics.psm1
```

Do not weaken the machine-wide PowerShell execution policy.

For a noninteractive local export:

```powershell
.\Collect-SanguineDiagnostics.ps1 `
    -GameRoot "D:\Games\Cyberpunk 2077" `
    -OutputDirectory "D:\Reports" `
    -NonInteractive
```

`-NonInteractive` skips the local creation prompt. It does not enable an
upload.

## Failure behavior

- An invalid game root stops without a report.
- Missing logs produce a report that marks the log as unavailable.
- A filesystem reparse point in an input path is rejected.
- An output directory inside the game installation is rejected.
- Cancellation creates no report.
- A partial report is removed after a processing failure.

The helper reads source logs with shared access and does not modify them. It
does not change the game, saves, configuration, registry, scheduled tasks, or
startup behavior.

## Submit a report

Nexus Posts are the primary public-beta feedback channel. Do not attach the full
ZIP to a public post. Open the report and post only the short, relevant,
reviewed Sanguine excerpt with the version and reproduction information in
`docs/nexus/LISTING.md`.

Do not post a save file, game bundle, `final.redscripts`, raw log, username,
full local path, credential, or unrelated personal data. The helper and mod do
not upload telemetry.
