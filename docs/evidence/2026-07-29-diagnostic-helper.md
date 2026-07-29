# Sanguine Diagnostic Helper Evidence — 2026-07-29

## Scope

This report records worker-phase evidence for the optional local diagnostic
helper. It does not claim validation against a real Cyberpunk 2077
installation or authorize an upload receiver.

## Implemented boundary

- The gameplay ZIP remains unchanged and contains no diagnostic script.
- A separate source-only ZIP contains the PowerShell entry point, module, and
  diagnostic guide.
- The helper reads only the current Redscript log and global CET log under a
  caller-selected game root.
- The helper extracts bounded Sanguine-related excerpts and redacts absolute
  paths, email addresses, IP addresses, and credential-like values.
- The helper creates a local three-file ZIP after confirmation.
- The helper contains no upload, HTTP, socket, subprocess, scheduled-task, or
  automatic-start capability.

## Deterministic evidence

Windows PowerShell 5.1 ran the synthetic security and lifecycle suite:

```text
PASS: 40 diagnostic-helper assertions
```

The suite proved:

- relevant Redscript and CET lines are retained;
- unrelated mod lines are excluded;
- tested personal and credential-like values are redacted;
- missing, malformed, and oversized logs fail safely;
- the source logs remain unchanged;
- cancellation creates no report;
- a junction in an input path is rejected;
- the report contains exactly `report.json`, `redscript.txt`, and `cet.txt`;
- the source contains none of the prohibited network, subprocess, persistence,
  or automatic-start commands in the test allowlist.

Python 3.12.3 ran the repository suite:

```text
Ran 27 tests
OK
```

The game package retained SHA-256:

```text
d8b5a1ba5975401127d9e95e384ac1312885f254f6201fd1365bb606625bf5be
```

The source-only diagnostic package produced SHA-256:

```text
66c999aca32ac490697aa6a697b7694a83d2ff38bce1929b33eec72d7728d18d
```

The terminal visual at `docs/assets/diagnostic-helper-preview.svg` is a
sanitized rendering of the synthetic fixture output from this validation run.
It is not evidence from a live game installation.

## Documentation alignment

- **Required conflict:** none found after reconciliation.
- **Implementation-defined omission:** resolved by adding the data contract,
  commands, failure behavior, and manual sharing boundary.
- **Documentation-only drift:** the earlier broad file-access statement now
  distinguishes the installed mod from the separate helper. One personal path
  in preserved MVP evidence was sanitized without changing the historical
  result.
- **Recommended gap:** a real tester has not yet run the helper against current
  game logs.
- **Reviewed and unaffected:** progression, attribution, health calculation,
  save state, uninstall behavior, and Money On Kill isolation did not change.

## External validation

A trusted tester with a licensed, current game installation must still:

1. run the helper with both logs present;
2. inspect all three report files for unrelated or personal data;
3. confirm that the game and logs remain unchanged;
4. confirm usable instructions under the tester's PowerShell execution policy;
5. send only the reviewed report through the selected manual defect channel.

No backend, upload endpoint, deployment, commit, push, release, or publication
was performed.
