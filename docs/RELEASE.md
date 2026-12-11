# Android release

**Not published on Drive (owner, 2026-12-10):** the Quran app ships through Google Play and
the App Store; the APK is only attached to the GitHub release. The Drive self-update below is
kept in the code but not used.

## Drive self-update (not used)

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

The service account key is `~/.config/prayer-times-tv/drive-sa.json` (never commit or print).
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
  project map current, tests. Once per pull request (not again after the merge). Never deploys.
- `.github/workflows/release.yml`: on a push to `main` (the owner merging the release pull
  request): the gate, the next tag `v<x.y.z>` from the conventional commits (build number =
  run number + 10), the Android AAB (Google Play) and APK, App Store Connect (iOS + macOS),
  a GitHub release with the APK and the AAB attached.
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
| `PLAY_CI_ENABLED` | variable | `1` uploads the AAB to Google Play (the AAB and APK are always built) |
| `PLAY_TRACK` | variable | `internal` (default), `alpha` (closed), `production` |
| `ANDROID_KEYSTORE_BASE64` | secret | `base64 -i prayer-times-release.jks` (the upload key) |
| `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | secret | from the TV app's `key.properties` |
| `PLAY_SERVICE_ACCOUNT_JSON` | secret | The app's own service account `drive-publisher@quran-app-517312` (key `~/.config/quran-app/drive-sa.json`; Play Console access to the app; its Cloud project needs the Google Play Android Developer API on). Not the TV app's `play-publisher` |
| `APPLE_CI_ENABLED` | variable | `1` turns the iOS and macOS jobs on |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` | secret | App Store Connect → Users and Access → Integrations: a **Team** API key with the **Admin** role (only that lets Xcode sign in the cloud; an Individual or lower-role key fails the export with "Cloud signing permission error"; no certificate in secrets) |

The jobs stay off until the variable is `1`, so `main` can be pushed before the secrets exist.
After a release reaches the stores, submitting for review / promoting to production stays a
manual step in Play Console and App Store Connect.

### When the upload fails
- Play: **"The caller does not have permission"** — Google refuses the service account. In
  Play Console → Users and permissions, invite the service account's e-mail (the
  `client_email` in its JSON key), give it this app with "Release to testing tracks" (and
  "Release to production" if `PLAY_TRACK` is production), then re-run the job. The Google
  Cloud project of the key must have the "Google Play Android Developer API" enabled.
  Still refused after granting it? Check that the invited e-mail is exactly the key's
  `client_email`; new access can take up to a day to reach the API (a small edit to the
  app's store listing, saved and undone, is said to speed it up).
- App Store: read the failed step's log (`gh run view <run id> --log-failed`); a missing
  `app/build/symbols` is only a result of the build failing earlier.
- App Store: **"No `Podfile' found"** — the iOS and macOS plugins are Swift packages (no
  CocoaPods); the job must not run `pod install` (removed 2026-12-11).
