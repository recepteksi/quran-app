# History

## 2026-12-30 — 1.7.3: the highlight goes from word to word without a gap
- User's video at 200 %: in every breath between two words the highlight went out, and an ayah of two pages
  jumped to its first page. The current word was 0 there; `quran_sync` 0.4.2 keeps the word just recited
  until the next one starts (its test: "the highlight never goes out in a breath between two words").
- Not watched on a phone before the release.

## 2026-12-24 — 1.7.2: everything below down to 1.7.1
- `quran_sync` 0.4.1 (a wrong answer from quran.com no longer stops the reading).
- The Play build tried on an Android 17 phone emulator: update over 1.1.1 with the place kept, sound and
  highlight, pause, and opening by itself when the screen turns on (`open_on_wake`). Not in a real car.

## 2026-12-24 — No black box behind the text on drawn backgrounds (not released yet)
- User's photo: a black slab behind the ayah on the night sky. The box of 1.7.0 is now only for
  real photos.
- It hid a real problem: without it the moon almost erased the letters over it. Moon, sun, the glow at
  the horizon and the mihrab's lamp are softer instead; the ink's contrast is at least 4.5 everywhere the
  text can stand (`app_background_test.dart`: all backgrounds, six colour themes, six windows).
- Without the box the text stands 24 from the edges. The long-ayah test now measures with the real fonts
  (Flutter's test font is all wide squares) and asks for a translation of at least 16, not 12.

## 2026-12-23 — Native code in plugins (not released, not tried on a device)

- Opening when the car starts and the self-update come from `open_on_wake` and `self_update` in
  `../flutter-libs`, shared with Prayer Times. A choice made in an older version is kept
  (`quran_autostart/enabled` in the manifest).

## 2026-12-23 — Corrected voice files (not released)

- New recordings on Drive: `sehitoglu` 3 (new), 5, 6 and 9, `husary` 6 and 26 (index.json from Prayer
  Times). A device that downloaded an old file deletes it on start and fetches the new one: old
  sound beside new timings would have put the highlight on the wrong ayah.
- Deleting a voice while it downloads no longer shows a network error.

## 2026-12-22 — The highlight follows Alafasy (not released)

- The timings from quran.com drifted by up to an ayah in nine surahs (37 most). Aligned again and
  listened to in Prayer Times (`tool/quran/check_heard.py`); only `index.json` changed.
- The same for Minshawi in surahs 4, 6, 13 and 37.

## 2026-12-22 — The right ayah in Safari (web, not released)

- Safari (every browser on an iPhone or iPad) jumped to the wrong second in our Ogg Opus voices: Hicr
  36 played ayah 33. The web app now repackages the voice as MP4 in memory on Apple's engine
  (`ogg_opus_mp4`, in `../quran_sync`). Found in Prayer Times, which shares this code.

## 2026-12-18 — Speed labels whole on phones (1.7.1)

- The six reading-speed chips in the listening sheet were squeezed into one row and read "0…"/"1…" on phones; they now wrap and take the width of their label (`listening_sheet.dart`, test in `reader_page_test.dart`, row in `docs/regressions.md`).

## 2026-12-16 — User feedback: long meals readable, own meal size (1.7.0)
- A long meal is shown page by page with its part of the Arabic instead of being shrunk and cut
  (`quran_sync` 0.4.0).
- The surah line moved from the top to the bottom; in wide windows (car, phone on its side) it stands in
  the free ends of the control bar, so the text gets the full height.
- Arabic and meal share one see-through box, now over the drawn backgrounds too.
- Settings: "Arabic text size" and "translation text size" are separate (80–200 %). Sizes saved by older
  versions look the same.
- Rules brought over from Recipely and LGS: `docs/regressions.md`, the `bug-fix` skill, the
  `code-reviewer` agent, numbered rules in CLAUDE.md, size limits in the checker.
- Checked in rendered screens (car, phones, tablet), not in a real car.

## 2026-12-15 — All photos offline; Apple signing in CI (1.7.0)
- Background photos: opening the page downloads every photo at full size (33 photos, ~40 MB, once),
  with a count under the title; afterwards any photo works without the internet (checked in Prayer Times,
  same code, on an emulator with no DNS). "Update photos" reads the site's list again, drops photos taken off it and
  fetches new ones; "delete downloaded" keeps the photo in use. The web keeps them in the browser's
  cache storage, so a chosen photo survives a reload.
- Apple release job: the archive is no longer signed with a development certificate (every runner made
  a new one until the account's limit: "Choose a certificate to revoke"). iOS is archived unsigned,
  macOS ad hoc (keeps the sandbox entitlements); only the export signs, with Apple's cloud-managed
  distribution certificate. Both apps' iOS and macOS archives exported locally this way.
- The App Store texts are filled from `distribution/whatsnew` after the upload (`tool/app_store_notes.rb`):
  "What's New" of the next version (its page is made if none is open) and TestFlight's "What to Test",
  iOS and macOS, Turkish and English. Apple takes no "What's New" for an app's first version.
  Tested against a fake App Store Connect server only.

## 2026-12-15 — The reading goes on from the ayah reached (1.6.0)
- Every ayah reached is saved (whole Quran and passages), not only the surah: the app reopens there,
  paused. ⏮ and "restart" still reach the ayahs before it, and the repeater can use the whole surah; a
  range repeat begins at its first ayah. Settings writes only what changed. Checked on an emulator
  with sound (killed at Bakara 5, reopened at Bakara 5).

## 2026-12-14 — Photo backgrounds, juz stays marked
- Settings → Background → **Photo**: real photos from Prayer Times' site catalog
  (`prayer-times-tv.vercel.app/backgrounds/backgrounds.json`, 31 Pexels photos). Previews download
  when the page opens and stay; the full-size crops only when chosen; "Delete downloaded
  backgrounds" keeps the photo in use. Nothing bundled.
- Over a photo each part has its own see-through box (surah name, Arabic name, Arabic, meal:
  `quran_sync` 0.3.2 `partBox`; the button bar and idle hint here), checked from the car screen to
  phones; the Arabic's marks and highlight stay inside its box.
- The reading list keeps a juz chosen from the juz list marked and opens at it (setting `juz`).

## 2026-12-08 — 1.0.0+1
- New project: the TV app's Quran screen as its own app, for a car head unit (1024x600) first,
  then phones, tablets, desktops and the web. Name "Quran", id `com.recep.quran_app`.
- `quran_sync` moved out of the TV project to `../quran_sync`, shared by both apps.
- Architecture as in the TV app (DDD / Clean layers, `check_structure`, Cubit, get_it /
  injectable, App* base widgets, ARB texts in Turkish and English).
- Errors caught only in `BaseGuard` (core/base); global hooks for the rest.
- Pages: reader (title, notice line, highlighted ayah and meal, controls), picker (passages,
  surahs, starting ayah), voices (download / stop / delete per reader), settings (language,
  update, version, credits).
- Android updates through Google Drive (`tool/release.sh`, `docs/RELEASE.md`): owner uploaded
  `Quran.apk` + `quran-update.json` to `prayer_times/quran_app/` (ids in `tool/drive_ids.env`);
  1.0.0+1 rebuilt with the update link and pushed over both files (sha256 checked).
- Gate green: analyze, structure, 45 tests. Built: Android APK, web, macOS. Checked on the
  tablet emulator: starts, plays.

## 2026-12-08 — Play Store build
- `tool/build_play.sh`: app bundle for Google Play (internal testing first), without the Drive
  updater's link and permissions. 1.0.0+1 built: `~/Desktop/quran-upload/Quran-1.0.0+1.aab`.

## 2026-12-08 — 1.0.0+2
- Self-update never runs when Google Play installed the app (`Updater.fromPlayStore`, installer
  `com.android.vending`): no request, no download; Play alone updates it. Play bundle built:
  `~/Desktop/quran-upload/Quran-1.0.0+2.aab`.

## 2026-12-08 — 1.0.0+3
- Own icon: the TV app's navy, gold, onion dome and crescent, with an open Quran on a rahle
  instead of the prayer-time arches. Drawn by `tool/brand/make_icons.py` (Android legacy +
  adaptive + themed, web, macOS, Play 512 px). Play bundle `Quran-1.0.0+3.aab`.

## 2026-12-08 — 1.0.0+4
- Reading speed 1× / 1.5× (button right of "next ayah", kept in settings). `quran_sync`:
  `QuranPlayer.setSpeed`; the highlight reads the audio's own position, so it stays on the
  word heard; `tick` waits and the text-only pace are scaled to the speed (tests in both).
- Reader page also tested on a 360 px phone.

## 2026-12-08 — listening and look (not built yet)
- Listening sheet (the button right of "next ayah"; icon = repeat mode, badge = speed):
  speed 0.75× / 1× / 1.25× / 1.5×; repeater: none, this ayah (N times each, then the next —
  for memorising), a range of the surah or passage (slider + one-ayah steps), or all of it;
  count (endless, 2–10) and a silence before each repeat (0–10 s). `quran_sync`:
  `QuranPlayer.setRepeat` / `QuranRepeat`, loops on the ayah's exact end (audio and text-only).
- Settings → appearance: Prayer Times TV's six colour themes, background (plain, sky of the
  hour, night, dawn, day, dusk — the TV sky and mosque), text size 80–150 %, meal on/off, word
  highlight on/off (`QuranReaderStyle.followWords` / `textScale`).
- `docs/RESPONSIVE.md` (Flutter adaptive guide + Material 3 widths); every page test runs on
  360x640, 390x844, 844x390, 1024x600, 1280x800, 1600x1000.

## 2026-12-08 — the owner's icon
- The owner's own design (`tool/brand/app_icon_master.png`: gold dome, crescent, open Quran on
  a rahle, navy #051234) replaces the drawn icon everywhere: Android legacy, adaptive (emblem
  in the safe zone) and themed monochrome, Play 512 px, web, macOS. `tool/brand/make_icons.py`.

