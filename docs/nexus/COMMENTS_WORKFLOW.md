# Nexus Comments Workflow

Nexus Posts are the primary feedback channel for the Sanguine Adaptation public
beta. The mod does not send telemetry.

## Review each report

1. Confirm the game and framework versions.
2. Separate installation or dependency errors from Sanguine behavior defects.
3. Ask for the smallest repeatable sequence.
4. Ask for only the relevant Sanguine log excerpt.
5. Remove personal data before copying evidence into the repository.
6. Reproduce offline when a deterministic model or contract test can cover the
   report.
7. Record accepted defects in a dated evidence file.
8. Update source, tests, listing copy, changelog, and known limits together.
9. Publish a new versioned file. Never replace an existing Nexus archive in
   place.

## Suggested author reply

> Thanks for the report. Please add your Cyberpunk 2077, RED4ext, redscript,
> and CET versions, the other combat or health mods you use, and the shortest
> steps that reproduce the problem. If a log contains a Sanguine-related error,
> post only that reviewed excerpt. Do not post a save, raw log, username, full
> local path, credential, or `final.redscripts`.

## Classification

- **Confirmed:** evidence identifies a Sanguine defect.
- **Needs detail:** the report lacks version or reproduction information.
- **Dependency issue:** a required framework is missing or incompatible.
- **Compatibility issue:** another mod changes the same hook or health behavior.
- **Expected behavior:** the report matches the documented contract.
- **Unable to classify:** available evidence is insufficient.
