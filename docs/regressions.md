# Regressions — the class of each mistake, and what now catches it

Git records every fix; this records the lesson. One row per CLASS of mistake (CLAUDE.md
"Rules", fixes): a test that fails without the fix, a mechanical guard where one is possible
(`check_structure` or a lint beats a written rule), and a row here. Delete a row when it stops
teaching anything.

| Class | What happened | Guard |
|---|---|---|
| "Nothing now" taken for "back to the start" | Between two words no word was current; the reader showed no highlight and the first page, so large text flickered between 1/2 and 2/2 (user's video, 2026-12-30). | `quran_sync` 0.4.2: the last word stays until the next starts; `quran_sync_test.dart`. |
| A cover put over a problem | A dark box under the text kept the moon from hiding words, and looked like a black slab on every drawn background (user's photo, 2026-12-24). | The backgrounds themselves are calm: `app_background_test.dart` measures the contrast behind the text; `app_theme_test.dart` allows a box only over a photo. |
| A file kept under a name whose content changed | Corrected recordings got new timings in the app, but a device that had downloaded the old file went on playing it (found 2026-12-23, before release). | On start a file whose size is not the offered one is deleted; `voice_download_service_test.dart`. |
| A media position trusted without a table | On an iPad the board showed Hicr 36 while ayah 33 was heard (user's video, 2026-12-21). An Ogg file has no table of positions; WebKit guesses them from the average bit rate: 25 s off at minute 7, the more the longer the surah. Timings and recordings were right, and Chrome and the native apps were exact, so the earlier checks missed it. | For Apple's engine the web app repackages the voice as MP4 (`ogg_opus_mp4`, tested on the VM and in a browser); `device_bridge_web_test.dart` (run in Chrome by CI). Check a sound position by what is heard, not by `currentTime`: WebKit reports the asked second either way. |
| Labels cut in a row of choices | Six speed chips shared one phone-wide row, so a user saw "0…" and "1…" instead of 0,75× and 1,25× (2026-12-18). | Choice chips wrap and grow to their label (`ListeningSheet._options`); `reader_page_test.dart` checks that no speed label is cut on any window. |
| Text squeezed until it cannot be read | A long meal was shrunk to 10 px, then faded and cut; a user could not read it on a car screen (2026-12-16). | `quran_sync` pages a long ayah instead of shrinking it: `quran_sync_test.dart` (whole meal shown, readable size). |
| One setting that moves two things | "Text size" scaled the Arabic and the meal together, so the meal could not be made larger alone (2026-12-16). | Two settings, `arabicScale` and `mealScale`; a test moves one and checks the other, and one checks that older saved sizes look the same (`settings_repository_test.dart`, `settings_page_test.dart`). |
| A screen checked only where it was drawn | A wide, low car window left little height for the text while the bar's sides were empty (2026-12-16). | Wide windows show the surah in the bar (`ReadingStage`); `reader_page_test.dart` reads a long meal on all six windows of `test/helpers/screens.dart`. |
| CI that uses up an account limit | Every Apple build made a new development certificate until the account was full (2026-12-15). | Archives are not signed with a development certificate; only the export signs (`release.yml`, docs/HISTORY.md). |
| Driving a remote service too hard | GitHub suspended the account twice (2026-11-18/19) after bursts of pull requests and CI polling. | `github-safety` skill, `~/.claude/hooks/github-guard.sh`; no polling loops. |
