# Project map

**GENERATED — do not edit.** `dart run tool/generate_project_map.dart` rewrites it; `dart run tool/check_structure.dart` fails while it is stale. Rules: [CLAUDE.md](CLAUDE.md). 145 source files.

`core` → nothing · `domain` → core · `application` → domain · `infrastructure` → domain · `presentation` → application, domain. `main.dart` and `application/di/` are the composition root.

## Features — `lib/<layer>/<feature>/<kind>/`

| feature | domain | application | infrastructure | presentation pages |
|---|---|---|---|---|
| `background` | enums 1 · interfaces 1 · read_models 2 | use_cases 5 | repositories 1 |  |
| `device` | interfaces 2 · read_models 1 | use_cases 3 | services 2 |  |
| `quran` | enums 5 · interfaces 2 · read_models 4 · rules 1 | use_cases 12 | services 2 |  |
| `reader` |  | cubit 2 |  | photos, picker, reader, settings, voices |
| `settings` | enums 4 · interfaces 1 · read_models 1 · rules 1 | use_cases 3 | repositories 1 |  |
| `update` | enums 1 · interfaces 1 · read_models 1 | use_cases 1 | services 1 |  |

Kind folders hold one suffix each: entities · value_objects · read_models · enums · interfaces · rules · validators · use_cases · cubit/<page> · repositories · services. A page folder: `<page>_page.dart`, `body/<page>_body.dart`, widgets/.

## Shared folders

- `core/base/` _(4)_
- `core/constants/` _(4)_
- `core/failure/` _(1)_
- `core/validators/` _(0)_
- `application/di/` _(2)_
- `infrastructure/config/` _(2)_
- `infrastructure/network/` _(0)_
- `infrastructure/platform/` _(11)_
- `presentation/base/` _(29)_ — ui
- `presentation/debug/` _(0)_
- `presentation/router/` _(0)_
- `presentation/base/ui/widgets/` — app_bar, buttons, canvas, scaffold, text, tiles

## Tests — mirror lib

`test/<layer>/<feature>/`. Page tests pump the 1024×600 car screen (and phone, tablet, desktop sizes); the audio plugin is faked.

## Gate

`flutter analyze` · `dart run tool/check_structure.dart` · `flutter test`
