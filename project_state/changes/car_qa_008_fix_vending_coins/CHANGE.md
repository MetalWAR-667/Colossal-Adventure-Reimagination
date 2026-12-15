# CHANGE: CAR-QA-008-FIX — Support INSERTAR/INTRODUCIR/METER/ECHAR MONEDAS at Vending Machine

## Metadata

- **Cut ID:** `CAR-QA-008-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `2eaa3fa3cd61e3ddc7d5e9d3f545c56b4065857e`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Resolved `QA-08-01` (`P1`) from `project_state/reports/PLAYTEST_CH_09.md`:

- **`07_godot_open_adventure/godot/data/l10n_es/parser_es.json`:** added `"INSER"`, `"INTRO"`, `"PONER"`, and `"PON"` under `DROP` in `"actions"`.
- **`07_godot_open_adventure/godot/src/core/interpreter.gd`:** in `_preprocess_command()`, rewrites `METER`/`METE`/`ECHAR`/`ECHA` + `COINS` to `DROP COINS` when `_is_here("VEND")` is true, preserving `INSIDE` and `POUR` everywhere else.
- **`07_godot_open_adventure/godot/tests/test_playtest_ch09.gd`:** promoted `METER LAS MONEDAS`, `ECHAR LAS MONEDAS`, `INSERTAR LAS MONEDAS`, and `INTRODUCIR LAS MONEDAS` into hard regression assertions (`83 checks, 0 failures`).

## Files

- `07_godot_open_adventure/godot/data/l10n_es/parser_es.json`
- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch09.gd`
- `project_state/reports/PLAYTEST_CH_09.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_008_fix_vending_coins/CHANGE.md`

## Verification

- `test_playtest_ch09.gd` -> PASS (`83 checks, 0 failures`)
- `test_upstream_vending.gd` -> PASS (`9 checks, 0 failures`)
- `test_preprocess_command.gd` -> PASS (`14 checks, 0 failures`)
- `test_l10n_infrastructure.gd` -> PASS (`2445 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
