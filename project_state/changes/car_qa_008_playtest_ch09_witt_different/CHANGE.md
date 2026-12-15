# CHANGE: CAR-QA-008 — Spanish Playtest QA for CH_09 (Witt's End & Maze All-Different)

## Metadata

- **Cut ID:** `CAR-QA-008`
- **Status:** `CLOSED / PASS`
- **Baseline:** `30559c6f4488c332616b51c928840fc505e3c15f`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `02_archaeology/CHAPTERS_02_11_WALKTHROUGH_GUIDE.md`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Executed full Spanish playtest QA over `CH_09` (`CH_WITT_DIFFERENT`, 17 standing rooms + `LOC_BADDIRECTION`):

- **`07_godot_open_adventure/godot/tests/test_playtest_ch09.gd`:** covers `LOC_ANTEROOM` (`MAGAZINE` read/take), `LOC_WITTSEND` (+1 bonus score, `WAY_BLOCKED`, `FUTILE_CRAWL` + `ESTE` escape), `LOC_DIFFERENT1`–`11` (`NOBACK`), `LOC_DEADEND13` (`COINS` -> `FRESH_BATTERIES` recharge, `ATACAR`/`GOLPEAR LA MAQUINA` -> `VEND_UNBLOCKS` + `LOC_DEADEND13_UNBLOCKED`, `LOC_BADDIRECTION`), `LOC_ROUGHHEWN`, `LOC_LARGE` (`OGRE`, `TIRAR EL HACHA`, dwarf panic), `LOC_STOREROOM`, `17/17` visual coverage, `cavern` biome audio, and Spanish phrasing probes (`75 checks, 0 failures`).
- **`07_godot_open_adventure/tools/verify.ps1`:** registered `test_playtest_ch09.gd`.
- **`project_state/reports/PLAYTEST_CH_09.md`:** logged `0 P0`, `1 P1` (`QA-08-01`: `INSERTAR`/`INTRODUCIR`/`METER`/`ECHAR LAS MONEDAS` at vending machine in `LOC_DEADEND13`), and `0 P2`.

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch09.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch09.gd.uid`
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_09.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_008_playtest_ch09_witt_different/CHANGE.md`

## Verification

- `test_playtest_ch09.gd` -> PASS (`75 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
