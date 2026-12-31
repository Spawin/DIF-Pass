# Firebase audit-to-cloud Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Introduce Firebase into DIF Pass for the first time and forward the
existing local usage-audit events (Lot E) to Firebase Analytics, opt-in,
available to every user, free and paid alike.

**Architecture:** `AuditLogger` gains an `AnalyticsSink` seam and a second
independent `cloudEnabled` flag, AND-gated with the existing `enabled` flag
so cloud sending is always a subset of local logging. A new
`AppSettings.auditCloudEnabled` persists the user's choice, surfaced as a
second toggle in the existing Settings screen, disabled until local audit is
on. The real `FirebaseAnalyticsSink` and the Firebase SDK itself are wired in
once the project exists; a `NoopAnalyticsSink` default keeps every existing
call site and test compiling unchanged until then.

**Tech Stack:** Flutter/Dart, Riverpod, `firebase_core`, `firebase_analytics`,
existing ARB/`AppLocalizations` i18n, GitHub Actions.

**Spec:** [docs/superpowers/specs/2026-09-24-firebase-audit-cloud-design.md](../specs/2026-09-24-firebase-audit-cloud-design.md)

## Global Constraints

- All Flutter/Dart tooling runs through FVM: `fvm flutter ...`, `fvm dart ...`.
- French ARB copy has no accents.
- Commit messages: no `Co-Authored-By: Claude` trailer, no "Generated with
  Claude" line, no em dashes anywhere.
- All existing tests must still pass at the end of every task.
- `AnalyticsSink.logEvent` and `FirebaseAnalyticsSink` are not unit-tested at
  the Firebase platform-channel boundary itself - same established
  convention as `ImagePicker`/`MobileScannerController` in this codebase.
- Cloud sending is always gated by `enabled && cloudEnabled` - never send to
  the cloud something that was not also logged locally.

---

### Task 1: `AnalyticsSink` abstraction and `AuditLogger` cloud forwarding

**Files:**
- Create: `lib/core/audit/analytics_sink.dart`
- Modify: `lib/core/audit/audit_logger.dart`
- Test: `test/core/audit/audit_logger_test.dart`

**Interfaces:**
- Consumes: nothing from other tasks - pure Dart, no Firebase package needed
  yet (uses a no-op default sink).
- Produces: `AnalyticsSink` (interface), `NoopAnalyticsSink`,
  `AuditLogger`'s new `cloudEnabled` constructor parameter (default `false`)
  and `analyticsSink` constructor parameter (default `const
  NoopAnalyticsSink()`), and `AuditLogger.setCloudEnabled(bool)` - later
  tasks construct `AuditLogger` with real values for both.

- [ ] **Step 1: Create the `AnalyticsSink` interface**

Create `lib/core/audit/analytics_sink.dart`:

```dart
/// Seam between AuditLogger and whatever forwards events to the cloud.
/// See docs/superpowers/specs/2026-09-24-firebase-audit-cloud-design.md.
abstract class AnalyticsSink {
  void logEvent(String name, Map<String, Object> parameters);
}

/// Default sink used whenever cloud forwarding is off - does nothing.
class NoopAnalyticsSink implements AnalyticsSink {
  const NoopAnalyticsSink();

  @override
  void logEvent(String name, Map<String, Object> parameters) {}
}
```

- [ ] **Step 2: Write the failing tests**

Read `test/core/audit/audit_logger_test.dart` in full first. Add this fake
near the top of the file, next to `_FakePathProviderPlatform`:

```dart
class _FakeAnalyticsSink implements AnalyticsSink {
  final calls = <(String, Map<String, Object>)>[];

  @override
  void logEvent(String name, Map<String, Object> parameters) {
    calls.add((name, parameters));
  }
}
```

Add `import 'package:dif_pass/core/audit/analytics_sink.dart';` at the top.

Add these tests, near the existing `setEnabled(false) stops future writes...`
test:

```dart
  test('cloud forwarding is off by default even when local logging is on', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, isEmpty);
    expect(await readLines(), hasLength(1));
  });

  test('cloud forwarding sends the event name and fields when both flags are on', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: true,
      cloudEnabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logCheckinScan(
      result: 'new',
      presenceMode: 'simple',
      feedbackDurationMs: 1800,
      dismissedBy: 'auto',
    );
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, hasLength(1));
    expect(sink.calls.single.$1, 'checkin_scan');
    expect(sink.calls.single.$2, {
      'result': 'new',
      'presenceMode': 'simple',
      'feedbackDurationMs': 1800,
      'dismissedBy': 'auto',
    });
  });

  test('cloud forwarding stays off when only cloudEnabled is set but local logging is off', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: false,
      cloudEnabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, isEmpty);
    expect(await auditFile.exists(), isFalse);
  });

  test('setCloudEnabled(true) turns on forwarding without recreating the logger', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);
    logger.setCloudEnabled(true);
    logger.logBackupAction(action: 'import');
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, hasLength(1));
    expect(sink.calls.single.$1, 'backup_action');
  });
```

- [ ] **Step 3: Run the tests to verify they fail**

Run: `fvm flutter test test/core/audit/audit_logger_test.dart`
Expected: FAIL to compile - `AuditLogger` has no `cloudEnabled`/
`analyticsSink` parameters and no `setCloudEnabled` method yet.

