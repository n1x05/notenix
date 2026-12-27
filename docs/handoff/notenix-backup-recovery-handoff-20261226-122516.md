2026-12-26 12:25:16 +0100

Every claim below was true at this time, but may have moved on. Check branches,
worktrees, documentation, package capabilities, and deployment state before
acting.

# Handoff: Notenix backup and recovery

## Objective

Continue designing optional desktop backup and recovery for Notenix, including
versioned recovery points, browser and desktop settings, a first-run recovery
choice, and multiple possible storage providers. The user asked about Deja Dup,
Restic GUIs, desktop online accounts, and whether Kanal should integrate an
existing backup tool. No engine, provider, GUI, or final design was approved.

Read `cajg/docs/adr/0003-notenix-backup-recovery.md` for the proposed direction,
alternatives, unresolved questions, and safety requirements. It is an untracked
document in Cajg, created at the user's request; it is not an implemented or
accepted decision. Notenix is an independent desktop flake and owns its code.
Read Basic Memory project `notenix`, note
`memories/restore-branch-and-recovery-safety.md`, for the historical branch risks.

## Suggested skills

Invoke `domain-modeling` when resolving terminology or recording decisions,
`documentation-writer` for user-facing documentation, and `bm-shared-memory`
when consulting or proposing updates to shared project knowledge. If the user
requests a test-first implementation or integration tests, also invoke `tdd`.

## State and cautions

- Notenix's worktree was clean on `unstable`; local `feat/restore` pointed to
  `9afb7e8` and contained the historical Nextcloud restore implementation.
  Inspect both refs and source again; it is not established that the branch was
  merged or that restoration was tested end to end.
- The earlier session briefly fixed a Kanal duplicate `set-features` parser
  issue in the worktree; the later clean checkout does not establish that fix is
  present in `feat/restore`. Inspect the current branch before relying on it.
- Cajg was on `feat/nixos-openclaw-container` with unrelated modified and
  untracked files. Preserve all existing changes and do not switch, rebase,
  commit, push, or deploy without an appropriate request.
- Prior claims about Deja Dup internals, automatic Nextcloud sync completion,
  and Restic repositories inside synced folders require independent
  verification. A directory existing does not prove a backup is ready.
- No changes to the backup implementation, local user profiles, credentials,
  Nextcloud configuration, or live machines were made in this handoff task.

## Next steps

1. Recheck the latest branch, ADR, memory and current package documentation.
2. Resolve the open design decisions in the ADR with the user before treating
   recommendations as accepted requirements.
3. Prototype the smallest suitable existing backup and recovery flow with
   disposable profiles and storage; test interrupted sync, running browsers,
   profile preservation, restore failures, and usable restored application data.
4. Implement only after the design is agreed; validate the real first-run and
   recovery experience separately from Nix evaluation and builds.