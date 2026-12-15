# CHANGE: CAR-QA-003 — Spanish Playtest QA for CH_03 (Central Complex / CH_CENTRAL)

## Metadata

- **Cut ID:** `CAR-QA-003`
- **Status:** `CLOSED / PASS`
- **Baseline:** `524a61d6f9a6dd68dbe1fb5ffa0791a843e69f0c`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`

## Summary

Executed a full Spanish playtest QA session over `CH_03` (`CH_CENTRAL`) against the live Godot 4.7.2 runtime (`WorldData`, `Interpreter`, `IllustrationView`, `AudioController`), registered `test_playtest_ch03.gd` in `verify.ps1`, and logged findings in `PLAYTEST_CH_03.md` and `PLAYTEST_INDEX.md`:

- **Focal playtest (`test_playtest_ch03.gd`):** exercises `LOC_KINGHALL` (snake/bird puzzle), `LOC_SOUTHSIDE`, `LOC_FLOORHOLE`, `LOC_WESTSIDE`, `LOC_CROSSOVER`, `LOC_EASTEND`/`LOC_EASTPIT` (oil), `LOC_WESTEND`/`LOC_WESTPIT` (`PLANT_THIRSTY` → `PLANT_BELLOWING` → `PLANT_GROWN` + `LOC_WESTPIT_*` / `LOC_WESTEND_GROWN` / `LOC_EASTEND_GROWN`), `LOC_NARROW`, `LOC_GIANTROOM`, `LOC_CAVEIN`, `LOC_IMMENSE` (`DOOR_RUSTED` → `DOOR_UNRUSTED` / `LOC_IMMENSE_OPEN`), and `LOC_WATERFALL` (`water` biome), plus `14/14` standing-room visual coverage.
- **QA findings (`PLAYTEST_CH_03.md`):** `0 P0` blockers, `3 P1` (`REGAR LA PLANTA`, `LIBERAR AL PAJARO`, `SUBIR PLANTA`), and `1 P2` (`EMPTY_BOTTLE` message when pouring oil). No engine code was silently modified in this QA cut.

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch03.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_03.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_003_playtest_ch03_central/CHANGE.md`

## Verification

- `test_playtest_ch03.gd` -> PASS (`54 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
