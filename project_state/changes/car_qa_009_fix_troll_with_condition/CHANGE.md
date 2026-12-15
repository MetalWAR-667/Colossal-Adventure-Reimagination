# CHANGE: CAR-QA-009-FIX — Resolve P0 Multi-Location TROLL "with" Condition

## Metadata

- **Cut ID:** `CAR-QA-009-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `2fb21e4ee30c54e5068a43dd6da1ee68847d7ae6`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Resolved `QA-09-01` (`P0`) from `project_state/reports/PLAYTEST_CH_08_11.md`, completing the entire 9-chapter Spanish QA campaign (`CAR-QA-001`–`CAR-QA-009`) with `0 P0` and `0 P1` open:

- **`07_godot_open_adventure/godot/src/core/interpreter.gd`:** in `_condition_holds()`, changed `"with"` travel rule evaluation from `state.is_here(rule.cond_object) or state.is_carried(rule.cond_object)` to `_is_here(rule.cond_object)`, so multi-location structural objects (`TROLL`) properly block unpaid crossings on both `LOC_SWCHASM` and `LOC_NECHASM`.
- **`07_godot_open_adventure/godot/tests/test_playtest_ch08_11.gd`:** promoted unpaid-troll blocking checks on both `LOC_SWCHASM` and `LOC_NECHASM` into hard regression assertions (`85 checks, 0 failures`).

## Files

- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch08_11.gd`
- `project_state/reports/PLAYTEST_CH_08_11.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_009_fix_troll_with_condition/CHANGE.md`

## Verification

- `test_playtest_ch08_11.gd` -> PASS (`85 checks, 0 failures`)
- `test_upstream_troll_bear.gd` -> PASS (`20 checks, 0 failures`)
- `test_upstream_endgame_blast.gd` -> PASS (`37 checks, 0 failures`)
- `test_hints_and_full_endgame428.gd` -> PASS (`17 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