## 2026-12-08 — 1.0.0+5 (Play internal test)
- Built with `tool/build_play.sh`: speed, repeater, look settings (themes, sky backgrounds,
  text size, meal and word-highlight switches) and the owner's icon.
- Play Store kit in `~/Desktop/PlayStore-Quran/` (texts, 512 icon, 1024x500 feature graphic,
  8 phone and 4 tablet screenshots rendered from the app).

## 2026-12-08 — 1.1.0+6
- Picker: choosing a surah/ayah or passage goes straight back to the reader; a gold ring
  turns around play/pause while the audio loads. The surah list opens at the surah being
  read. The ayah dialog has a Cancel button.
- Speed button on the controls ("1×", a tap moves to the next speed; gold when not 1×).
- Background choices show a picture of each background.

## 2026-12-08 — 1.1.1+7 (Play + first iOS build)
- Voices page: the counter's placeholders were swapped ("0 of 0 MB files · 114"); fixed in the
  Turkish template's placeholder order.
- iPhone / Mac: Apple's player cannot open a Drive link, so `DeviceBridge.audioBlobUrl`
  fetches the whole Opus file into a 3-file cache first (Ogg Opus itself plays on iOS 18+).
  macOS got `network.client` (it could neither stream nor download). iOS: audio session
  "music" (lock screen, silent switch), background audio, name "Quran", no-encryption key,
  minimum iOS 18, the real app icon (`make_icons.py` now writes it).
