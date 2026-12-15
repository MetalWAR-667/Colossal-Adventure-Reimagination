# CHANGE: CAR-QA-004 — Spanish Playtest QA for CH_04 (Maze All-Alike)

## Metadata

- **Cut ID:** `CAR-QA-004`
- **Status:** `CLOSED / PASS`
- **Baseline:** `285709c62f0d4c457e63850a1bfd48099be848f1`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `02_archaeology/CHAPTERS_02_11_WALKTHROUGH_GUIDE.md`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Executed full Spanish playtest QA over `CH_04` (`CH_MAZE_ALIKE`, 31 standing rooms):

- **`07_godot_open_adventure/godot/tests/test_playtest_ch04.gd`:** covers `LOC_MISTWEST`, `LOC_PARALLEL2` transit, `LOC_LONGEAST`/`LOC_LONGWEST`, `LOC_DIFFERENT1` (`nodwarves`), `LOC_DEADEND7`, `LOC_ALIKE1`–`LOC_ALIKE14`, `LOC_MAZEEND*`, `LOC_PITBRINK`, `LOC_MAZEEND12` pirate chest, `NOBACK` (`VOLVER`/`ATRAS`), breadcrumb `DEJAR LA COMIDA`, pirate robbery, dwarf `LANZAR EL HACHA` combat, `LOC_TOPSTALACTITE` stochastic descent, `PITCH_DARK`, `31/31` visual coverage, `cavern` biome audio, and Spanish phrasing probes (`103 checks, 0 failures`).
- **`07_godot_open_adventure/tools/verify.ps1`:** registered `test_playtest_ch04.gd`.
- **`project_state/reports/PLAYTEST_CH_04.md`:** logged `0 P0`, `1 P1` (`QA-04-01`: `TIRAR EL HACHA` -> `DROP AXE` instead of `THROW AXE` when a dwarf is present), and `1 P2` (`QA-04-02`: `NO` negation collision vs `NOROESTE`).

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch04.gd`
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_04.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_004_playtest_ch04_maze_alike/CHANGE.md`

## Verification

- `test_playtest_ch04.gd` -> PASS (`103 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
