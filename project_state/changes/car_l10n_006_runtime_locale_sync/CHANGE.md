# CHANGE: CAR-L10N-006 — Full ES/EN Runtime Sync (Menu Button, Terminal Narrative, Map & Typed Commands)

## Metadata

- **Cut ID:** `CAR-L10N-006`
- **Status:** `CLOSED / PASS`
- **Baseline:** `01d7c8315aa6248440e68a6eebdae47a17543752`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`

## Summary

Synchronized runtime `ES`/`EN` language switching across the menu button (`toggle_locale()`), terminal narrative, header subtitle, `MapView`, and typed `IDIOMA`/`LANG` commands without touching `Interpreter`, `GameState`, `OaRng`, or `CommandParser`:

- **Read-only narrative preview (`main.gd`):** clicking `EN`/`ES` prints the localized confirmation note and immediately re-describes the current room and visible objects (or `PITCH_DARK` if dark) in the newly selected language, consuming zero turns and zero RNG calls.
- **Localized header & typed commands (`main.gd`):** `subtitle_label` uses a localized chapter label (`world.chapter_title` vs `"Open Adventure (Chapters 01–11)"`), and `_on_command()` detects `world.get_locale()` changes from typed `LANG`/`IDIOMA` commands to refresh `terminal`, `map_view`, and `_quick_bar`.
- **Dynamic map localization (`map_view.gd`):** added `refresh_locale()` to translate mode/center buttons, guide header, empty-exits text, room header, observed-transition label, exit buttons, and tooltips.

## Files

- `07_godot_open_adventure/godot/src/ui/map_view.gd`
- `07_godot_open_adventure/godot/src/ui/main.gd`
- `07_godot_open_adventure/godot/tests/test_ui_ux.gd`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_l10n_006_runtime_locale_sync/CHANGE.md`

## Verification

- `test_ui_ux.gd` -> PASS (`40 checks, 0 failures`)
- `test_audio.gd` -> PASS (`62 checks, 0 failures`)
- `test_runtime_illustration.gd` -> PASS (`64 checks, 0 failures`)
- `test_l10n_infrastructure.gd` -> PASS (`2439 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