- Splash: the icon navy #051234 with the emblem on Android (pre-12 and 12+), iOS and web;
  Flutter's window background is the app's #0E1626 (no white flash). `make_splash.py`.
- Built `Quran-1.1.1+7.aab`/`.apk`/`.ipa` in `~/Desktop/quran-upload/`. The TestFlight upload
  needs the App Store Connect app record for `com.recep.quranApp` (owner creates it).
- App Store kit in `~/Desktop/AppStore-Quran/` (texts TR/EN, screenshots iPhone 6.9", iPad 13",
  Mac 1440x900, taken on simulators / the Mac with sound never played).
- macOS prepared for the Mac App Store: name "Quran", team 8PB3FJ7CPA, category Reference,
  no-encryption key, minimum macOS 15, first window 1280x800 centred. Archive builds; the
  upload waits for Xcode's account sign-in (Settings → Accounts).
- Settings: background tile labels wrap to two lines (cut off on iPad).

## 2026-12-09 — 1.1.1+8 (App Store: iOS + macOS)
- Rebuilt with Xcode 27.2 (27B52); 27.1 was a beta, whose builds App Store review refuses.
  iOS and macOS 1.1.1 (8) uploaded to App Store Connect. Screenshots for the 6.3" slot
  (1206x2622) added to the kit. Android release builds are the AAB only from now on.

## 2026-12-09 — 1.2.0+10 (Play AAB): App Review answer, car fixes
- App Review (Guideline 2.1) asked for a recording and app details: reply text and two
  walkthrough videos (iOS Simulator, macOS window) in `~/Desktop/AppStore-Quran/`, recorded by
  `integration_test/review_walkthrough_test.dart`.
- Fixed (quran_sync): choosing a new reading while one played could freeze the reading (a tick
  during the fetch read the new range against the old clip: RangeError). Regression test added.
- Speed: 0.5× and 2× added; the speed button opens a list to choose from (was: tap to cycle).
- Settings: "Arabic text size" (the Arabic alone, the meal keeps its size) beside "Text size",
  with a live preview.
- Car screen (from a video of the head unit): larger icons (top bar 30, controls 32/40), a
  larger speed label and reciter name, a thicker volume bar.
