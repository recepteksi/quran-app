# Android release (updates through Google Drive)

The Android app updates itself like the TV app: `UpdateService` asks the Kotlin `Updater`
(`MainActivity` channel `quran_app/update`) to read `quran-update.json`, download the APK it
names, check its SHA-256 and install it. The link is built in with
`--dart-define=UPDATE_URL=...`; without it the settings page shows no update button.

## One-time setup (owner)
1. Upload `Quran.apk` and `quran-update.json` (from `tool/write_manifest.sh`) to the Drive
   folder `quran_app`, and share the folder with the service account
   `the Drive publishing service account` as Editor (it can overwrite files,
   not create them). Both files: "anyone with the link".
2. Put both file ids in `tool/drive_ids.env`:
   ```
   APK_ID=...
   JSON_ID=...
   ```
3. Run `tool/release.sh` once: it builds the APK with the update link and overwrites both
   files. Install that APK (from Drive or USB); later ones arrive by themselves.

## Every release
1. Bump `version:` in `pubspec.yaml` (the build number must rise).
2. `tool/release.sh`: the gate, the build with `UPDATE_URL`, then `tool/push_drive.sh`
   (APK first, then the manifest, both overwritten in place; ids and links stay).
3. Add a line to `docs/HISTORY.md`.

The service account key is `~/.config/quran-app/drive-sa.json` (the Quran app's own Drive account in Cloud project `quran-app-517312`; never commit or print). The App Store Connect key is `~/.config/quran-app/AuthKey_74U36NFBUK.p8`.
On a 403 / 429 from Google: stop and tell the owner.

## Google Play (owner uploads by hand)
`tool/build_play.sh` runs the gate and builds `~/Desktop/quran-upload/Quran-<version>.aab`:
no `UPDATE_URL` (no update button) and, through `android/app/src/play/AndroidManifest.xml`
(`-Pplay=true`), no install-packages permissions, which Play does not allow. Signed with the
TV release key, which acts as the Play upload key. Each upload needs a higher build number.
A Play-installed app never runs the Drive updater (`Updater.fromPlayStore`), even if
built with `UPDATE_URL`. With Play App Signing, Play-installed and Drive-installed copies have different signatures:
a phone switching channels must uninstall first.

## GitHub Actions (CI and store releases)
- `.github/workflows/ci.yml`: lint (`flutter analyze`), generated code current, structure rules,
  project map current, tests. On every push to `dev` and every pull request. Never deploys.
- `.github/workflows/release.yml`: on a push to `main` (the owner merging the release pull
  request): the gate, the next tag `v<x.y.z>` from the conventional commits (build number =
  run number + 10), the Android AAB (Google Play) and APK (Drive, self-updating), App Store
  Connect (iOS + macOS), a GitHub release with the APK and the AAB attached.
  Release notes: `distribution/whatsnew/whatsnew-tr-TR` and `whatsnew-en-US` (at most 500
  characters each); update them in the release pull request.
- CI checks out `<owner>/quran-sync` (folder `quran_sync`) beside the app (the pubspec path `../quran_sync`), so that
  repository must exist and be public (or the package comes from pub.dev).

### One-time setup (owner, in GitHub → Settings)
Rules → Rulesets → New → Import: `.github/rulesets/protect-main-dev.json` (main and dev: pull
request only, CI "Lint, structure & tests" green, no force push, no deletion).

Secrets and variables → Actions:

| Name | Kind | What |
|---|---|---|
| `PLAY_CI_ENABLED` | variable | `1` uploads the AAB to Google Play |
| `DRIVE_CI_ENABLED` | variable | `1` overwrites `Quran.apk` + `quran-update.json` on Drive (phones update themselves) |
| `DRIVE_APK_ID`, `DRIVE_JSON_ID` | variable | the two Drive file ids from `tool/drive_ids.env`; `DRIVE_JSON_ID` is also built into the APK as its update link |
| `DRIVE_SA_JSON` | secret | the Quran app's Drive service account key (`~/.config/quran-app/drive-sa.json`) |
| `PLAY_TRACK` | variable | `internal` (default), `alpha` (closed), `production` |
| `ANDROID_KEYSTORE_BASE64` | secret | `base64 -i prayer-times-release.jks` (the upload key) |
| `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | secret | from the TV app's `key.properties` |
| `PLAY_SERVICE_ACCOUNT_JSON` | secret | Play Console → Users and permissions: a service account with "Release apps" |
| `APPLE_CI_ENABLED` | variable | `1` turns the iOS and macOS jobs on |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` | secret | App Store Connect → Users and Access → Integrations: an API key with the Admin role (Admin lets Xcode sign in the cloud; no certificate in secrets) |

The jobs stay off until the variable is `1`, so `main` can be pushed before the secrets exist.
The APK and the AAB are built when Play or Drive is on, and attached to the GitHub release.
After a release reaches the stores, submitting for review / promoting to production stays a
manual step in Play Console and App Store Connect.
