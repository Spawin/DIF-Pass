# Firebase foundation + audit-to-cloud (design)

**Date:** 2026-09-24
**Status:** approved, ready for implementation plan

## Goal

Introduce Firebase into DIF Pass for the first time (the app currently has
zero network dependencies) and use it for exactly one thing in this spec:
an opt-in, anonymous forwarding of the existing local usage-audit events
(see [docs/superpowers/specs/2026-09-11-lot-e-usage-audit-design.md](2026-09-11-lot-e-usage-audit-design.md))
to Firebase Analytics, available to every user - free and paid alike.

This is the first of two specs. A second, separate spec
([2026-09-24-firebase-cloud-backup-design.md](2026-09-24-firebase-cloud-backup-design.md))
covers a paid/entreprise-only cloud backup feature that reuses the Firebase
project set up here but depends on entitlement work owned by another
session. This spec has no such dependency and can be implemented now.

## Why Firebase Analytics, not a custom pipeline

Lot E's audit design has a stated privacy principle: "no stable
cross-session identifier" - a random session ID generated in memory on
each launch, never persisted. Firebase Analytics assigns every install a
persistent App Instance ID that survives restarts, which is in tension
with that principle.

Decision: accept this trade-off. Firebase Analytics is free, requires no
backend code, and gives immediate dashboards for the exact question Lot E
was built to eventually answer (e.g. "is the 1.8s check-in feedback delay
right?"). The App Instance ID identifies an installation, not a person -
no name, photo, or business data ever reaches it, and the app never links
it to any beneficiary/event/ticket record. This is documented plainly in
the new consent text and in the privacy policy, and the user can erase it
at any time (see Consent UI below).

## Scope boundary with cloud backup

Nothing in this spec touches beneficiary data, the SQLite backup file, or
any personal/identifying content. Only the six existing Lot E event types
(already stripped of names, IDs, and business content by design) are
forwarded. The paid cloud-backup feature in the companion spec is
entirely separate - different consent screen, different Firebase products,
different Data Safety disclosure category.

## Architecture

### New dependencies

Added via `flutter pub add firebase_core firebase_analytics`, which
resolves to whatever is current stable at implementation time (no version
pinned in this design - the implementation plan should run the actual
command rather than copy a version number that may already be stale).

No `firebase_auth`, `cloud_firestore`, or `firebase_storage` here - those
belong to the cloud-backup spec.

### Firebase project setup (one-time, manual)

1. Create the Firebase project (`dif-pass`) in the Firebase console.
2. Register the Android app (`com.difcorporation.difpass`) and the iOS
   app.
3. Upgrade the project to the Blaze (pay-as-you-go) plan. Not required for
   Analytics itself, but required later for Cloud Storage in the
   companion spec - doing it once now avoids a second migration. Set a
   budget alert (e.g. 1 EUR) in Google Cloud Billing as a safety net.
4. Download `google-services.json` (Android) and
   `GoogleService-Info.plist` (iOS). Do not commit either file.

### Secrets handling (mirrors the existing keystore pattern)

Following [docs/release-playbook.md](../../release-playbook.md)'s existing
pattern for the release keystore:

- `android/app/google-services.json` and
  `ios/Runner/GoogleService-Info.plist` are added to `.gitignore`.
- Their base64-encoded contents are stored as new GitHub repository
  secrets: `GOOGLE_SERVICES_JSON_BASE64` and
  `GOOGLE_SERVICE_INFO_PLIST_BASE64`.
- The "Build release" GitHub Actions workflow gains a decode step for each
  (mirroring the existing `KEYSTORE_BASE64` decode step) before the Flutter
  build runs.
- Local development: each developer downloads their own copy of the two
  files from the Firebase console and places them at the paths above,
  exactly like `android/key.properties` today.

### `AuditLogger` changes

`AuditLogger` (`lib/core/audit/audit_logger.dart`) gains one new
constructor field and one new setting:

```dart
class AuditLogger {
  AuditLogger({
    required bool enabled,
    required bool cloudEnabled,
    required File Function() fileResolver,
    required AnalyticsSink analyticsSink,
  }) : ...

  void setCloudEnabled(bool value); // mirrors setEnabled
}
```

`AnalyticsSink` is a small new interface
(`lib/core/audit/analytics_sink.dart`):

```dart
abstract class AnalyticsSink {
  void logEvent(String name, Map<String, Object> parameters);
}
```

Two implementations:
- `FirebaseAnalyticsSink` (production), a thin wrapper around
  `FirebaseAnalytics.instance.logEvent(...)`. Not unit-tested at this
  boundary, matching this project's existing convention for platform-
  channel calls (`ImagePicker`, `MobileScannerController`).
- `FakeAnalyticsSink` (test), records calls in a list for assertions.

Each existing `logX` method's body becomes: build the event map (as
today) -> if `_enabled`, append it locally (as today) -> if `_enabled &&
_cloudEnabled`, also call `_analyticsSink.logEvent(name, map)`. Cloud
sending is always a subset of local logging: turning local audit off also
stops cloud sending, even if the cloud toggle itself is still on. This
avoids a confusing "sending to cloud but not logging locally" state.

