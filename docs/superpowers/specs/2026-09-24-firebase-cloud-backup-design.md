# Paid/entreprise cloud backup (design)

**Date:** 2026-09-24
**Status:** approved for design; implementation blocked on entitlement work

## Goal

Let a paid/entreprise user opt in to an automatic cloud upload of their
existing local backup (the same SQLite file
[file_backup_repository.dart](../../../lib/features/backup/data/file_backup_repository.dart)
already produces, now including the beneficiary photo column), instead of
only the current manual share-to-a-destination flow.

This is entirely a paid feature. Free users never see any part of this -
no toggle, no mention, no change to their existing local export/share
flow. This spec designs the mechanism and prepares the ground (identity
model, data paths, consent shape); it does not build the paid/entitlement
check itself. That check, and the retention-tier configuration for paying
customers, is owned by a separate, already-in-progress session working on
the entreprise licence/entitlement system. **Implementation of this spec
does not start until that entitlement check exists to gate it** - building
the upload mechanism without a real gate would ship a paid feature for
free.

## Relationship to the audit-cloud spec

Shares the same Firebase project as
[2026-09-24-firebase-audit-cloud-design.md](2026-09-24-firebase-audit-cloud-design.md)
(same `dif-pass` project, same Blaze plan, same secrets-handling pattern),
but adds different Firebase products (Auth, Firestore, Storage) for a
completely different purpose. No shared code between the two features
beyond the Firebase project itself.

## Identity & scoping model

The one piece of groundwork this spec lays for the entitlement session:
a single identity system, not two.

- Firebase Auth, two sign-in methods only: Google Sign-In and email/
  password. Phone/SMS or WhatsApp verification was considered and
  rejected - Firebase phone auth is not free beyond a tiny monthly quota,
  and WhatsApp OTP is not a native Firebase feature at all (would need a
  paid third-party provider).
- Every signed-in user gets a Firestore document at `users/{uid}`,
  containing at minimum `{ organizationId: String? }`, `null` for a solo
  paid user with no organisation.
- Backup data is stored at a path keyed by that same field:
  `orgs/{organizationId}/backups/latest` when `organizationId` is set,
  otherwise `users/{uid}/backups/latest`.
- When the entitlement session's organisation model lands, it only needs
  to set `organizationId` on the relevant `users/{uid}` documents (and,
  if a user already has a solo backup, move that one object from the
  `users/` path to the `orgs/` path) - no second auth system, no
  redesign of how backups are addressed.

This is the specific synergy point to flag to the entitlement session:
if it introduces its own notion of user/organisation identity
independently, the two will need reconciling later. Coordinating on this
one `organizationId` field now avoids that.

## Data stored

- **Cloud Storage** (`orgs/{id}/backups/latest.sqlite` or
  `users/{uid}/backups/latest.sqlite`): the exact bytes
  `FileBackupRepository.exportBackup()` already produces today - the full
  SQLite database file, including the beneficiary `photo` column. No
  transformation, no separate photo extraction.
- **Firestore** (`users/{uid}` or `orgs/{id}` document): metadata only -
  last upload timestamp, uploading device/app version. Never the backup
  content itself (that stays in Storage).

## Retention

Free tier does not apply here (the feature is entirely paid). For paid
users in this initial version: **latest version only** - each upload
overwrites the previous object at the same path. A configurable retention
window (e.g. keeping N previous versions for higher-tier plans) is
explicitly deferred to the entitlement session's own design, since it is
a monetisation/tiering decision, not a storage mechanism one. This spec's
storage layout (`.../backups/latest`) does not preclude adding
`.../backups/{timestamp}` objects later without a breaking change.

## Upload triggers

Two triggers, both active once enabled:

1. **On every local backup export** - `FileBackupRepository.exportBackup()`
   succeeding triggers a background upload attempt immediately after,
   with no additional user action.
2. **On a scheduled check** - once per day (exact mechanism - Flutter
   background task on app resume vs. a true OS-level scheduled job - is
   an implementation-plan decision, not a design one), the app checks
   whether the last successful cloud upload is more than 24 hours old and
   uploads the current local database if so.

Both paths call the same underlying upload function; a scheduled upload
and an export-triggered upload are not distinguished in Storage (both
just overwrite `latest`).

## Consent UI

