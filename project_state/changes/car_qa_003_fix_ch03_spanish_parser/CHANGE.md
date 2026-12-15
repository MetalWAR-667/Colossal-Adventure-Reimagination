# CHANGE: CAR-QA-003-FIX — Resolve CH_03 Spanish Parser P1 Frictions

## Metadata

- **Cut ID:** `CAR-QA-003-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `f0c0c64819ed4360b80962eadc93fba829ddf8c8`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Resolved all three `P1` Spanish parser frictions logged in `project_state/reports/PLAYTEST_CH_03.md`:

- **`07_godot_open_adventure/godot/data/l10n_es/parser_es.json`:** added `"LIBER": "DROP"` (`LIBERAR AL PAJARO` -> `DROP BIRD`, fixing `QA-03-02`) and `"ENGRA": "POUR"` (`ENGRASAR LA PUERTA`), while preserving `"ESCAL": "MOT_10"`.
- **`07_godot_open_adventure/godot/src/core/interpreter.gd`:**
  - In `_do_pour()`: extended noun resolution so `PLANT` or `DOOR` when present (`_is_here()`) resolves to the carried bottle's liquid (`WATER` or `OIL`), or returns `world.action_message("POUR")` when the carried bottle is empty (fixing `QA-03-01`: `REGAR LA PLANTA`).
  - In `_preprocess_command()`: mapped 2-word `SUBIR PLANTA` / `ESCALAR LA PLANTA` (`UP` or `ESCAL` + `PLANT`/`PLANT2` when `PLANT` is here and room has `MOT_56`) to `Command.Kind.MOTION` / `"MOT_56"` (`CLIMB`), while keeping bare `SUBIR` as `UP` (fixing `QA-03-03`).
- **`07_godot_open_adventure/godot/tests/test_playtest_ch03.gd`:** converted all `CH_03` observational probes into hard regression assertions (`69 checks, 0 failures`).

## Files

- `07_godot_open_adventure/godot/data/l10n_es/parser_es.json`
- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch03.gd`
- `project_state/reports/PLAYTEST_CH_03.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_003_fix_ch03_spanish_parser/CHANGE.md`

## Verification

- `test_playtest_ch03.gd` -> PASS (`69 checks, 0 failures`)
- `test_preprocess_command.gd` -> PASS (`14 checks, 0 failures`)
- `test_l10n_infrastructure.gd` -> PASS (`2441 checks, 0 failures`)
- `test_hints_and_full_endgame428.gd` -> PASS (`17 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
