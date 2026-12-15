# CHANGE: CAR-QA-004-FIX — Resolve TIRAR EL HACHA Against Enemies in Spanish Preprocessor

## Metadata

- **Cut ID:** `CAR-QA-004-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `955e07277c0978e1c64e34126497fca274acc980`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Resolved `QA-04-01` (`P1`) from `project_state/reports/PLAYTEST_CH_04.md`:

- **`07_godot_open_adventure/godot/src/core/interpreter.gd`:** in `_preprocess_command()`, `TIRAR`/`TIRA` + `AXE` now rewrites to `THROW AXE` when an axe target is present in the room (active dwarf via `_atdwrf()`, `DRAGON` in `DRAGON_BARS`, `TROLL`, `OGRE`, or `BEAR` in `UNTAMED_BEAR`), while preserving `DROP AXE` when no enemy target is present.
- **`07_godot_open_adventure/godot/tests/test_playtest_ch04.gd`:** promoted `TIRAR EL HACHA` into hard regression assertions covering both combat against a dwarf (`THROW AXE`) and peaceful drop (`DROP AXE`) (`109 checks, 0 failures`), plus tracked `test_playtest_ch04.gd.uid`.

## Files

- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch04.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch04.gd.uid`
- `project_state/reports/PLAYTEST_CH_04.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_004_fix_ch04_tirar_hacha/CHANGE.md`

## Verification

- `test_playtest_ch04.gd` -> PASS (`109 checks, 0 failures`)
- `test_preprocess_command.gd` -> PASS (`14 checks, 0 failures`)
- `test_upstream_axeorama.gd` -> PASS (`6 checks, 0 failures`)
- `test_upstream_dwarf.gd` -> PASS (`11 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
