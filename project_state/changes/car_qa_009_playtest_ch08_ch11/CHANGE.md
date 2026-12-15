# CHANGE: CAR-QA-009 — Spanish Playtest QA for CH_08 (Repository/Volcano) & CH_11 (Special)

## Metadata

- **Cut ID:** `CAR-QA-009`
- **Status:** `CLOSED / PASS`
- **Baseline:** `57f8e0d84c48cfa50ed8021069ef42cdbb8945d2`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `02_archaeology/CHAPTERS_02_11_WALKTHROUGH_GUIDE.md`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Executed full Spanish playtest QA over `CH_08` (`CH_REPOSITORY`, 13 standing rooms) and `CH_11` (`CH_SPECIAL`, 7 non-standing/forced/lethal rooms):

- **`07_godot_open_adventure/godot/tests/test_playtest_ch08_11.gd`:** covers `LOC_WINDING`, `LOC_SWCHASM` ↔ `LOC_NECHASM` (`Special 3`, troll toll, bear bridge collapse, `LOC_NOMAKE`), `LOC_CORRIDOR`, `LOC_FORK`, `LOC_WARMWALLS`, `LOC_BREATHTAKING` (`volcano` + `LOC_GRUESOME`), `LOC_BOULDERS2` (`OBJ_63`), `LOC_LIMESTONE`, `LOC_BARRENFRONT`, `LOC_BARRENROOM` (bear + chain puzzle), closed-cave `LOC_NE` (`MIRROR_BROKEN`, `OYSTER` clue) → `LOC_SW` (`DETONAR`/`DINAMITAR` victory/splatter/defeat), `13/13` visual coverage, `7` `CH_SPECIAL` non-standing rooms, and audio biomes (`81 checks, 0 failures`).
- **`07_godot_open_adventure/tools/verify.ps1`:** registered `test_playtest_ch08_11.gd`.
- **`project_state/reports/PLAYTEST_CH_08_11.md`:** logged `1 P0` (`QA-09-01`: unpaid multi-location `TROLL` fails to block `"with"` travel rule because `_condition_holds` uses `state.is_here` instead of `_is_here`), `0 P1`, and `1 P2` (`QA-09-02`: `BEAR` inventory string).

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch08_11.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch08_11.gd.uid`
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_08_11.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_009_playtest_ch08_ch11/CHANGE.md`

## Verification

- `test_playtest_ch08_11.gd` -> PASS (`81 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
