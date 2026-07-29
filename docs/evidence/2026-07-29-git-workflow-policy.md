# Git Workflow Policy Evidence — 2026-07-29

## Decision

The repository owner authorized normal feature-branch commits and pushes as
work progresses. Agents can create and clean branches when required, subject
to preservation and identity safeguards.

This decision does not authorize merges, force-pushes, rewritten history,
tags, releases, repository-setting changes, Nexus publication, or deletion of
branches that contain unique or unreviewed work.

## Implemented policy

`AGENTS.md` version `1.0.0` records:

- the `agent/` branch prefix;
- validated logical checkpoints;
- upstream feature-branch pushes;
- repository-scoped identity checks before commits and pushes;
- protected merge, rewrite, release, and settings boundaries;
- cleanup eligibility only after integration or explicit obsolescence;
- active, validated, pushed, blocked, integrated, and obsolete states;
- one durable workpad and dated evidence destinations;
- hook order, credential boundaries, and failure preservation.

## Live evidence

The initial implementation checkpoint passed the installed identity guard for
the commit author, committer, and push roles. Commit `8692e4f` was pushed to:

```text
agent/sanguine-adaptation-alpha-kit
```

The branch remains active because it contains the current unmerged handoff.
Cleanup is not eligible.

No names, email addresses, account identifiers, identity fingerprints, or
credentials are recorded in this report.

## Alignment classification

- **Required conflict:** resolved. The workpad previously prohibited commits
  and pushes; it now reflects the owner’s newer decision.
- **Implementation-defined omission:** resolved by the root repository policy,
  Project Specification boundary, workpad state, and contract test.
- **Documentation-only drift:** resolved in the current handoff status.
- **Recommended gap:** no merge or branch-cleanup workflow has been exercised.
- **Reviewed and unaffected:** mod behavior, alpha artifacts, diagnostic
  behavior, privacy claims, and external tester gates did not change.
