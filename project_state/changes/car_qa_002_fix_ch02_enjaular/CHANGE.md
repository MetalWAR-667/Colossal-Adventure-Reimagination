# CHANGE: CAR-QA-002-FIX — Support ENJAULAR/ATRAPAR PAJARO in Spanish Preprocessor

## Metadata

- **Cut ID:** `CAR-QA-002-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `550e339c8dc6cb1490c762a807c710aef2596bad`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`

## Summary

Resolved `QA-02-01` (`P1`) from `project_state/reports/PLAYTEST_CH_02.md`:

- **`_preprocess_command()` in `interpreter.gd`:** extended the `cage bird` pattern to recognize Spanish stems `ENJAU` (`enjaular`) and `ATRAP` (`atrapar`) when both `CAGE` and `BIRD` are present, translating them cleanly to `CARRY BIRD`.
- **`test_playtest_ch02.gd`:** converted the `ENJAULAR PAJARO` probe into hard assertions covering `ENJAULAR AL PAJARO` and `ATRAPAR AL PAJARO` (`56 checks, 0 failures`).

## Files

- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch02.gd`
- `project_state/reports/PLAYTEST_CH_02.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_002_fix_ch02_enjaular/CHANGE.md`

## Verification

- `test_playtest_ch02.gd` -> PASS (`56 checks, 0 failures`)
- `test_preprocess_command.gd` -> PASS (`14 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
