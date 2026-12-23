# Quran (Kur'an-i Kerim): a calm Quran reader with recitation

A free Quran reader and player: the Arabic text with **the word being recited highlighted**, a
Turkish (Diyanet, Kur'an Yolu) or English (Saheeh International) meal under it, and recitations
by Turkish readers first. Built with Flutter for Android, iOS, macOS, Windows, Linux and the
web, and laid out first for a **car's head unit** (1024x600), then phones, tablets and desktops.

> **Charity work.** The app is free, has no ads, no accounts and no tracking, and earns no
> money. The code is open (MIT) so anyone can learn from it, improve it or build on it.

| Store | Link |
|---|---|
| Google Play | `com.recep.quran_app`, "Kur'an-ı Kerim" (testing) |
| App Store (iOS, macOS) | "Kur'an-ı Kerim" (in review) |
| Website, privacy | <https://quran-tr.vercel.app> |

## Features
- **Readers**: Tayyar Altıkulaç (default), Alafasy, Husary and Minshawi with all 114 surahs; İsmail
  Biçer (three ayahs still missing: 3:92, 5:82, 9:93); Fatih Collak, Bunyamin Topcuoglu and
  Abdulkadir Sehitoglu with most surahs. All have word-by-word timings and can be downloaded; then 9 readers from quran.com (Sudais, Shuraym,
  Abdul Basit and others), online only, also with word timings. More are being added (`docs/HISTORY.md`).
- **What to read**: a passage, a juz, or the whole Quran from any surah and ayah; the place
  reached is kept across restarts.
- **Search**: finds ayahs by their words, in the Arabic (without vowel marks) or the meal.
- **Translations**: the bundled meal (Diyanet / Saheeh International) or any translation
  quran.com offers, fetched a surah at a time.
- **Listening**: speed 0.5×–2×, a repeater (ayah, ayah range or section, N times), volume,
  previous / next ayah; keyboard and media keys.
- **Offline**: each reader's files download to the device (checked by size, never half a
  file); otherwise they stream.
- **Look**: six colour themes, sky backgrounds by the hour, separate text sizes for the Arabic and
  the meal, meal and word highlight on or off.
- **In the car** (Android): opens by itself when the car starts (optional), large touch
  targets (at least 56 px).
- **Languages**: Turkish and English.

## Quick start
```bash
# The shared package sits beside the app:
#   GitHub/quran-app   (this repo)
#   GitHub/quran_sync   (Quran text, reader widget, player)
flutter pub get
flutter run                                   # any connected device, or -d chrome / macos
```
Needs Flutter 3.50 (stable) and, for Android, Java 17
(`export JAVA_HOME=/opt/homebrew/opt/openjdk@17` on macOS).

After adding an `@injectable` class run `dart run build_runner build`; after editing the ARB
files run `flutter gen-l10n`. Both outputs are committed.

## Quality gate
The same checks run in the pre-commit hook and in CI (`.github/workflows/ci.yml`):
```bash
flutter analyze                               # lint (analysis_options.yaml)
dart run tool/check_structure.dart            # layer and naming rules (docs/ARCHITECTURE.md)
dart run tool/generate_project_map.dart       # PROJECT-MAP.md must be current
flutter test
```
Turn the hook on once per clone: `git config core.hooksPath .githooks`.

## Architecture
DDD / Clean Architecture, enforced by `tool/check_structure.dart`:
```
core  <-  domain  <-  application  <-  infrastructure
                           ^
                      presentation   (never imports infrastructure)
```
- One `ReaderCubit` (flutter_bloc) owns the app's only timer; get_it + injectable for DI.
- No `try`/`catch` outside `lib/core/base/` (`BaseGuard`): failures are values, nothing may
  crash the app.
- Every word on screen comes from the ARB files (`app_tr.arb` is the template).
- Every screen is checked at six window sizes (`docs/RESPONSIVE.md`).

Details: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) and the file-by-file
[`PROJECT-MAP.md`](PROJECT-MAP.md).

## Branches and contributing
- `main` holds releases only; `dev` is the working branch (there is no separate dev
  environment). Both are protected: changes arrive through pull requests with a green CI.
- Work on `feat/…`, `fix/…`, `refactor/…` or `chore/…` from `dev`, with conventional
  commits (`feat(reader): add the repeater`).
- Pull request into `dev` (squash). A release is a pull request from `dev` into `main`.

Issues and pull requests are welcome. Please keep the calm, dark design with one gold
accent, and the rules above.

## Releases
Merging into `main` runs `.github/workflows/release.yml`:
1. the CI gate;
2. the next version tag from the commits since the last one (`feat` → minor, anything
   else → patch, `!` → major); the build number is the run number + 10;
3. an obfuscated app bundle to Google Play (internal track unless `PLAY_TRACK` says
   otherwise);
4. iOS and macOS builds to App Store Connect;
5. a GitHub release with the notes in `distribution/whatsnew/`.

Secrets and one-time setup: [`docs/RELEASE.md`](docs/RELEASE.md).

## Recitations and texts
- **Quran text and meals**: quran.com / Quran Foundation (Uthmani text from Tanzil);
  Turkish meal: Diyanet (Presidency of Religious Affairs, Turkey); English: Saheeh International.
- **Recitations**: recordings offered free by their publishers, converted to 24 kbps Opus with
  our own word timings (forced alignment, `prayer-times-tv/tool/quran`). We never take
  recordings from other apps or from YouTube. Rights to each recording stay with its reader
  or publisher; if you hold them and want a recording removed, open an issue.
- **Font**: Amiri Quran, SIL Open Font License 1.1.

## Our packages
Native and reusable parts live in public packages anyone can use, with nothing of the apps in them:

| Package | What it does |
|---|---|
| [`open_on_wake`](https://pub.dev/packages/open_on_wake) | Opens an app when the TV, box or computer is switched on |
| [`screen_rest`](https://pub.dev/packages/screen_rest) | Screen really off for a while, back on at a set time |
| [`self_update`](https://pub.dev/packages/self_update) | Updates an app installed from an APK, from your own server |
| [`app_host`](https://pub.dev/packages/app_host) | Version, TV or phone, online, screen on, links |
| [`rough_location`](https://github.com/recepteksi/rough_location) | The approximate position, once, without Play services |

This app uses `open_on_wake` and `self_update` (from the next version). The text, the reader and the
player are in [quran-sync](https://github.com/recepteksi/quran-sync), shared with
[Prayer Times](https://github.com/recepteksi/prayer-times-app).

## Docs
| File | What |
|---|---|
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | layers, rules, error handling |
| [`docs/TESTING.md`](docs/TESTING.md) | the gate and what the tests cover |
| [`docs/RESPONSIVE.md`](docs/RESPONSIVE.md) | the six window sizes |
| [`docs/RELEASE.md`](docs/RELEASE.md) | Play, App Store, Drive channel, CI secrets |
| [`docs/HISTORY.md`](docs/HISTORY.md) | what was done when |

## License
The code is under the [MIT License](LICENSE). The Quran text, meals, recordings and font
keep their own licences (above).
