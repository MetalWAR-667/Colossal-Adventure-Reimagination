# CHANGE: CAR-QA-007 — Spanish Playtest QA for CH_07 (Reservoir) & CH_10 (Y2/Windows)

## Metadata

- **Cut ID:** `CAR-QA-007`
- **Status:** `CLOSED / PASS`
- **Baseline:** `949f0299ebb00c23563be9e7c5167097f451f4d6`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `02_archaeology/CHAPTERS_02_11_WALKTHROUGH_GUIDE.md`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Executed full Spanish playtest QA over `CH_07` (`CH_RESERVOIR`, 11 standing rooms) and `CH_10` (`CH_Y2_WINDOWS`, 7 standing rooms):

- **`07_godot_open_adventure/godot/tests/test_playtest_ch07_10.gd`:** covers `LOC_MIRRORCANYON` (`MIRROR_BROKEN`), `LOC_RESERVOIR` (`WATERS_PARTED` + `zzword`), `LOC_RESBOTTOM` (fatal `zzword`), `LOC_RESNORTH`, cliff ascent (`RABBITFOOT` vs `LOC_FOOTSLIP`), `LOC_REACHDEAD` (`OBJ_69`), `LOC_WINDOW2` (`LOC_NECKBROKE`), `LOC_Y2` (`PLUGH`, `LOC_FOOF3`/`LOC_FOOF4`, `LOC_JUMBLE`, `LOC_WINDOW1`), `LOC_BROKEN`, `LOC_SMALLPITBRINK`, `LOC_SMALLPIT` (`DONT_FIT`), `LOC_DUSTY`, `18/18` visual coverage, audio biomes (`water`/`cavern`), and Spanish phrasing probes (`84 checks, 0 failures`).
- **`07_godot_open_adventure/tools/verify.ps1`:** registered `test_playtest_ch07_10.gd`.
- **`project_state/reports/PLAYTEST_CH_07_10.md`:** logged `0 P0`, `1 P1` (`QA-07-01`: `DECIR <zzword>` loses apostrophe during tokenization and fails to part reservoir waters, whereas bare `<zzword>` works), and `1 P2` (`QA-07-02`: `COGER LA PATA DE CONEJO` word limit).

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch07_10.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch07_10.gd.uid`
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_07_10.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_007_playtest_ch07_ch10/CHANGE.md`

## Verification

- `test_playtest_ch07_10.gd` -> PASS (`84 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