- [ ] **Step 4: Refactor `AuditLogger`**

Edit `lib/core/audit/audit_logger.dart`. Add the import:

```dart
import 'analytics_sink.dart';
```

Replace the constructor and fields:

```dart
class AuditLogger {
  AuditLogger({
    required bool enabled,
    required this.fileResolver,
    bool cloudEnabled = false,
    AnalyticsSink analyticsSink = const NoopAnalyticsSink(),
  })  : _enabled = enabled,
        _cloudEnabled = cloudEnabled,
        _analyticsSink = analyticsSink,
        _sessionId = const Uuid().v4();

  final Future<File> Function() fileResolver;
  final String _sessionId;
  bool _enabled;
  bool _cloudEnabled;
  final AnalyticsSink _analyticsSink;
```

Add `setCloudEnabled` next to `setEnabled`:

```dart
  void setEnabled(bool value) => _enabled = value;
  void setCloudEnabled(bool value) => _cloudEnabled = value;
```

Replace each of the six `logX` methods' bodies to call `_append` with a
separate `type` argument instead of embedding `'type'` in the map:

```dart
  void logCheckinScan({
    required String result,
    required String presenceMode,
    required int feedbackDurationMs,
    required String dismissedBy,
  }) {
    unawaited(_append('checkin_scan', {
      'result': result,
      'presenceMode': presenceMode,
      'feedbackDurationMs': feedbackDurationMs,
      'dismissedBy': dismissedBy,
    }));
  }

  void logEventCreated({required String presenceMode, required int customFieldCount}) {
    unawaited(_append('event_created', {
      'presenceMode': presenceMode,
      'customFieldCount': customFieldCount,
    }));
  }

  void logTicketsGenerated({
    required int count,
    required int durationMs,
    bool generic = false,
  }) {
    unawaited(_append('tickets_generated', {
      'count': count,
      'durationMs': durationMs,
      'generic': generic,
    }));
  }

  void logBeneficiariesImported({
    required int rowCount,
    required int errorCount,
    required int durationMs,
  }) {
    unawaited(_append('beneficiaries_imported', {
      'rowCount': rowCount,
      'errorCount': errorCount,
      'durationMs': durationMs,
    }));
  }

  void logEventArchiveAction({required String action}) {
    unawaited(_append('event_archive_action', {'action': action}));
  }

  void logBackupAction({required String action}) {
    unawaited(_append('backup_action', {'action': action}));
  }
```

Replace `_append` itself:

```dart
  /// ponytail: swallow-and-log is deliberate here, the one place in the app
  /// where that is correct - an audit write must never break the real
  /// feature it instruments. This covers fileResolver() itself (e.g.
  /// path_provider failing to resolve a directory), not just the write in
  /// _writeOne, since both are equally "an audit write failed". The same
  /// reasoning extends to the cloud-forwarding branch below: a failed or
  /// slow network call must never throw into caller code either.
  Future<void> _append(String type, Map<String, Object> fields) async {
    if (_enabled) {
      try {
        final file = await fileResolver();
        final key = file.path;
        // Chain onto the per-path queue rather than awaiting immediately, so
        // concurrent calls still serialize even if an earlier write is still
        // in flight.
        final previous = _writeQueues[key] ?? Future<void>.value();
        final next = previous.then((_) => _writeOne(file, {'type': type, ...fields}));
        _writeQueues[key] = next;
        await next;
      } catch (e) {
        debugPrint('AuditLogger append failed: $e');
      }
    }
    if (_enabled && _cloudEnabled) {
      try {
        _analyticsSink.logEvent(type, fields);
      } catch (e) {
        debugPrint('AuditLogger cloud forward failed: $e');
      }
    }
  }
```

`_writeOne` is unchanged - it still takes `Map<String, dynamic> event` and
still adds `ts`/`session` itself.

- [ ] **Step 5: Run the tests to verify they pass**

Run: `fvm flutter test test/core/audit/audit_logger_test.dart`
Expected: PASS, including the pre-existing tests (the refactor of `_append`
must not change local-file behavior).

- [ ] **Step 6: Run the full suite and analyze**

Run: `fvm flutter test && fvm flutter analyze`
Expected: all tests pass, no new analyzer output.

- [ ] **Step 7: Commit**

```bash
git add lib/core/audit/analytics_sink.dart lib/core/audit/audit_logger.dart test/core/audit/audit_logger_test.dart
git commit -m "Add cloud-forwarding seam to AuditLogger"
```

---

### Task 2: `AppSettings.auditCloudEnabled`

**Files:**
- Modify: `lib/core/settings/app_settings.dart`
- Modify: `lib/core/settings/settings_providers.dart`
- Test: `test/core/settings/app_settings_test.dart`
- Test: `test/core/settings/settings_providers_test.dart`

**Interfaces:**
- Consumes from Task 1: `AuditLogger.setCloudEnabled(bool)`.
- Produces: `AppSettings.auditCloudEnabled` (bool, default `false`),
  `AppSettings.saveAuditCloudEnabled(bool)`,
  `AppSettingsNotifier.setAuditCloudEnabled(bool)` - Task 5's Settings
  screen binds to these.

- [ ] **Step 1: Write the failing `AppSettings` tests**

