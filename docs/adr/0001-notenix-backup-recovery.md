# Notenix desktop backup and recovery

Status: proposed; the backup engine, storage providers, and user interface remain
undecided. This is a design record, not evidence that recovery works. Notenix
owns its own implementation; this Cajg document captures the cross-project
discussion at the user's request.

## Context

The user wants an optional first-run recovery choice, versioned recovery points
for machine configuration, desktop settings, and browser profiles, and a path
to providers beyond Nextcloud. They also asked whether existing desktop backup
tools or a Kanal integration could supply a unified backup and restore GUI.

The historical Notenix `feat/restore` implementation uses a Nextcloud folder
for configuration and live browser-profile symlinks. Folder existence is not
proof that the relevant backup has finished syncing; backup writes can race
recovery. Moving an existing profile and linking an incomplete or empty synced
directory may leave the user with the wrong profile and risk propagating
changes. Desktop configuration backup can also race first-run restoration.
The branch has not been validated as an end-to-end recovery solution.

## Proposed direction

Keep active browser profiles local and treat synchronization and versioned
backups as separate capabilities. Offer explicit recovery from a user-selected
point before enabling automatic backup writes to the same recovery set. An
empty local profile must never be treated as evidence that the remote backup
is absent, complete, or safe to replace. Preserve existing local data and the
recovery source until restoration succeeds; do not silently delete or overwrite
either. Recovery should require applications using the selected data to be
closed or use a verified application-consistent backup method.

Install and configure an appropriate storage client when that provider is
selected, but require user authentication through the provider's normal secure
flow. Creating local folders or launching a sync client does not configure an
account or prove initial sync completion. Define and test an explicit readiness
check before offering recovery or starting writes; handle offline, incomplete,
conflicting, or failed sync without inferring readiness from a directory alone.
Where a reliable readiness signal cannot be established, require explicit
verification or use a storage path with a verifiable direct backend.

Kanal could provide a small backup and recovery entry point while an established
backup engine and, where appropriate, an existing GUI handle backup data. Local
or removable storage and multiple remote providers are desirable; no provider,
engine, backup format, encryption policy, or integration contract is selected.

## Alternatives and trade-offs

- Directly syncing live profiles through Nextcloud is familiar but risks
  conflicting, incomplete, or inconsistent application data; sync is not a
  substitute for versioned recovery.
- Deja Dup offers a desktop-oriented backup and restore interface. Verify its
  current backend, provider support, scripting, retention, and recovery
  behavior before choosing it; prior discussion did not establish these facts.
- Restic offers versioned backups and supports several storage backends; assess
  its desktop GUI options, encryption and key recovery, and provider setup.
  A repository placed inside a general-purpose sync folder needs separate
  validation for multi-file consistency, locking, partial sync and concurrent
  writers; do not assume normal file sync preserves repository integrity.
- rclone can provide access to multiple remote services, but its provider
  authentication and its integration with the chosen backup engine need
  verification. Desktop online accounts do not automatically guarantee a
  usable backup destination or credential API.
- A separate backup application may already offer a better complete interface
  than custom Kanal screens; evaluate integration and accessibility before
  building a new GUI or introducing a background web service.

## Questions and validation

1. Choose the backup engine, GUI, provider support, encryption and recovery-key
   handling after checking current upstream capabilities and maintenance.
2. Specify when first-run recovery is offered, how initial synchronization and
   backup identity are verified, and how the user chooses restore or start new.
3. Decide which settings and profiles to include, retention, scheduling, and
   how backups behave when applications are running or the destination is full.
4. Define whether Kanal opens an existing tool or manages a dedicated workflow;
   distinguish NixOS configuration from per-user credentials and state.
5. Test first install, a new empty local profile, existing profile preservation,
   different hostnames, unavailable or incomplete backups, interrupted sync,
   failed moves, failed restores, concurrent writers, and retry or rollback.
   Verify actual application data and profile usability after recovery, not just
   successful commands. Browser secrets and sessions may not be portable across
   machines; test and document their limits without exposing credentials.