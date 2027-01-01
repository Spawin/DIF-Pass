# Release playbook

Steps to set up and run releases of DIF Pass for Android. Everything here
that touches a secret (keystore, service account) must be done by a human,
never pasted into a chat or committed to the repo.

## One-time setup

### 1. Generate the release keystore (local machine, not in CI)

Run this yourself in a terminal you trust - never share the output or paste
the passwords anywhere:

```bash
keytool -genkey -v -keystore dif-pass-release.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias dif-pass
```

Keep `dif-pass-release.jks` and the two passwords (keystore + key) somewhere
safe (password manager, encrypted backup). Losing this file means Google
Play can never accept an update signed the same way again.

For local release builds, create `android/key.properties` (gitignored):

```properties
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=dif-pass
storeFile=keystore.jks
```

and copy the `.jks` file to `android/app/keystore.jks`.

### 2. GitHub repository secrets

Add these under Settings > Secrets and variables > Actions:

| Secret | Value |
|---|---|
| `KEYSTORE_BASE64` | `base64 -w0 dif-pass-release.jks` output |
| `KEYSTORE_PASSWORD` | the keystore password |
| `KEY_PASSWORD` | the key password |
| `KEY_ALIAS` | `dif-pass` |
| `PLAY_STORE_SERVICE_ACCOUNT_JSON` | see step 4 |

### 3. Google Play Console - create the app entry

The Play Developer API cannot create an app or complete its first release;
this must be done once through the Play Console web UI:

1. Create the app (package `com.difcorporation.difpass`).
2. Fill in the store listing, content rating questionnaire, and data safety
   form (see step 7) - Play blocks any release, including via the API,
   until these are complete.
3. Manually upload one AAB (built locally via `flutter build appbundle`) to
   the internal testing track. The API can only update an app that already
   has at least one existing release.

### 4. Service account for automated uploads

1. In Google Cloud Console, create a service account in the project linked
   to your Play Console account.
2. Grant it a JSON key, download it.
3. In Play Console > Users and permissions, invite that service account
   with "Release apps to testing tracks" permission (add production
   permission only once you trust the pipeline).
4. Paste the JSON content into the `PLAY_STORE_SERVICE_ACCOUNT_JSON` secret.

### 5. Firebase configuration

The app uses Google Analytics for Firebase for the opt-in usage statistics.

The Blaze (pay-as-you-go) plan is **not** required for Analytics or Hosting.
It is only needed later, for the paid cloud backup feature (Cloud Storage),
so there is no need to upgrade now.

1. Create the `dif-pass` Firebase project (console.firebase.google.com) and
   register the Android app (`com.difcorporation.difpass`) and the iOS app
   (bundle ID from the Runner target in `ios/Runner.xcodeproj`).
2. Enable Google Analytics on the project (Project settings > Integrations)
   **before** downloading the config files. If you enable it afterwards,
   download both files again.
3. Download `google-services.json` and `GoogleService-Info.plist` from the
   Firebase console. Never commit either file (both are gitignored).
4. Add the two GitHub repository secrets:

| Secret | Value |
|---|---|
| `GOOGLE_SERVICES_JSON_BASE64` | `base64 -w0 android/app/google-services.json` output |
| `GOOGLE_SERVICE_INFO_PLIST_BASE64` | `base64 -w0 ios/Runner/GoogleService-Info.plist` output (not yet used by CI: there is no iOS build pipeline yet) |

   The "Build release" workflow stops with an error if
   `GOOGLE_SERVICES_JSON_BASE64` is missing.

   On Windows (PowerShell, from the repository root), copy the value to the
   clipboard, then paste it in GitHub under Settings > Secrets and variables >
   Actions > New repository secret:

   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\android\app\google-services.json")) | Set-Clipboard
   ```

   Base64 is not encryption. It turns the multi-line JSON into a single line,
   which shells cannot mangle and GitHub can mask reliably in logs.

5. For local development, each developer downloads their own copy of both
   files from the Firebase console and places them at
   `android/app/google-services.json` and
   `ios/Runner/GoogleService-Info.plist`.

**iOS, still to do (needs a Mac):** having the plist on disk is not enough.
Open the project in Xcode, choose "Add Files to Runner...", select
`GoogleService-Info.plist`, and check the `Runner` target ("Copy items if
needed" unchecked). Until this is done, the iOS app sends nothing to
Analytics.

The iOS build should also set `FIREBASE_ANALYTICS_WITHOUT_ADID=true` in its
environment (for example `FIREBASE_ANALYTICS_WITHOUT_ADID=true flutter build
ios`), so that Analytics is linked without advertising ID support.

### 6. Firebase Hosting (help page and privacy policy)

The help page (`hosting/index.html`, served at `https://dif-pass.web.app/`) and
the privacy policy page live in this repo under `hosting/` and are deployed
by hand (no CI, they change rarely). Install the CLI once
(`npm install -g firebase-tools`), sign in with an account that has access
to the `dif-pass` project, then from the repository root.

