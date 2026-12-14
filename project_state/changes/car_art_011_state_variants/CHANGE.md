# CHANGE: CAR-ART-011 — Underground Environmental State Variants (FISSURE, DOOR, PLANT, RESER, MIRROR, CHASM, VEND)

## Metadata

- **Cut ID:** `CAR-ART-011`
- **Status:** `CLOSED / PASS`
- **Baseline:** `d6790b196cd716440ed9473aa2cd24419081022e`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/UNDERGROUND_VECTOR_ART_CONTRACT.md`

## Summary

Authored, compiled, registered, and verified **13** state-variant `CAR-ART-002-experimental-v1` Direction C (`Linea solar`, `736 x 400`, `3.5s` playback) vector scenes covering all **7** underground environmental state objects across **12** bound locations:

- `FISSURE` (`LOC_EASTBANK`, `LOC_WESTBANK`): `LOC_EASTBANK_BRIDGED`, `LOC_WESTBANK_BRIDGED` (`BRIDGED`).
- `DOOR` (`LOC_IMMENSE`): `LOC_IMMENSE_OPEN` (`DOOR_UNRUSTED`).
- `PLANT` (`LOC_WESTPIT`, `LOC_WESTEND`, `LOC_EASTEND`): `LOC_WESTPIT_BELLOWING` (`PLANT_BELLOWING`), `LOC_WESTPIT_GROWN`, `LOC_WESTEND_GROWN`, `LOC_EASTEND_GROWN` (`PLANT_GROWN`).
- `RESER` (`LOC_RESERVOIR`): `LOC_RESERVOIR_PARTED` (`WATERS_PARTED`).
- `MIRROR` (`LOC_MIRRORCANYON`, `LOC_NE`): `LOC_MIRRORCANYON_BROKEN`, `LOC_NE_BROKEN` (`MIRROR_BROKEN`).
- `CHASM` (`LOC_SWCHASM`, `LOC_NECHASM`): `LOC_SWCHASM_BRIDGED`, `LOC_NECHASM_BRIDGED` (`TROLL_BRIDGE`).
- `VEND` (`LOC_DEADEND13`): `LOC_DEADEND13_UNBLOCKED` (`VEND_UNBLOCKS`).

Added a structural `initial_state` fallback in `IllustrationView.resolve_visual_state()` so lazily-initialized structural objects resolve their canonical initial state immediately upon room entry, while preserving `PITCH_DARK` darkness overrides.

This cut completes the full underground vector art production plan (`CAR-ART-006` through `CAR-ART-011`): **131** registered progressive scenes in `vector_manifest.json`, **162/162** standing rooms covered across all 11 chapters, and **13** state-bound locations (`LOC_GRATE` + 12 underground rooms).

## Files

- `07_godot_open_adventure/godot/src/ui/illustration_view.gd`
- `07_godot_open_adventure/tools/build_art_variants.py`
- `07_godot_open_adventure/godot/data/vector_variants/*.json` (13 compiled variant scenes)
- `07_godot_open_adventure/godot/data/vector_manifest.json` (131 scenes, 13 `state_bindings`)
- `07_godot_open_adventure/godot/tests/test_art_variants.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_art_011_state_variants/CHANGE.md`

## Verification

- `python 07_godot_open_adventure/tools/build_art_variants.py --check` -> PASS (13 verified)
- `test_art_variants.gd` -> PASS (`460 checks, 0 failures`)
- `test_art_batch4.gd` -> PASS (`1097 checks, 0 failures`; `162/162` global standing-room coverage)
- `test_vector_manifest.gd` -> PASS (`545 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
