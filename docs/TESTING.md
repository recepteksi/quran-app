# Testing

## Gate (all must pass)
```bash
flutter analyze
dart run tool/check_structure.dart
dart run tool/generate_project_map.dart
flutter test
(cd ../quran_sync && flutter test)
```

## What the tests cover (`test/` mirrors `lib/`)
- `core/base/base_guard_test.dart`: a result is `Right`, a throw is `Left(failure)`, `onFailure`
  tidies up; the synchronous door too.
- `domain/quran/rules/quran_rules_test.dart`: passages from recordings (joined clips, Mushaf
  order, none without recordings), labels, download order.
- `infrastructure/settings/`: defaults, write then read after a restart, broken values fall
  back to defaults.
- `infrastructure/quran/`: both readers cover all 114 surahs; 32 Bicer passages; the whole
  Quran queues 114 surahs from the chosen ayah; progress is saved; passages and restart; a
  reader without the passage falls back to the whole Quran. Downloads: file names, order from
  the surah being read, a failed file stops the download and is discarded, delete, web.
- `application/reader/cubit/`: start paused with the title and reader, play starts the
  reading, passages and language switch, the update check at start, no text.
- `presentation/reader/pages/<page>/`: every page and sheet on the six windows of
  `test/helpers/screens.dart` (car 1024x600, small phone 360x640, phone in both orientations,
  tablet, desktop); taps through the real app (play, readers sheet, the listening sheet's
  speed and repeater, choosing a passage, downloading, colour theme, background, meal and word
  highlight switches, the language). Any overflow fails.
- `quran_sync`: the repeater (an ayah N times then the next, a range, a pause before a
  repeat, no repeat / all N times), text-only repeat, speed, and the reader at seven window
  sizes with the smallest and largest text size.

`test/helpers/` builds the real repository, session, use cases and Cubit over a recording
player (`RecordingPlayer`) and in-memory voice files (`FakeVoiceFiles`).

## By hand
Android: `flutter build apk --release`, install on an emulator (`Nexus_10` tablet or a phone
AVD) with `adb install -r`, start, press play. The emulator has no audio device when started
with `-no-audio`: check the pause icon and that nothing is logged as an error.