Read `test/core/settings/app_settings_test.dart` in full first. Add:

```dart
  group('AppSettings.auditCloudEnabled', () {
    test('defaults to false when nothing is stored', () async {
      final settings = await AppSettings.load();
      expect(settings.auditCloudEnabled, isFalse);
    });

    test('saveAuditCloudEnabled persists the value for a later load', () async {
      await AppSettings.saveAuditCloudEnabled(true);
      final settings = await AppSettings.load();
      expect(settings.auditCloudEnabled, isTrue);
    });
  });
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `fvm flutter test test/core/settings/app_settings_test.dart`
Expected: FAIL to compile - `AppSettings` has no `auditCloudEnabled` yet.

- [ ] **Step 3: Add the field to `AppSettings`**

Edit `lib/core/settings/app_settings.dart`:

```dart
class AppSettings {
  const AppSettings({
    required this.checkinFeedbackDelayMs,
    this.localeOverride,
    this.auditEnabled = false,
    this.auditCloudEnabled = false,
  });

  final int checkinFeedbackDelayMs;
  final String? localeOverride;
  final bool auditEnabled;
  final bool auditCloudEnabled;

  static const defaultDelayMs = 1800;
  static const _delayKey = 'checkin_feedback_delay_ms';
  static const _localeKey = 'locale_override';
  static const _auditEnabledKey = 'audit_enabled';
  static const _auditCloudEnabledKey = 'audit_cloud_enabled';

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      checkinFeedbackDelayMs: prefs.getInt(_delayKey) ?? defaultDelayMs,
      localeOverride: prefs.getString(_localeKey),
      auditEnabled: prefs.getBool(_auditEnabledKey) ?? false,
      auditCloudEnabled: prefs.getBool(_auditCloudEnabledKey) ?? false,
    );
  }
```

Add the save method next to `saveAuditEnabled`:

```dart
  static Future<void> saveAuditCloudEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_auditCloudEnabledKey, value);
  }
```

- [ ] **Step 4: Run the `AppSettings` tests to verify they pass**

Run: `fvm flutter test test/core/settings/app_settings_test.dart`
Expected: PASS.

- [ ] **Step 5: Write the failing `AppSettingsNotifier` test**

Read `test/core/settings/settings_providers_test.dart` in full first. Add:

```dart
  test('setAuditCloudEnabled updates state, persists, and updates the live AuditLogger', () async {
    final logger = AuditLogger(
      enabled: true,
      fileResolver: () async => File('${Directory.systemTemp.path}/unused_audit.jsonl'),
    );
    final container = ProviderContainer(
      overrides: [auditLoggerProvider.overrideWithValue(logger)],
    );
    addTearDown(container.dispose);

    await container.read(appSettingsProvider.notifier).setAuditCloudEnabled(true);

    expect(container.read(appSettingsProvider).auditCloudEnabled, isTrue);
    final settings = await AppSettings.load();
    expect(settings.auditCloudEnabled, isTrue);
  });
```

- [ ] **Step 6: Run the test to verify it fails**

Run: `fvm flutter test test/core/settings/settings_providers_test.dart`
Expected: FAIL to compile - no `setAuditCloudEnabled` on `AppSettingsNotifier`.

- [ ] **Step 7: Add `setAuditCloudEnabled` and thread the field through every `state = AppSettings(...)` construction**

Edit `lib/core/settings/settings_providers.dart` - every existing setter must
now also carry `auditCloudEnabled` through, exactly as it already carries
`auditEnabled`:

```dart
class AppSettingsNotifier extends Notifier<AppSettings> {
  AppSettingsNotifier([this._initial]);

  final AppSettings? _initial;

  @override
  AppSettings build() =>
      _initial ?? const AppSettings(checkinFeedbackDelayMs: AppSettings.defaultDelayMs);

  Future<void> setCheckinFeedbackDelayMs(int value) async {
    await AppSettings.saveCheckinFeedbackDelayMs(value);
    state = AppSettings(
      checkinFeedbackDelayMs: value,
      localeOverride: state.localeOverride,
      auditEnabled: state.auditEnabled,
      auditCloudEnabled: state.auditCloudEnabled,
    );
  }

  Future<void> setLocaleOverride(String? value) async {
    await AppSettings.saveLocaleOverride(value);
    state = AppSettings(
      checkinFeedbackDelayMs: state.checkinFeedbackDelayMs,
      localeOverride: value,
      auditEnabled: state.auditEnabled,
      auditCloudEnabled: state.auditCloudEnabled,
    );
  }

  Future<void> setAuditEnabled(bool value) async {
    await AppSettings.saveAuditEnabled(value);
    ref.read(auditLoggerProvider).setEnabled(value);
    state = AppSettings(
      checkinFeedbackDelayMs: state.checkinFeedbackDelayMs,
      localeOverride: state.localeOverride,
      auditEnabled: value,
      auditCloudEnabled: state.auditCloudEnabled,
    );
  }

