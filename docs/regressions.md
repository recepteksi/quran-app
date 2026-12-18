# Regressions — the class of each mistake, and what now catches it

Git records every fix; this records the lesson. One row per CLASS of mistake (CLAUDE.md
"Rules", fixes): a test that fails without the fix, a mechanical guard where one is possible
(`check_structure` or a lint beats a written rule), and a row here. Delete a row when it stops
teaching anything.

| Class | What happened | Guard |
|---|---|---|
| Labels cut in a row of choices | Six speed chips shared one phone-wide row, so a user saw "0…" and "1…" instead of 0,75× and 1,25× (2026-12-18). | Choice chips wrap and grow to their label (`ListeningSheet._options`); `reader_page_test.dart` checks that no speed label is cut on any window. |
| Text squeezed until it cannot be read | A long meal was shrunk to 10 px, then faded and cut; a user could not read it on a car screen (2026-12-16). | `quran_sync` pages a long ayah instead of shrinking it: `quran_sync_test.dart` (whole meal shown, readable size). |
| One setting that moves two things | "Text size" scaled the Arabic and the meal together, so the meal could not be made larger alone (2026-12-16). | Two settings, `arabicScale` and `mealScale`; a test moves one and checks the other, and one checks that older saved sizes look the same (`settings_repository_test.dart`, `settings_page_test.dart`). |
| A screen checked only where it was drawn | A wide, low car window left little height for the text while the bar's sides were empty (2026-12-16). | Wide windows show the surah in the bar (`ReadingStage`); `reader_page_test.dart` reads a long meal on all six windows of `test/helpers/screens.dart`. |
| CI that uses up an account limit | Every Apple build made a new development certificate until the account was full (2026-12-15). | Archives are not signed with a development certificate; only the export signs (`release.yml`, docs/HISTORY.md). |
| Driving a remote service too hard | GitHub suspended the account twice (2026-11-18/19) after bursts of pull requests and CI polling. | `github-safety` skill, `~/.claude/hooks/github-guard.sh`; no polling loops. |
