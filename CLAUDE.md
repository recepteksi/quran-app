# Quran app — context for Claude

Read first: `README.md`, `docs/ARCHITECTURE.md` (rules, error handling), `docs/TESTING.md`, `docs/RESPONSIVE.md` (every window size),
`docs/RELEASE.md`, `docs/HISTORY.md`, `docs/regressions.md` (mistakes not to repeat). Sister project: `../prayer-times-tv` (same rules, same
owner); shared package: `../quran_sync`; all native code: our plugins on GitHub (`recepteksi/<name>`, copies in `../flutter-libs`).

## Owner's requirements
- Same architecture and code quality as the TV app; it shows the owner's code quality.
- `catch` only in `lib/core/base/` (BaseGuard); nothing may break.
- Code, comments, docs in English; UI words only in the ARB files (Turkish template + English).
- Car screen first (1024x600), touch targets at least 56 px; calm dark design, one gold accent.
- Releases: Google Play (AAB only, no APK unless asked) and the App Store (iOS + macOS).
- **Git (owner, 2026-12-11 evening): Claude does the local git work (branches, commits, local
  merges, checks) and writes the remote commands in its reply, in order; the owner runs every
  remote one (push, PR create / merge, run logs), spaced out.** Claude runs none, so the
  account is never blocked again (suspended twice in 2026-11).
  Flow (from Recipely): `main` = releases only, `dev` = working
  branch (no dev environment). Both protected (`.github/rulesets/protect-main-dev.json`,
  `.githooks/pre-commit` refuses commits on them): work on `feat|fix|refactor|chore/<name>` from
  `dev`, conventional commits (`feat(reader): …`), pull request into `dev` (squash); a release is a
  pull request `dev` → `main`, and `.github/workflows/release.yml` tags it and ships it to Play
  and App Store Connect. CI (`ci.yml`): analyze, structure, project map, tests.
- Next to publish (owner does the uploads): the package `quran_sync` (renamed from
  `quran_kit` 2026-12-09; GitHub repo `recepteksi/quran-sync`, later pub.dev; roadmap
  `../quran_sync/doc/ROADMAP.md`); `prayer-times-tv` goes to GitHub repo
  `recepteksi/prayer-times-app` (prepared 2026-12-10).
- Reciters: Turkish readers first; never rip recordings from other apps or YouTube.
- **Charity app, open source**: free, no ads, no money earned; the code will be public on
  GitHub for everyone to use (push only when the owner says, following `github-safety`). Owner's decision (2026-12-09): collect every
  complete (114-surah) recitation that is offered free to download (quran.com, mp3quran.net,
  archive.org, everyayah); asking each source for permission first is not needed.
  Still skip YouTube rips (`(256kbit).m4a` names, TV captures) and files cut from other apps.
- Reply to the owner in English, concisely.

## Rules (⚙ = checked by the gate; details in `docs/ARCHITECTURE.md`)
1. ⚙ Layers: core ← domain ← application ← infrastructure; presentation never imports infrastructure.
2. ⚙ One public declaration per file, named after it with its kind suffix; comments only above declarations.
3. ⚙ No bare numbers or strings; words only in the ARB files; everything else English.
4. ⚙ `catch` only in `lib/core/base/`; across layers a failure is a value.
5. ⚙ Presentation files and Cubits ≤ 300 lines, folders ≤ 15 files; `knownDebt` in
   `tool/structure/size_rules.dart` only shrinks.
6. ⚙ Every page is pumped on the 1024×600 car screen; use all of `test/helpers/screens.dart`.
7. No functions that return widgets: one widget class per file.
8. Text is never shrunk until it is unreadable and never cut: wrap it, page it or give it room.
9. A saved setting's key or meaning changes only with a migration and a test of the old value.
10. **Fixes**: a test that fails without the fix, a guard where possible, a row in
    `docs/regressions.md` (skill `bug-fix`). Look for the same fault in the sister app.
11. A release needs new `distribution/whatsnew` texts (tr + en, ≤ 500 characters) and a `docs/HISTORY.md` entry.

## Commands
```
export JAVA_HOME=/opt/homebrew/opt/openjdk@17
dart run build_runner build        # after adding an @injectable class
flutter gen-l10n                   # after editing the ARB files
flutter analyze && dart run tool/check_structure.dart && dart run tool/generate_project_map.dart && flutter test
flutter build apk --release
```

## Status (2026-12-09)
- Google Play app `com.recep.quran_app`, listing "Kur'an-ı Kerim". Internal test release
  1.0.0 (code 5) submitted, **in review** ("İncelemede"); the temporary name
  "com.recep.quran_app (unreviewed)" goes away after review. 1.2.0+10 AAB built 2026-12-09
  (`~/Desktop/quran-upload/`, with release notes and the Dart symbols; car auto-start, speed
  list, Arabic size, freeze fix, smaller); next build: +11. Play Console needs the
  foreground-service (special use) declaration for it. Play builds are obfuscated (keep symbols).
- App Review (iOS + macOS 1.1.1 (8)) asked for info (2.1): reply + videos in
  `~/Desktop/AppStore-Quran/`; build 8 has the playback-freeze bug, so upload a fixed build.
- iOS: bundle `com.recep.quranApp`, team 8PB3FJ7CPA, min iOS 18. TestFlight upload:
  `flutter build ipa --export-options-plist=<method app-store-connect, destination upload>`;
  App Store Connect app "Kur'an-ı Kerim – …" (SKU quranapp) exists; 1.1.1 (7) uploaded to
  TestFlight 2026-12-08. macOS: same bundle id, min macOS 15; archive with `xcodebuild -workspace
  macos/Runner.xcworkspace -scheme Runner archive -allowProvisioningUpdates`, then
  `-exportArchive` (upload); 1.1.1 (8) uploaded for iOS and macOS 2026-12-09 with Xcode 27.2 (release;
  27.1 was a beta and cannot be submitted).
- App Store kit: `~/Desktop/AppStore-Quran/` (texts, iPhone/iPad/Mac screenshots).
- Store kit: `~/Desktop/PlayStore-Quran/` (texts, icon, feature graphic, screenshots).
- Privacy policy: https://quran-tr.vercel.app/privacy (site in `site/`, Vercel project
  `quran-reader`; deploy `cd site && vercel deploy --prod` with the owner's go).
- Production on Play needs a closed test first: at least 12 testers opted in for 14 days
  (0 so far), then "Üretime başvur". The owner gathers testers.
- Next feature: video sharing (see memory `feature-plan-pro-features`). Builds only on the
  owner's word or when a feature set is done.
- Drive (sideload) channel: folder `quran_app` (id 1mjRs8zEZeTzRmW3Xgioj7foMFMcyQ5rh) still
  waits for the owner's upload; then fill `tool/drive_ids.env` and run `tool/release.sh`.