  Future<void> setAuditCloudEnabled(bool value) async {
    await AppSettings.saveAuditCloudEnabled(value);
    ref.read(auditLoggerProvider).setCloudEnabled(value);
    state = AppSettings(
      checkinFeedbackDelayMs: state.checkinFeedbackDelayMs,
      localeOverride: state.localeOverride,
      auditEnabled: state.auditEnabled,
      auditCloudEnabled: value,
    );
  }
}
```

- [ ] **Step 8: Run the test to verify it passes**

Run: `fvm flutter test test/core/settings/settings_providers_test.dart`
Expected: PASS.

- [ ] **Step 9: Run the full suite and analyze**

Run: `fvm flutter test && fvm flutter analyze`
Expected: all tests pass, no new analyzer output.

- [ ] **Step 10: Commit**

```bash
git add lib/core/settings/app_settings.dart lib/core/settings/settings_providers.dart test/core/settings/app_settings_test.dart test/core/settings/settings_providers_test.dart
git commit -m "Add AppSettings.auditCloudEnabled"
```

---

### Task 3: Add the Firebase SDK to the app

**Files:**
- Modify: `pubspec.yaml`
- Modify: `.gitignore`
- Modify: `android/settings.gradle.kts`
- Modify: `android/app/build.gradle.kts`
- Modify: `lib/main.dart`

**Interfaces:**
- Consumes: nothing from other tasks.
- Produces: the `firebase_core`/`firebase_analytics` packages and an
  initialized default Firebase app - Task 4 depends on both being present.

This task starts with steps only a human can do (creating the actual
Firebase project). The agent executing this plan should stop after Step 1
and wait for a human to confirm the two config files exist locally before
continuing.

- [ ] **Step 1 (human, not the agent): Create the Firebase project**

1. Go to the Firebase console and create a project named `dif-pass`.
2. Register an Android app with package name `com.difcorporation.difpass`.
3. Register an iOS app (bundle ID matching the existing iOS target, found in
   `ios/Runner.xcodeproj` if unsure).
4. In Google Cloud Console, upgrade the linked project's billing to the
   Blaze (pay-as-you-go) plan and set a budget alert (e.g. 1 EUR) - required
   later for Cloud Storage in the companion cloud-backup spec, harmless to
   do now.
5. Download `google-services.json` from the Android app's settings page and
   place it at `android/app/google-services.json`.
6. Download `GoogleService-Info.plist` from the iOS app's settings page and
   place it at `ios/Runner/GoogleService-Info.plist`.
7. Keep both files somewhere safe outside git too (password manager or
   encrypted backup) - Task 6 needs their base64 content for CI secrets, and
   losing them means re-downloading from the Firebase console, which still
   works, but a local backup avoids the round-trip.

Do not commit either file. Do not paste their contents into chat.

- [ ] **Step 2: Add the two config files to `.gitignore`**

Edit `.gitignore`, adding a new section after the existing "Release signing"
section:

```gitignore
# Firebase configuration (never commit - see docs/release-playbook.md)
/android/app/google-services.json
/ios/Runner/GoogleService-Info.plist
```

- [ ] **Step 3: Add the Flutter dependencies**

Run: `fvm flutter pub add firebase_core firebase_analytics`

Expected: `pubspec.yaml` gains both packages under `dependencies:` and
`pubspec.lock` updates. No version is hand-picked here - `pub add` resolves
whatever is current stable.

- [ ] **Step 4: Wire the Android Gradle plugin**

Edit `android/settings.gradle.kts`, adding the Google services plugin to the
existing `plugins` block:

```kotlin
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.0.1" apply false
    id("org.jetbrains.kotlin.android") version "2.3.20" apply false
    id("com.google.gms.google-services") version "4.4.2" apply false
}
```

Edit `android/app/build.gradle.kts`, applying the plugin:

```kotlin
plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}
```

- [ ] **Step 5 (human, not the agent): Add the iOS config file to the Xcode project**

`ios/Runner/GoogleService-Info.plist` existing on disk is not enough for iOS
- it must be added as a resource in the Xcode project so it ships inside the
app bundle. Open `ios/Runner.xcworkspace` (or `.xcodeproj` if no workspace
exists yet) in Xcode, right-click the `Runner` group, "Add Files to
Runner...", select `GoogleService-Info.plist`, and ensure "Copy items if
needed" is unchecked (the file is already in place) and the `Runner` target
is checked. This step cannot be done via a text edit and is not exercised by
`flutter test`/`flutter analyze` - it only matters when the app actually
builds for iOS.

- [ ] **Step 6: Initialize Firebase in `main.dart`**

Edit `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:dif_pass/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/audit/audit_logger.dart';
import 'core/audit/audit_providers.dart';
import 'core/router/app_router.dart';
import 'core/settings/app_settings.dart';
import 'core/settings/settings_providers.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final initialSettings = await AppSettings.load();
  final auditLogger = AuditLogger(
    enabled: initialSettings.auditEnabled,
    fileResolver: resolveAuditFile,
  );
  await auditLogger.init();
  runApp(
    ProviderScope(
      overrides: [
        appSettingsProvider.overrideWith(() => AppSettingsNotifier(initialSettings)),
        auditLoggerProvider.overrideWithValue(auditLogger),
      ],
      child: const DifPassApp(),
    ),
  );
}
```

(Only the import and the `await Firebase.initializeApp();` line are new -
`AuditLogger`'s cloud wiring is Task 4's job, not this one.)

- [ ] **Step 7: Verify nothing broke**

Run: `fvm flutter pub get && fvm flutter analyze && fvm flutter test`
Expected: all pass. Neither `flutter analyze` nor `flutter test` invokes the
native Android/iOS build, so this passes whether or not the real config
files are present on this machine - `test/widget_test.dart` pumps
`DifPassApp` directly and never calls `main()`, so `Firebase.initializeApp()`
is never exercised in the test suite. A real `flutter build apk` or
`flutter run` does require the real `google-services.json` from Step 1.

- [ ] **Step 8: Commit**

```bash
git add .gitignore pubspec.yaml pubspec.lock android/settings.gradle.kts android/app/build.gradle.kts lib/main.dart
git commit -m "Add the Firebase SDK to the app"
```

---

### Task 4: `FirebaseAnalyticsSink` and wiring it into `main.dart`

**Files:**
- Create: `lib/core/audit/firebase_analytics_sink.dart`
- Modify: `lib/main.dart`

**Interfaces:**
- Consumes from Task 1: `AnalyticsSink`. Consumes from Task 2:
  `AppSettings.auditCloudEnabled`. Consumes from Task 3: the
  `firebase_analytics` package and an initialized Firebase app.
- Produces: `FirebaseAnalyticsSink` - Task 5's Settings screen does not use
  this directly, but the real `AuditLogger` instance constructed here is
  what Task 5's toggle ultimately controls.

- [ ] **Step 1: Create `FirebaseAnalyticsSink`**

Create `lib/core/audit/firebase_analytics_sink.dart`:

```dart
import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';

