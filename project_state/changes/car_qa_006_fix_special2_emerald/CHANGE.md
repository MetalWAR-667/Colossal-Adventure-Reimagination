# CHANGE: CAR-QA-006-FIX — Resolve P0 Special 2 (PLOVER + EMERALD) Dependency Freeze

## Metadata

- **Cut ID:** `CAR-QA-006-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `f58f02c7333c4df78d2f22023f5bd61793ba0e06`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Resolved `QA-06-01` (`P0`) from `project_state/reports/PLAYTEST_CH_06.md`:

- **`07_godot_open_adventure/godot/src/core/interpreter.gd`:** in `special_id == 2` (`PLOVER` with `EMERALD`), called `_ensure_structural_object("EMERALD")` and checked `not world.objects.has("EMERALD") and world.get_structural_object("EMERALD").is_empty()` instead of requiring `world.objects.has("EMERALD")` alone. This unblocks `LOC_PLOVER` -> `LOC_FOOF6` -> `LOC_Y2` (and reverse) while preserving synthetic `test_travel_cycle.gd` fixtures.
- **`07_godot_open_adventure/godot/tests/test_playtest_ch06.gd`:** promoted both directions of `Special 2` (`LOC_PLOVER` <-> `LOC_Y2` carrying `EMERALD`) into hard regression assertions (`65 checks, 0 failures`).

## Files

- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch06.gd`
- `project_state/reports/PLAYTEST_CH_06.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_006_fix_special2_emerald/CHANGE.md`

## Verification

- `test_playtest_ch06.gd` -> PASS (`65 checks, 0 failures`)
- `test_travel_cycle.gd` -> PASS (`53 checks, 0 failures`)
- `test_treasure_puzzles.gd` -> PASS (`40 checks, 0 failures`)
- `test_hints_and_full_endgame428.gd` -> PASS (`17 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
