# Repository Agent Policy

Policy version: `1.0.0`

## Scope and precedence

This policy applies to the complete `sanguine-mods` repository.

System and developer instructions take precedence. The applicable global
`AGENTS.md` applies next. This file supplies repository-specific workflow.
A newer explicit owner decision supersedes an older repository workflow
decision when both have the same instruction authority.

Agents must read this file at the start of repository work and after this file
changes. There is no dynamic configuration or template renderer.

## Git workflow

| Field | Type | Default | Validation |
| --- | --- | --- | --- |
| Branch prefix | fixed string | `agent/` | Material work from the default branch must use this prefix |
| Remote | fixed string | `origin` | Stop if it does not resolve to this repository |
| Checkpoint | enum | validated logical change | Do not commit a failing or mixed checkpoint |
| Push | enum | after checkpoint | Push the active feature branch with upstream tracking |
| Cleanup | enum | integrated or obsolete | Preserve every branch with unique or unreviewed commits |

- Commit validated logical checkpoints and push the active feature branch as
  work progresses.
- Stage only files that belong to the current scope.
- Keep `user.useConfigOnly=true`.
- Run the installed repository-scoped identity guard before every commit and
  push. Stop on a mismatch.
- Never bypass hooks, supply an author override, force-push, rewrite history,
  merge, tag, release, or change repository settings without explicit owner
  authorization for that action.
- Delete a local or remote feature branch only after confirming that it is
  merged or explicitly obsolete and contains no unique work or preserved
  handoff state.

## State and handoff

| State | Meaning | Required action |
| --- | --- | --- |
| Active | Work is in progress | Preserve the branch and update `docs/WORKPAD.md` |
| Validated | Relevant deterministic checks pass | Commit one logical checkpoint |
| Pushed | The remote feature branch contains the checkpoint | Record the branch in the handoff |
| Blocked | Identity, validation, scope, or remote checks fail | Do not commit or push |
| Integrated | The owner-authorized merge is confirmed | Branch cleanup can become eligible |
| Obsolete | The owner explicitly abandons the branch | Clean only after verifying no unique work |

`docs/WORKPAD.md` is the single durable workpad. It owns the active outcome,
plan, one documentation-alignment table, validation state, external gates,
next owner, and resume route. Dated evidence belongs under `docs/evidence`.

## Hooks, credentials, and failure behavior

The expected order is:

1. Run relevant tests and package checks.
2. Run the identity guard in current-identity mode.
3. Commit through the configured pre-commit hook.
4. Scan the resulting commit identity.
5. Run the identity guard again.
6. Push through the configured pre-push hook.

Credentials remain in the host GitHub and Git configuration. Do not store,
print, copy, or pass tokens, names, email addresses, identity fingerprints, or
account configuration through repository files or child-process variables.

If a hook, identity guard, test, or push fails, preserve the branch and
worktree. Diagnose the failure. Do not weaken the guard or silently retry with
different identity settings.

## Validation

Run from the Linux-native repository root:

```sh
python3 -m unittest discover -s tests -v
python3 scripts/package.py
git diff --check
```

Run the Windows diagnostic suite when its source or contract changes:

```powershell
.\tests\diagnostics\Run-Tests.ps1
```

This policy has no typed runtime configuration, unknown keys, template
variables, or dynamic reload. Therefore, configuration parsing and
invalid-config tests are not applicable.
