# CHANGE: CAR-QA-002 — Spanish Playtest QA for CH_02 (Cave Entry / CH_ENTRY)

## Metadata

- **Cut ID:** `CAR-QA-002`
- **Status:** `CLOSED / PASS`
- **Baseline:** `afe00bcab0b58078b42fa023609cf41cca49041e`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`

## Summary

Executed a full Spanish playtest QA session over `CH_02` (`CH_ENTRY`) against the live Godot 4.7.2 runtime (`WorldData`, `Interpreter`, `IllustrationView`, `AudioController`), registered `test_playtest_ch02.gd` in `verify.ps1`, and logged findings in `PLAYTEST_CH_02.md` and `PLAYTEST_INDEX.md`:

- **Focal playtest (`test_playtest_ch02.gd`):** exercises `LOC_BELOWGRATE`, `LOC_COBBLE`, `LOC_DEBRIS` (`PITCH_DARK` ↔ lit), `XYZZY` (`LOC_BUILDING` ↔ `LOC_DEBRIS`), `LOC_AWKWARD`, `LOC_BIRDCHAMBER` (rod/bird/cage puzzle), `LOC_PITTOP` (`LOC_CRACK`), `LOC_MISTHALL`, `LOC_NUGGET` (`LOC_DOME` weight trap), and `LOC_EASTBANK` / `LOC_WESTBANK` (`FISSURE` `UNBRIDGED` ↔ `BRIDGED`, diamonds), plus `10/10` standing-room visual coverage and `cavern`/`water` biome transitions.
- **QA findings (`PLAYTEST_CH_02.md`):** `0 P0` blockers, `1 P1` (`ENJAULAR PAJARO` missing from `_word_is_cage()`), and `1 P2` (`LOC_CRACK` bounce). No engine code was silently modified in this QA cut.

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch02.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_02.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_002_playtest_ch02_entry/CHANGE.md`

## Verification

- `test_playtest_ch02.gd` -> PASS (`54 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
