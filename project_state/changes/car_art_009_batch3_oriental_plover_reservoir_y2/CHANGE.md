# CHANGE: CAR-ART-009 — Batch 3 Underground Vector Art (CH_Y2_WINDOWS, CH_ORIENTAL_PLOVER, CH_RESERVOIR)

## Metadata

- **Cut ID:** `CAR-ART-009`
- **Status:** `CLOSED / PASS`
- **Baseline:** `3991d991414955c36d81827a609637fa78b1cbb8`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/UNDERGROUND_VECTOR_ART_CONTRACT.md`

## Summary

Authored and verified **29** unique `CAR-ART-002-experimental-v1` Direction C (`Linea solar`, `736 x 400`, `3.5s` playback) vector scenes covering 100% of the standing rooms across three underground chapters:

- `CH_Y2_WINDOWS` (7): `LOC_Y2`, `LOC_JUMBLE`, `LOC_WINDOW1`, `LOC_BROKEN`, `LOC_SMALLPITBRINK`, `LOC_SMALLPIT`, `LOC_DUSTY`.
- `CH_ORIENTAL_PLOVER` (11): `LOC_INCLINE`, `LOC_SOFTROOM`, `LOC_ORIENTAL`, `LOC_MISTY`, `LOC_ALCOVE`, `LOC_PLOVER`, `LOC_DARKROOM`, `LOC_ARCHED`, `LOC_SHELLROOM`, `LOC_SLOPING1`, `LOC_CULDESAC`.
- `CH_RESERVOIR` (11): `LOC_MIRRORCANYON`, `LOC_WINDOW2`, `LOC_RESERVOIR`, `LOC_RESBOTTOM`, `LOC_RESNORTH`, `LOC_TREACHEROUS`, `LOC_STEEP`, `LOC_CLIFFBASE`, `LOC_CLIFFACE`, `LOC_CLIFFLEDGE`, `LOC_REACHDEAD`.

No movable objects were baked into room backgrounds, and `LOC_START`, `vector_ch01/`, `vector_batch1/`, `vector_batch2/`, and `art_ch01.json` remain untouched. State variants (`RESER`, `MIRROR`, etc.) remain deferred to `CAR-ART-011`.

## Files

- `07_godot_open_adventure/tools/build_art_batch3.py`
- `07_godot_open_adventure/godot/data/vector_batch3/loc_*.json` (29 compiled scenes)
- `07_godot_open_adventure/godot/data/vector_manifest.json` (88 registered scenes total)
- `07_godot_open_adventure/godot/tests/test_art_batch3.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_art_009_batch3_oriental_plover_reservoir_y2/CHANGE.md`

## Verification

- `python 07_godot_open_adventure/tools/build_art_batch3.py --check` -> PASS (29 verified)
- `test_art_batch3.gd` -> PASS (`881 checks, 0 failures`; 29/29 standing-room coverage)
- `test_vector_manifest.gd` -> PASS (`373 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