Unlike the audit-cloud spec's settings-toggle pattern, this gets a
**dedicated consent screen**, shown the first time an eligible paid user
opens the cloud-backup entry point (from Settings), because the data
includes photos and personal information, not anonymous usage events:

- Plain-language explanation: what gets uploaded (a full copy of your
  event/beneficiary/ticket data, including any beneficiary photos), where
  (Firebase Cloud Storage), why (so you don't lose your data if this
  device is lost), and that it can be deleted at any time.
- An explicit checkbox: "J'autorise l'envoi de mes sauvegardes (y compris
  les photos des beneficiaires) vers le cloud."
- A "Activer la sauvegarde cloud" button, disabled until the checkbox is
  checked.
- Once accepted, the Settings screen shows a live status ("Derniere
  sauvegarde cloud : <date>") and a "Desactiver la sauvegarde cloud"
  toggle plus a separate destructive "Supprimer mes donnees cloud" button
  that deletes both the Storage object and the Firestore metadata
  document for that user/organisation.

## Privacy policy & Play Store

- Extends the same privacy policy page from the audit-cloud spec with a
  new section covering this feature: what is uploaded (including that
  photos are included), the legal basis (consent, via the explicit
  checkbox above), retention (latest version only, today), and how to
  request deletion (in-app button, same as above).
- Play Store Data Safety form: once this ships, "Personal info" (name),
  "Photos", and "Files and docs" all flip to "Yes" for users who opt in,
  purpose "App functionality" (backup/restore), marked as user-controlled
  and encrypted in transit (Firebase default TLS).

## RGPD posture (minimum viable, per explicit decision)

- Legal basis: explicit consent, captured via the checkbox above (not
  inferred, not bundled with other terms).
- Right to erasure: the in-app "Supprimer mes donnees cloud" button,
  available at any time, not just at opt-out.
- What is deliberately **not** built in this version: a formal Data
  Processing Agreement (DPA) between DIF Pass and a customer organisation,
  a documented/enforced retention-expiry policy beyond "latest version
  only", and a consent audit log. These are flagged as needed **before**
  DIF Pass is sold to an EU-based organisation as an entreprise product -
  the entitlement/entreprise session should treat this as a prerequisite
  checklist item when that sale becomes concrete, not as something this
  spec silently skips.

## Testing

- Cannot be fully specified until the entitlement session defines how a
  "paid" check is exposed to the rest of the app (a provider? a
  repository method?). The implementation plan for this spec should be
  written once that interface exists, so this section intentionally
  stays at the level of what needs covering, not literal test code:
  - The upload mechanism itself (given a signed-in user and bytes,
    correctly writes to the right Storage path and updates the Firestore
    metadata doc) is testable against the Firebase emulator suite,
    independent of the entitlement gate.
  - The gating itself (paid vs free sees/does not see the entry point) is
    a thin check against whatever the entitlement session exposes, tested
    there or here depending on where that logic ends up living.
  - Consent screen: checkbox must be checked before the button enables,
    matching the existing pattern this codebase already uses for other
    confirmation dialogs.

## Out of scope

- Building the entitlement/paid check itself - owned by the other
  session.
- Any retention tier beyond "latest version only".
- A formal DPA or retention-policy document - flagged above as a
  pre-sale prerequisite, not part of this implementation.
- Restoring a cloud backup back onto a different device (this spec is
  upload-only; restore-from-cloud is a natural follow-up but is not
  requested yet and is not designed here - YAGNI).
- Any change to the existing local export/share flow for free users.

## Risks and notes

- **This spec cannot be implemented in isolation.** It depends on the
  entitlement session's paid-check interface existing first. The
  implementation plan for this spec should not be written until that
  dependency is confirmed ready, to avoid building against a guessed
  interface that then needs rework.
- **Storage cost with photos included.** A full SQLite export including
  beneficiary photos could be several MB per organisation; "latest version
  only" bounds this to one object per paying customer, which should stay
  comfortably within or close to Blaze free-tier storage limits at
  expected early scale, but this should be revisited if/when the
  entitlement session adds multi-version retention tiers.
- **Restore-from-cloud is a real gap** users will likely ask for
  immediately after this ships (the whole point of a backup is restoring
  it) - explicitly out of scope here so it gets its own design rather
  than being bolted on ad hoc.