The `try/catch` silent-failure wrapper already documented for local writes
extends to the analytics call: a failed or slow network call must never
throw into caller code, same reasoning as the existing audit logger.

### `AppSettings` / `AppSettingsNotifier`

Add `auditCloudEnabled` (bool, default `false`), with
`saveAuditCloudEnabled` / `setAuditCloudEnabled`, mirroring the existing
`auditEnabled` pair exactly.

## Consent UI

In the existing Settings screen
([settings_screen.dart](../../../lib/features/backup/presentation/screens/settings_screen.dart)),
directly below the existing local-audit section:

- A short explanatory paragraph (FR/EN, no accents in French): these same
  events are also sent to Google Analytics for Firebase to help improve
  the app across all users; this uses an anonymous per-install identifier,
  never your name or business data; it requires the local audit toggle
  above to also be on; it can be turned off or erased at any time.
- A `Switch` bound to `AppSettings.auditCloudEnabled`, disabled (greyed
  out) when `auditEnabled` is off, with a short inline hint explaining why.
- A `TextButton` "Supprimer les statistiques cloud" (destructive style),
  always enabled, calls `FirebaseAnalytics.instance.resetAnalyticsData()`
  and shows a confirmation snackbar. This is independent of the local
  "Supprimer les donnees d'audit" button - each erases its own side.

## Privacy policy & Play Store

- New static privacy policy page, hosted on Firebase Hosting (same
  project), source lives in the repo under `hosting/privacy/index.html`,
  deployed manually via `firebase deploy --only hosting` (no CI automation
  for this - infrequent changes, per YAGNI). Documents: what is collected
  (the six anonymous event types, the per-install identifier), that no
  personal or business data is included, retention (Google Analytics'
  standard retention, configurable in the Firebase console), how to
  request erasure (in-app button, described above), and a contact address.
- `docs/release-playbook.md` gains a short section documenting the Firebase
  Hosting deploy step and the two new secrets, alongside the existing
  keystore section.
- Play Store Data Safety form: add "App activity" / "Diagnostics" as
  collected data, purpose "Analytics", optional (user-controlled),
  encrypted in transit (Firebase default), with a link to the new privacy
  policy URL. "Personal info" and "Photos" remain "No" - unaffected by this
  spec.

## Testing

- `AuditLogger` unit tests (extend the existing suite): with
  `cloudEnabled: true` and `enabled: true`, each `logX` call also invokes
  `FakeAnalyticsSink.logEvent` with the expected name/params; with
  `cloudEnabled: true` and `enabled: false`, no analytics call happens;
  `setCloudEnabled` toggles live behaviour without recreating the logger,
  mirroring the existing `setEnabled` test.
- `AppSettings` / `AppSettingsNotifier` tests: extend the existing pattern
  for `auditCloudEnabled` default/save/load.
- `SettingsScreen` widget tests: the cloud switch is disabled when the
  local switch is off; enabling local then cloud persists both; the
  "Supprimer les statistiques cloud" button calls the injected fake
  analytics reset (inject via provider override, same pattern as the
  existing delete-audit-data test).
- No test covers `FirebaseAnalyticsSink` itself or the actual Firebase
  project wiring (platform-channel boundary, same established convention
  as `ImagePicker`) - this only matters when the app actually runs.

## Out of scope

- `firebase_auth`, `cloud_firestore`, `firebase_storage`, and anything
  related to the paid cloud-backup feature - see the companion spec.
- Any change to what the six Lot E event types record, or to the local
  `audit.jsonl` file format or retention.
- CI automation for the Firebase Hosting deploy.
- A dedicated first-run consent screen - this follows Lot E's existing
  settings-toggle pattern rather than an interruption, since the data is
  anonymous and non-identifying (unlike the companion spec's photo-
  inclusive backup, which does get a dedicated consent screen).
- Formal legal review of the privacy policy text - the page describes what
  the code actually does; legal sign-off is a separate, non-technical task
  before a production Play Store submission.

## Risks and notes

- **Blaze plan requires a card on file even though this spec's own usage
  (Analytics) is free.** The card is needed for the companion spec's
  Cloud Storage, added here to avoid a second billing migration. A budget
  alert mitigates surprise cost.
- **App Instance ID persistence** is a deliberate, documented trade-off
  against Lot E's original "no stable identifier" principle - see the
  rationale above. If this is ever judged unacceptable, the fallback is
  the custom Firestore pipeline considered and rejected during design
  (more engineering work, no ready-made dashboards).
- **Two independent booleans (`auditEnabled`, `auditCloudEnabled`) with an
  AND gate** rather than a single combined setting - chosen so a user who
  already has local audit on doesn't get silently opted into cloud
  sending, and so turning local audit off can't leave cloud sending
  active by accident.
