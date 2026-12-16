---
name: bug-fix
description: How a bug is fixed in this repo so that it stays fixed — reproduce, a regression test named after the symptom that fails without the fix, the minimal fix, a mechanical guard where one is possible, and a row in docs/regressions.md. Use whenever fixing wrong behaviour a user, the owner or a review reported, or a crash. Skip for typos and copy tweaks.
---

# Bug fix

A bug fix is not finished at the fix. It ships the test that would have caught it, so the gate
finds the next one before anyone takes a build.

1. **Reproduce** it on the same kind of screen and build the reporter used, and find the root
   cause, not the nearest symptom.
2. **Write the regression test first** and see it FAIL on the unfixed code. If the fix is already
   there, take it out for one run. Name the test after the symptom the user saw, and say in a
   comment above it what was wrong and when. Layout bugs are
   pumped on every window in `test/helpers/screens.dart`, the car first.
3. **Minimal fix.** Then the test passes.
4. **Could the gate have caught it?** In this order: a rule in `tool/structure/`, a type that makes
   the state impossible, a short rule in `CLAUDE.md`. Not every bug becomes a rule.
5. **Record the class, not the incident**, as a row in `docs/regressions.md`.
6. **Same fault next door?** The two apps share `quran_sync` and most patterns: check the sister
   project (and the other designs / windows) for the same class.
7. Run the gate in `CLAUDE.md`. Say in the report what was not tested (a real TV, car, iPhone).
