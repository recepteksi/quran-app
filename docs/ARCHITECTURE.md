# Architecture

The same DDD / Clean Architecture rules as the Prayer Times TV app (`../prayer-times-tv`) and the
owner's LGS and Recipely projects. `tool/check_structure.dart` enforces them on every run of the
gate; `PROJECT-MAP.md` lists every file (`dart run tool/generate_project_map.dart`).

## Layers
```
core  <-  domain  <-  application  <-  infrastructure
                           ^
                      presentation   (never imports infrastructure)
```
- **core**: `Failure` (sealed: storage, network, unavailable, unexpected), message keys,
  constants (`ValueConstants`, `CharConstants`, `appVersion`), base classes.
- **domain/<feature>**: pure Dart, no Flutter. Enums, read models, `*_rules.dart`
  (`QuranRules`: passages from recordings, labels, download order; `SettingsRules`), and the
  interfaces the infrastructure implements.
- **application/<feature>**: one use case per action (start reading, choose reader / passage /
  surah, control, manage voices, volume, speed, repeater, look, language, update check);
  `ReaderCubit`; DI
  (`di/injection.dart`, get_it + injectable) and the global error hooks.
- **infrastructure/<feature>**: `SettingsRepository` (shared_preferences),
  `QuranSessionService` (quran_sync wired to the settings and downloads),
  `VoiceDownloadService`, `DeviceService`, `UpdateService` (Android channel);
  `platform/` holds the io / web bridges; `config/AppModule` opens what must exist before
  the app runs.
- **presentation**: `QuranApp` and the reader feature's pages (reader, picker, voices,
  settings), each `<page>_page.dart` + `body/<page>_body.dart` + `widgets/`. Words only from
  the ARB files (`app_tr.arb` is the template, `app_en.arb` the second language).

Features: quran, reader, settings, device, update, background.

## State
One `ReaderCubit` for the whole app. It owns the **one timer** (it calls the player's
`tick()` and schedules the next tick for when the next word starts) and listens to the
player's notifiers and the downloads. `ReaderState` is sealed: `ReaderUnavailableState` (no
Quran text) or `ReaderReadyState`; `revision` forces a rebuild when only mutable objects
(player, downloads) changed.

## Error handling
One class catches errors: `BaseGuard` (`lib/core/base/base_guard.dart`), mixed into
`BaseRepository`, `BaseService` and the DI module. Everything else writes the happy path and
hands it to one of four doors:

| Door | A throw becomes | Used for |
|---|---|---|
| `guard(body, failure, onFailure:)` | `Left(failure)` | callers that must know: a voice file (`onFailure` deletes the half file), saving the settings, the update check |
| `guardSync(body, failure)` | `Left(failure)` | the same, synchronous |
| `guardOr(body, fallback)` | `fallback` | opening the voice folder, loading the text / readers, "online?" |
| `guardSyncOr(body, fallback)` | `fallback` | synchronous work with a safe default |

Every throw is logged with its stack (`dart:developer`, name `quran_app`). Platform bridges
and plugins simply throw. What nothing guards, a real bug, reaches the hooks installed first
in `main.dart` (`FlutterError.onError`, `PlatformDispatcher.onError`, `AppBlocObserver`).
A `Failure` carries a message key; `failure_copy.dart` turns it into words at the edge.
`check_structure` refuses `catch` / `.catchError` outside `lib/core/base/`.

## Rules (checked)
- Layer imports as above; core and domain import no Flutter; application no widgets.
- Presentation files and Cubits ≤ 300 lines, folders ≤ 15 files (`tool/structure/size_rules.dart`;
  its `knownDebt` only shrinks).
- One public declaration per file, named after the file; kind suffixes (`_rules`,
  `_use_case`, `_repository`, `_service`, `_interface`, `_read_model`, `_enum`, `_cubit`,
  `_state`, `_page`, `_body`).
- Pages use the app's own widgets: `AppScaffold`, `AppAppBar`, `AppText`, `AppButton`,
  `AppIconButton`, `AppChoiceTile`; no `elevation` in pages.
- No bare numbers or empty strings in pages, base widgets and drawings (`AppSizes`,
  `AppSpacing`, `AppRadii`, `ValueConstants`, `CharConstants`); colours only in `AppPalette`.
  A value only one class uses is a named `static const` at the top of that class (a painter's
  `_mosqueWidth`, `_moonAlpha`), and the code uses the name, so every number says what it is
  (owner, 2026-12-11). Fractions like `.45` count as numbers too.
- No Turkish in code; every ARB key used; docs in English.
- `getIt` only in `main.dart`, `di/` and pages; every injectable class annotated.
- Tests mirror `lib/`; every page and sheet is tested on the six windows of
  `test/helpers/screens.dart` (car first); see `docs/RESPONSIVE.md`.
- Android: the release key and `REQUEST_INSTALL_PACKAGES` are present.

## Gate
```bash
flutter analyze && dart run tool/check_structure.dart && dart run tool/generate_project_map.dart \
  && flutter test && (cd ../quran_sync && flutter test)
```