- Android: "Open when the car starts" (off by default): boot receiver + screen-on watcher
  (foreground service, special use) + "display over other apps", as in Prayer Times TV.
  Play Console needs the foreground-service declaration for the special-use type.
- Smaller: Android icons and splash as WebP (made by tool/brand/*.py), R8 code and resource
  shrinking written out in build.gradle.kts, Play builds obfuscated with the Dart symbols kept
  beside the bundle (`symbols-<version>/`). A phone downloads ~11.6 MB (was ~12.5 MB).

## 2026-12-10 — Search, juz, translations, more readers (no release yet)
- quran_sync 0.2.0: quran.com readers, translations, search, juz / page lookups, API docs.
- Reader: search box and juz list on the "What to read" page; meal choice in Settings (bundled
  or any quran.com translation); quran.com readers (online only) after the others.
- Three Turkish sets from archive.org (`prayer-times-tv/tool/quran/build_hatim.py`), on the
  owner's Drive: Fatih Collak 113 surahs (68 does not align), Bunyamin Topcuoglu 112 (37 and
  44 dropped), Abdulkadir Sehitoglu 92 (gaps and mixed sources). Missing surahs are read by
  Altikulac. Alafasy, Husary and Minshawi as downloads too (our Opus copies on Drive, all
  114 surahs); quran.com's copies of them are left out (`QuranRules.ownCopies`), 9 remain.
  `index.json` rebuilt (same file in both apps).
- Gate green: 54 tests.

## 2026-12-11 — Backgrounds, named buttons, named numbers (no release yet)
- Owner: the backgrounds looked all the same. Each sky now has its own colours and light:
  night black-blue with a crescent, dawn indigo to rose with a fading crescent, day blue with
  the sun, dusk purple to red with the sun setting behind the mosque. Skies take only a touch
  of the colour theme (`AppPalette.skyTinted`), so they stay apart under every theme. Two new
  backgrounds: a faint eight-pointed-star pattern ("Desen") and a mihrab arch with a lamp
  ("Mihrap"), both in the theme's accent.
- Ease of use (research: older users find labelled buttons faster than bare icons; tooltips
  need a hover): the reading page's top buttons carry a short word (`barRead`, `barReader`,
  `barDownloads`, `barSettings`) from 640 px wide; narrow phones keep icons alone. Nothing else added: the owner
  wants the app simple.
- Rule (owner): every number is named. Drawings lost their exemption; each painter keeps its
  measures as `static const` at the top. `check_structure` also catches `.45` fractions now.
- Readers: the code already lists the TV app's eight readers plus quran.com's; installed
  copies get them with the next release (1.2.0 on `main` predates them).
- Gate green: 54 tests.

## 2026-12-11 — quran_sync ready for pub.dev; CI once
- quran_sync 0.3.0 bundles no translation (copyrighted): the Turkish and English meals moved
  to the unpublished `quran_meals` package (`../quran_sync/meals`); the app loads them with
  `QuranText.load(meals: quranMeals)`, so the offline meal is unchanged. Credits name the
  Tanzil Project (its licence asks for the source and a link). The Windows and Linux audio
  libraries are now listed in the app (quran_sync leaves them to apps).
- CI runs once per pull request (no second run after the merge into `dev`).
- First CI release (PR #8): the Android files built, but Google Play refused the upload
  ("The caller does not have permission": the service account needs access in Play Console);
  iOS and macOS stopped with exit code 1 (log to read). Workflow actions moved to the Node 24
  majors (checkout, setup-java, upload/download-artifact v5).

## 2026-12-11 — quran_sync from pub.dev
- quran_sync 0.3.0 is published on pub.dev (pub.dev/packages/quran_sync); the app now uses
  `quran_sync: ^0.3.0` instead of the path. The offline meals stay a path package
  (`../quran_sync/meals`, never published), so CI still checks the quran-sync repo out.

## 2026-12-14 — a simpler reading screen (owner's feedback)
- The top bar (title, reader, and the surah / reader / download / settings buttons) is gone: one bottom bar holds
  menu, ⏮ ⏯ ⏭ and the listening button. The menu (`ReaderMenuSheet`) shows what is read and by
  whom, then the reading, reader, voices, "from the start" and settings. Volume moved into the
  listening sheet with speed and repeat; the speed button and the volume slider left the bar.
- Meal list: only translations in the app language (Turkish app → Turkish meals), no language
  line under each. The bundled Turkish meal is named after Diyanet's Kur'an Yolu meal (it
  is not the same as quran.com's older Diyanet translation).