import 'analytics_sink.dart';

/// Production AnalyticsSink, backed by Google Analytics for Firebase. Not
/// unit-tested at this boundary - same established convention as
/// ImagePicker/MobileScannerController in this codebase (see
/// docs/superpowers/specs/2026-09-24-firebase-audit-cloud-design.md).
class FirebaseAnalyticsSink implements AnalyticsSink {
  const FirebaseAnalyticsSink();

  @override
  void logEvent(String name, Map<String, Object> parameters) {
    unawaited(FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters));
  }
}
```

- [ ] **Step 2: Wire it into `main.dart`**

Edit `lib/main.dart`, adding the import:

```dart
import 'core/audit/firebase_analytics_sink.dart';
```

Update the `AuditLogger` construction:

```dart
  final auditLogger = AuditLogger(
    enabled: initialSettings.auditEnabled,
    cloudEnabled: initialSettings.auditCloudEnabled,
    fileResolver: resolveAuditFile,
    analyticsSink: const FirebaseAnalyticsSink(),
  );
```

- [ ] **Step 3: Verify nothing broke**

Run: `fvm flutter analyze && fvm flutter test`
Expected: all pass, no new analyzer output. `FirebaseAnalyticsSink` itself is
not exercised by the test suite (see Global Constraints).

- [ ] **Step 4: Commit**

```bash
git add lib/core/audit/firebase_analytics_sink.dart lib/main.dart
git commit -m "Wire FirebaseAnalyticsSink into the app"
```

---

### Task 5: Settings screen - cloud toggle and delete action

**Files:**
- Modify: `lib/features/backup/presentation/screens/settings_screen.dart`
- Modify: `lib/l10n/app_fr.arb`
- Modify: `lib/l10n/app_en.arb`
- Test: `test/features/backup/presentation/screens/settings_screen_test.dart`

**Interfaces:**
- Consumes from Task 2: `AppSettings.auditCloudEnabled`,
  `AppSettingsNotifier.setAuditCloudEnabled`. Consumes from Task 3:
  `firebase_analytics` package (for the real reset function's default).
- Produces: nothing consumed by later tasks.

- [ ] **Step 1: Add the ARB keys**

Add to `lib/l10n/app_fr.arb` (no accents), right after the existing
`settingsAuditExportError` key:

```json
  "settingsAuditCloudToggleLabel": "Partager des statistiques d'usage anonymes",
  "settingsAuditCloudExplanation": "En plus de rester sur cet appareil, ces memes evenements sont aussi envoyes a Google Analytics pour Firebase afin d'ameliorer l'application pour tous les utilisateurs. Utilise un identifiant d'installation anonyme, jamais votre nom ou vos donnees. Necessite que les statistiques d'utilisation ci-dessus soient activees. Desactivable et supprimable a tout moment.",
  "settingsAuditCloudDeleteAction": "Supprimer les statistiques cloud",
  "settingsAuditCloudDeleteSuccess": "Statistiques cloud supprimees",
  "settingsAuditCloudDeleteError": "Echec de la suppression des statistiques cloud"
```

Add the matching English keys to `lib/l10n/app_en.arb`, right after the
existing `settingsAuditExportError` key:

```json
  "settingsAuditCloudToggleLabel": "Share anonymous usage statistics",
  "settingsAuditCloudExplanation": "In addition to staying on this device, these same events are also sent to Google Analytics for Firebase to help improve the app for everyone. Uses an anonymous installation identifier, never your name or your data. Requires the usage statistics toggle above to be on. Can be turned off and erased at any time.",
  "settingsAuditCloudDeleteAction": "Delete cloud statistics",
  "settingsAuditCloudDeleteSuccess": "Cloud statistics deleted",
  "settingsAuditCloudDeleteError": "Failed to delete cloud statistics"
