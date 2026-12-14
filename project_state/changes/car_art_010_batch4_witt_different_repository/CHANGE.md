# CHANGE: CAR-ART-010 — Batch 4 Underground Vector Art (CH_WITT_DIFFERENT & CH_REPOSITORY)

## Metadata

- **Cut ID:** `CAR-ART-010`
- **Status:** `CLOSED / PASS`
- **Baseline:** `2e3b62bae1c6739b3788a1ebcc355984cfd97c89`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/UNDERGROUND_VECTOR_ART_CONTRACT.md`

## Summary

Authored and verified **30** unique `CAR-ART-002-experimental-v1` Direction C (`Linea solar`, `736 x 400`, `3.5s` playback) vector scenes covering 100% of the standing rooms across the final two chapters:

- `CH_WITT_DIFFERENT` (17): `LOC_ANTEROOM`, `LOC_WITTSEND`, `LOC_DIFFERENT1` through `LOC_DIFFERENT11` (all 11 maze rooms with distinct compositions), `LOC_DEADEND13`, `LOC_ROUGHHEWN`, `LOC_LARGE`, `LOC_STOREROOM`.
- `CH_REPOSITORY` (13): `LOC_NE`, `LOC_SW`, `LOC_SWCHASM`, `LOC_WINDING`, `LOC_NECHASM`, `LOC_CORRIDOR`, `LOC_FORK`, `LOC_WARMWALLS`, `LOC_BREATHTAKING`, `LOC_BOULDERS2`, `LOC_LIMESTONE`, `LOC_BARRENFRONT`, `LOC_BARRENROOM`.

This cut completes **100% standing-room progressive vector art coverage** (`162/162` non-null, non-forced, non-transient, non-lethal rooms across all 11 chapters), with **118** scenes registered in `vector_manifest.json`.

No movable objects (`VEND`, `OGRE`, `BEAR`, `CHAIN`, `DWARF`, `SNAKE`, `BIRD`, `CAGE`, `LAMP`, `KEYS`, `ROD`, `ROD2`, treasures) were painted into room backgrounds, and `LOC_START`, `vector_ch01/`, `vector_batch1/`, `vector_batch2/`, `vector_batch3/`, and `art_ch01.json` remain untouched. State variants (`CHASM`, `MIRROR`, `DRAGON`, `RESER`, etc.) remain deferred to `CAR-ART-011`.

## Files

- `07_godot_open_adventure/tools/build_art_batch4.py`
- `07_godot_open_adventure/godot/data/vector_batch4/loc_*.json` (30 compiled scenes)
- `07_godot_open_adventure/godot/data/vector_manifest.json` (118 registered scenes total)
- `07_godot_open_adventure/godot/tests/test_art_batch4.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_art_010_batch4_witt_different_repository/CHANGE.md`

## Verification

- `python 07_godot_open_adventure/tools/build_art_batch4.py --check` -> PASS (30 verified)
- `test_art_batch4.gd` -> PASS (`1097 checks, 0 failures`; `30/30` Batch 4 + `162/162` global standing-room coverage across all 11 chapters)
- `test_vector_manifest.gd` -> PASS (`493 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
