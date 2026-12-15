# CHANGE: CAR-QA-006 — Spanish Playtest QA for CH_06 (Oriental & Plover)

## Metadata

- **Cut ID:** `CAR-QA-006`
- **Status:** `CLOSED / PASS`
- **Baseline:** `f42375d9338ac2cd48523b84e5a6f34549313a53`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `02_archaeology/CHAPTERS_02_11_WALKTHROUGH_GUIDE.md`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Executed full Spanish playtest QA over `CH_06` (`CH_ORIENTAL_PLOVER`, 11 standing rooms + `LOC_FOOF5`):

- **`07_godot_open_adventure/godot/tests/test_playtest_ch06.gd`:** covers `LOC_SOFTROOM`, `LOC_ORIENTAL`, `PILLOW` + `VASE` safe/broken drop, `LOC_INCLINE`, `LOC_MISTY`, `LOC_ALCOVE` ↔ `LOC_PLOVER` (`Special 1`), `LOC_Y2` → `LOC_FOOF5` → `LOC_PLOVER`, `LOC_DARKROOM` (`LEER LA TABLILLA`, `PYRAMID`), `LOC_SHELLROOM` ↔ `LOC_ARCHED`, `CLAM_BLOCKER`, `ABRIR LA ALMEJA` with `TRIDENT` → `OYSTER` + `PEARL` in `LOC_CULDESAC`, `11/11` visual coverage, audio biomes (`cavern`/`water`), and Spanish phrasing probes (`59 checks, 0 failures`).
- **`07_godot_open_adventure/tools/verify.ps1`:** registered `test_playtest_ch06.gd`.
- **`project_state/reports/PLAYTEST_CH_06.md`:** logged `1 P0` (`QA-06-01`: `Special 2` `PLOVER` while carrying `EMERALD` freezes in `DEPENDENCY_PENDING` because `interpreter.gd:943` checks `world.objects.has("EMERALD")` instead of `world.world_object("EMERALD")`).

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch06.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch06.gd.uid`
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_06.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_006_playtest_ch06_oriental_plover/CHANGE.md`

## Verification

- `test_playtest_ch06.gd` -> PASS (`59 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