```

Both `.arb` files end with these keys as the last entry before the closing
`}` - keep the trailing comma on the previous last line and none on the new
last line, matching existing formatting.

- [ ] **Step 2: Regenerate localizations**

Run: `fvm flutter gen-l10n`

- [ ] **Step 3: Update the existing switch test to target the local switch specifically**

Read `test/features/backup/presentation/screens/settings_screen_test.dart` in
full first. This screen is about to gain a second `Switch`, so the existing
`'toggling the switch persists the preference'` test (inside the `audit
section` group) can no longer rely on `find.byType(Switch)` matching exactly
one widget. Change it to:

```dart
    testWidgets('toggling the local switch persists the preference', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pumpAuditSettings(tester);

      await tester.tap(find.widgetWithText(SwitchListTile, 'Activer les statistiques d\'utilisation'));
      await tester.pumpAndSettle();

      final settings = await AppSettings.load();
      expect(settings.auditEnabled, isTrue);
    });
```

- [ ] **Step 4: Write the failing tests for the new section**

In the same `audit section` group, add:

```dart
    testWidgets('cloud switch is off and disabled when local audit is off', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pumpAuditSettings(tester);

      final cloudSwitch = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Partager des statistiques d\'usage anonymes'),
      );
      expect(cloudSwitch.value, isFalse);
      expect(cloudSwitch.onChanged, isNull);
    });

    testWidgets('cloud switch is enabled and persists when local audit is already on', (tester) async {
      SharedPreferences.setMockInitialValues({'audit_enabled': true});
      await pumpAuditSettings(tester);

      await tester.tap(find.widgetWithText(SwitchListTile, 'Partager des statistiques d\'usage anonymes'));
      await tester.pumpAndSettle();

      final settings = await AppSettings.load();
      expect(settings.auditCloudEnabled, isTrue);
    });

    testWidgets('delete cloud stats calls the injected reset function and shows a snackbar', (tester) async {
      SharedPreferences.setMockInitialValues({});
      var resetCalled = false;
      await tester.pumpWidget(
        _wrap(
          SettingsScreen(
            resolveExistingAuditFile: () async => null,
            resetCloudAnalytics: () async {
              resetCalled = true;
            },
          ),
          extraOverrides: [auditLoggerProvider.overrideWithValue(logger)],
          locale: const Locale('fr'),
        ),
      );
      await tester.pumpAndSettle();

      final deleteTrigger = find.widgetWithText(TextButton, 'Supprimer les statistiques cloud');
      await tester.ensureVisible(deleteTrigger);
      await tester.tap(deleteTrigger);
      await tester.pumpAndSettle();

      expect(resetCalled, isTrue);
      expect(find.text('Statistiques cloud supprimees'), findsOneWidget);
    });

    testWidgets('delete cloud stats shows an error snackbar when reset fails', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        _wrap(
          SettingsScreen(
            resolveExistingAuditFile: () async => null,
            resetCloudAnalytics: () async => throw Exception('network error'),
          ),
          extraOverrides: [auditLoggerProvider.overrideWithValue(logger)],
          locale: const Locale('fr'),
        ),
      );
      await tester.pumpAndSettle();

      final deleteTrigger = find.widgetWithText(TextButton, 'Supprimer les statistiques cloud');
      await tester.ensureVisible(deleteTrigger);
      await tester.tap(deleteTrigger);
      await tester.pumpAndSettle();

      expect(find.text('Echec de la suppression des statistiques cloud'), findsOneWidget);
    });
```

- [ ] **Step 5: Run the tests to verify they fail**

Run: `fvm flutter test test/features/backup/presentation/screens/settings_screen_test.dart`
Expected: FAIL - no cloud switch or delete button exists yet, and
`SettingsScreen` has no `resetCloudAnalytics` parameter.

- [ ] **Step 6: Implement the cloud section**

Edit `lib/features/backup/presentation/screens/settings_screen.dart`. Add
the import:

```dart
import 'package:firebase_analytics/firebase_analytics.dart';
```

Add a top-level function next to `_deleteFile`:

```dart
Future<void> _resetCloudAnalytics() => FirebaseAnalytics.instance.resetAnalyticsData();
```

Add the new constructor parameter, next to `resolveExistingAuditFile`:

```dart
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    this.pickFile = FilePicker.pickFile,
    this.deleteAuditFile = _deleteFile,
    this.resolveExistingAuditFile = _resolveExistingAuditFile,
    this.resetCloudAnalytics = _resetCloudAnalytics,
    super.key,
  });
```

and its field declaration, next to `resolveExistingAuditFile`'s:

```dart
  // Injectable for the same reason as pickFile/deleteAuditFile above: a real
  // FirebaseAnalytics.instance.resetAnalyticsData() call talks to a platform
  // channel and is not exercised in flutter test.
  final Future<void> Function() resetCloudAnalytics;
```

Add a new method next to `_deleteAudit`:

```dart
  Future<void> _deleteCloudStats() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.resetCloudAnalytics();
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsAuditCloudDeleteSuccess)));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsAuditCloudDeleteError)));
    }
  }