The contact address on the page is `contact.difpass@difcorporation.com`
(a project address, never a personal one). Mail for the domain is handled by
OVH: create the address or a redirection there, send it a test mail and check
that it arrives before deploying.

```bash
firebase login
firebase hosting:sites:list --project dif-pass   # must list the dif-pass site
firebase deploy --only hosting
```

The page is then served at `https://dif-pass.web.app/privacy/`. Update the
page and redeploy whenever what the app collects changes.

**If deploy fails** with "resolving hosting target of a site with no site
name or target name" (often after a warning that
`firebasehosting.googleapis.com` could not be checked), the CLI session has
most likely expired: run `firebase logout`, then `firebase login`. Enabling
the API again does not help.

### 7. Play Data Safety form

Deploy the privacy policy page (step 6) first and check that
`https://dif-pass.web.app/privacy/` loads. Then, in Google Play Console, for
the `dif-pass` app listing:

1. Open App content > Data safety > Manage.
2. Under Data collected, declare each of these with purpose "Analytics",
   marked as optional (user-controlled), encrypted in transit:
   - App activity
   - Device or other IDs
   - Approximate location (derived from the IP address)
3. Set the Privacy policy URL (App content > Privacy policy) to
   `https://dif-pass.web.app/privacy/`.
4. Leave "Personal info" and "Photos" as "No" - unaffected by the usage
   statistics; they only change once the separate paid cloud-backup feature
   ships (see
   `docs/superpowers/specs/2026-09-24-firebase-cloud-backup-design.md`).
5. Before submitting, check the answers against Firebase's published Play
   data disclosure guidance
   (https://firebase.google.com/docs/android/play-data-disclosure, which
   points to the Google Analytics documentation for Analytics itself).
6. Also check ML Kit's disclosure
   (https://developers.google.com/ml-kit/android-data-disclosure). The QR
   scanner uses ML Kit, which sends device and app information, a
   per-installation identifier and diagnostics **whatever the statistics
   toggles say**. That likely means "Device or other IDs" cannot be marked
   optional, and "App info and performance" (diagnostics) must be declared.
7. Save and submit the updated form.

The form can also be filled by exporting it as CSV, editing the "Response
value" column and importing it back. The app has no account creation: if the
console then asks whether users can sign in with accounts created outside the
app, answer "No", and answer "No" to the data deletion request question (the
statistics cannot be traced back to a person).

## Day-to-day usage

- **Write what is new**: edit `distribution/whatsnew/whatsnew-fr-FR` and
  `whatsnew-en-US` (500 characters max each) before building.
- **Bump the version**, only when the version name should change: run the
  "Bump app version" workflow (patch/minor/major), which edits `pubspec.yaml`.
- **Build a release**: push to the `release` branch, or run the "Build
  release" workflow manually. It builds the signed APK and AAB and publishes
  them, with the release notes, as a GitHub Release tagged `vX.Y.Z+N`. `N`,
  the build number Play sees, is the workflow run number: nothing to edit.
  Use "Run workflow", not "Re-run", for a new upload, since a re-run keeps
  the same number. Renaming the workflow file restarts the count, so add an
  offset if that ever happens.
- **Publish to Play Store**: run the "Deploy to Play Store" workflow,
  choosing the release tag and the track (internal/alpha/beta/production).
  Production requires typing `PRODUCTION` in the confirmation field.
  The release notes are sent along. For the first, manual upload, paste them
  into the Play Console yourself.

## App icon and splash screen

Both are generated from the vector logo exports in `assets/brand/vector/`.
After changing the logo, run `fvm dart run flutter_launcher_icons` and
`fvm dart run flutter_native_splash:create`, then commit the generated files.
The Play Store listing icon is `assets/brand/vector/icon_play_512.png`.
