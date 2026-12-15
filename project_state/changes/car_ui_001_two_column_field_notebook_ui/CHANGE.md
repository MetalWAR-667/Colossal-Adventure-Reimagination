# CHANGE: CAR-UI-001 — Two-Column Layout & Field Notebook («Cuaderno de Exploración») UI/UX

## Metadata

- **Cut ID:** `CAR-UI-001`
- **Status:** `CLOSED / PASS`
- **Baseline:** `e44ab7849c071958598e5cccc991af730fb47e75`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`

## Summary

Replaced the rigid single-column layout and cold slate default theme with a cohesive **two-column «Cuaderno de Exploración»** interface harmonized with Direction C (*Línea solar* `#f8efdc`/`#333d37`):

- **Theme (`ui_theme.gd`):** warm charcoal-forest surfaces (`#1b211d` / `#232a25`), subtle stone borders (`#3e4841`), brass lantern focus accents (`#c89b54`), warm ivory narrative (`#ece4d3`), amber command echoes (`#e0a458`), and sage notes (`#9ec4a3`).
- **Two-column layout (`main.gd`):** resizable `HSplitContainer` with collapsible left map sidebar (`MapView`, `toggle_map_panel()`) and right column pairing framed `IllustrationView` above `Terminal`.
- **Live HUD & quick actions (`main.gd`):** header card displaying readable room title (`world.describe_short()`), chapter title, live score (`/430`), turn counter, lamp state, and zero-focus quick action buttons (`Mapa`/`Ocultar mapa`, `Mirar`, `Inv`, `Guardar`, `Cargar`, `Omitir`, `ES`/`EN`).
- **Terminal ergonomics (`terminal.gd`):** `↑`/`↓` command history with draft preservation and consecutive duplicate collapsing, improved line spacing, and localized prompt placeholder.
- **Map harmony (`map_view.gd`):** updated graph/node/edge colors to match the Field Notebook palette while preserving all navigation, camera, and `Tab` debug behaviors.

## Files

- `.gitignore`
- `07_godot_open_adventure/godot/src/ui/ui_theme.gd` (+ `.uid`)
- `07_godot_open_adventure/godot/src/ui/terminal.gd`
- `07_godot_open_adventure/godot/src/ui/map_view.gd`
- `07_godot_open_adventure/godot/src/ui/main.gd`
- `07_godot_open_adventure/godot/tests/test_runtime_illustration.gd`
- `07_godot_open_adventure/godot/tests/test_ui_ux.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_ui_001_two_column_field_notebook_ui/CHANGE.md`

## Verification

- `run_tests.gd` -> PASS (`1523 checks`)
- `test_runtime_illustration.gd` -> PASS (`64 checks, 0 failures`)
- `test_ui_ux.gd` -> PASS (`31 checks, 0 failures`)
- `test_ch01_vector_art.gd` -> PASS (`455 checks, 0 failures`)
- `test_grate_state_art.gd` -> PASS (`150 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