```

In `build()`, add this block right after the existing local-audit
`FutureBuilder<File?>` block (after its closing `),`), before the closing of
the `Column`'s `children` list:

```dart
            const SizedBox(height: 24),
            Text(l10n.settingsAuditCloudExplanation, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsAuditCloudToggleLabel),
              value: settings.auditCloudEnabled,
              onChanged: settings.auditEnabled
                  ? (value) =>
                      ref.read(appSettingsProvider.notifier).setAuditCloudEnabled(value)
                  : null,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _deleteCloudStats,
              icon: const Icon(Icons.cloud_off_outlined),
              label: Text(l10n.settingsAuditCloudDeleteAction),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
            ),
```

- [ ] **Step 7: Run the tests to verify they pass**

Run: `fvm flutter test test/features/backup/presentation/screens/settings_screen_test.dart`
Expected: PASS.

- [ ] **Step 8: Run the full suite and analyze**

Run: `fvm flutter test && fvm flutter analyze`
Expected: all tests pass, no new analyzer output.

- [ ] **Step 9: Commit**

```bash
git add lib/features/backup/presentation/screens/settings_screen.dart lib/l10n test/features/backup/presentation/screens/settings_screen_test.dart
git commit -m "Add cloud audit toggle and delete action to Settings"
```

---

### Task 6: CI secrets for the Firebase config files

**Files:**
- Modify: `.github/workflows/release_build.yml`
- Modify: `docs/release-playbook.md`

**Interfaces:**
- Consumes from Task 3: the `android/app/google-services.json` path and the
  `.gitignore` entries.
- Produces: nothing consumed by later tasks.

- [ ] **Step 1 (human, not the agent): Add the GitHub repository secret**

In the repository's Settings > Secrets and variables > Actions, add:

| Secret | Value |
|---|---|
| `GOOGLE_SERVICES_JSON_BASE64` | `base64 -w0 android/app/google-services.json` output |
| `GOOGLE_SERVICE_INFO_PLIST_BASE64` | `base64 -w0 ios/Runner/GoogleService-Info.plist` output |

`GOOGLE_SERVICE_INFO_PLIST_BASE64` has no consumer yet (see Step 2) - it is
added now so it exists once an iOS build pipeline is added later, without a
second round of "go find that file again."

- [ ] **Step 2: Decode the Android config file in CI**

Edit `.github/workflows/release_build.yml`, adding a new step right after
the existing "Decode Keystore" step:

```yaml
      # See docs/release-playbook.md for how these secrets are produced.
      - name: Decode Firebase Android config
        run: |
          echo "${{ secrets.GOOGLE_SERVICES_JSON_BASE64 }}" | base64 --decode > android/app/google-services.json
```

This workflow only builds Android (`flutter build apk` /
`flutter build appbundle`), so no iOS decode step is added here -
`GOOGLE_SERVICE_INFO_PLIST_BASE64` stays documented but unused in CI until an
iOS pipeline exists.

- [ ] **Step 3: Document the new secrets in the release playbook**

Edit `docs/release-playbook.md`, adding a new section after the existing "4.
Service account for automated uploads" section and before "## Day-to-day
usage":

```markdown
### 5. Firebase configuration

The app uses Firebase (Analytics for now; Cloud Storage/Auth/Firestore for
the separate paid cloud-backup feature, when that ships). Setup:

1. Create the `dif-pass` Firebase project (console.firebase.google.com),
   register the Android app (`com.difcorporation.difpass`) and the iOS app,
   and upgrade to the Blaze plan with a budget alert - see
   `docs/superpowers/plans/2026-09-24-firebase-audit-cloud.md` Task 3 for
   the full one-time setup.
2. Download `google-services.json` and `GoogleService-Info.plist` from the
   Firebase console. Never commit either file (both are gitignored).
3. Add the two GitHub repository secrets:

| Secret | Value |
|---|---|
| `GOOGLE_SERVICES_JSON_BASE64` | `base64 -w0 android/app/google-services.json` output |
| `GOOGLE_SERVICE_INFO_PLIST_BASE64` | `base64 -w0 ios/Runner/GoogleService-Info.plist` output (not yet consumed by CI - no iOS build pipeline exists yet) |

4. For local development, each developer downloads their own copy of both
   files from the Firebase console and places them at
   `android/app/google-services.json` and
   `ios/Runner/GoogleService-Info.plist`.

### 6. Firebase Hosting (privacy policy page)

The privacy policy page lives in this repo under `hosting/` and deploys
manually (no CI automation - it changes rarely):

```bash
firebase login
firebase deploy --only hosting
```

Requires `firebase-tools` installed (`npm install -g firebase-tools`) and
being logged in as an account with access to the `dif-pass` Firebase
project.
```

- [ ] **Step 4: Commit**

```bash
git add .github/workflows/release_build.yml docs/release-playbook.md
git commit -m "Document Firebase config secrets and hosting deploy"
```

---

### Task 7: Privacy policy page and Play Store checklist

**Files:**
- Create: `firebase.json`
- Create: `.firebaserc`
- Create: `hosting/privacy/index.html`

**Interfaces:**
- Consumes: nothing from other tasks.
- Produces: nothing consumed by other tasks - this is the last task.

- [ ] **Step 1: Create the Firebase Hosting config**

Create `firebase.json`:

```json
{
  "hosting": {
    "public": "hosting",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"]
  }
}
```

Create `.firebaserc`:

```json
{
  "projects": {
    "default": "dif-pass"
  }
}
```

- [ ] **Step 2: Write the privacy policy page**

Create `hosting/privacy/index.html`:

```html
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>DIF Pass - Politique de confidentialite</title>
<style>
  body { font-family: sans-serif; max-width: 640px; margin: 2rem auto; padding: 0 1rem; line-height: 1.5; color: #1B1F3B; }
  h1, h2 { color: #1B1F3B; }
  .updated { color: #555; font-size: 0.9rem; }
</style>
</head>
<body>
<h1>DIF Pass - Politique de confidentialite</h1>
<p class="updated">Derniere mise a jour : 24 septembre 2026</p>

<p>DIF Pass est une application de gestion de tickets et de controle de
presence pour evenements, editee par DIF Corporation.</p>

<h2>Donnees collectees</h2>
<p>Par defaut, DIF Pass fonctionne entierement hors ligne : les
evenements, beneficiaires, tickets et photos que vous saisissez restent
uniquement sur votre appareil, dans une base de donnees locale. Rien n'est
envoye a DIF Corporation ni a un tiers sans action explicite de votre
part.</p>

<h2>Statistiques d'usage anonymes (optionnel)</h2>
<p>Si vous activez l'option "Partager des statistiques d'usage anonymes"
dans les reglages de l'application, DIF Pass envoie a Google Analytics
pour Firebase des evenements anonymes decrivant l'usage de l'application :
resultat d'un scan de controle de presence, creation d'un evenement,
generation de tickets, import de beneficiaires, archivage d'un evenement,
export ou import d'une sauvegarde - avec des compteurs, des durees et des
horodatages, jamais de nom, de photo, ni aucune autre donnee personnelle
ou concernant un beneficiaire ou un evenement precis.</p>
<p>Cette fonctionnalite utilise un identifiant d'installation genere par
Google Analytics pour Firebase, propre a cet exemplaire de l'application,
qui n'identifie pas une personne.</p>
<p><strong>Finalite :</strong> comprendre comment l'application est
utilisee en pratique afin d'ameliorer ses reglages par defaut (par exemple
la duree d'affichage de la confirmation de controle de presence) et ses
principaux flux.</p>
<p><strong>Desactivation et suppression :</strong> cette option est
desactivee par defaut. Vous pouvez la desactiver a tout moment dans les
reglages de l'application. Un bouton "Supprimer les statistiques cloud"
dans les memes reglages efface l'identifiant d'installation et les
donnees associees cote Google Analytics pour Firebase.</p>

<h2>Contact</h2>
<p>Pour toute question sur cette politique de confidentialite ou pour
exercer un droit relatif a vos donnees, contactez :
[ADRESSE DE CONTACT À DÉFINIR]</p>

</body>
</html>
```

- [ ] **Step 3 (human, not the agent): Deploy the page**

```bash
firebase login
firebase deploy --only hosting
```

Confirm the resulting URL (typically `https://dif-pass.web.app/privacy/`)
loads the page correctly, then record that URL - it is needed for the Play
Store Data Safety form in Step 4.

- [ ] **Step 4 (human, not the agent): Update the Play Store Data Safety form**

In Google Play Console, for the `dif-pass` app listing:

1. Open App content > Data safety > Manage.
2. Under Data collected, declare each of these with purpose "Analytics",
   marked as optional (user-controlled), encrypted in transit:
   - App activity
   - Device or other IDs
   - Approximate location (derived from the IP address)
3. Set the Privacy policy URL to the page deployed in Step 3.
4. Leave "Personal info" and "Photos" as "No" - unaffected by this feature;
   they only change once the separate paid cloud-backup feature ships (see
   `docs/superpowers/specs/2026-09-24-firebase-cloud-backup-design.md`).
5. Before submitting, check the answers against Firebase's published Play
   data disclosure guidance
   (https://firebase.google.com/docs/android/play-data-disclosure, which
   points to the Google Analytics documentation for Analytics itself).
6. Also check ML Kit's disclosure
   (https://developers.google.com/ml-kit/android-data-disclosure). The QR
   scanner uses ML Kit, which sends device and app information, a
   per-installation identifier and diagnostics whatever the statistics
   toggle says. That likely means "Device or other IDs" cannot be marked
   optional, and "App info and performance" (diagnostics) must be declared.
7. Save and submit the updated form.

- [ ] **Step 5: Commit the hosting files**

```bash
git add firebase.json .firebaserc hosting
git commit -m "Add the privacy policy page and Firebase Hosting config"
```

---

## Self-review notes

- Spec coverage: Firebase project setup (Task 3), secrets handling
  (Task 6), `AuditLogger`/`AnalyticsSink` (Task 1), `AppSettings`
  (Task 2), consent UI (Task 5), privacy policy and Play Store disclosure
  (Task 7) - every section of the spec maps to a task.
- The spec's `resetAnalyticsData()` requirement is implemented as an
  injectable `resetCloudAnalytics` field on `SettingsScreen`, matching this
  file's existing convention for every other platform-boundary call
  (`pickFile`, `deleteAuditFile`, `resolveExistingAuditFile`).
- The two Switches now on `SettingsScreen` are why Task 5 updates the
  pre-existing switch test to a targeted finder instead of leaving the
  ambiguous `find.byType(Switch)` in place.
