# CHANGE: CAR-QA-001 — Spanish Playtest QA for CH_01 (Surface World) & Master Playtest Index

## Metadata

- **Cut ID:** `CAR-QA-001`
- **Status:** `CLOSED / PASS`
- **Baseline:** `66626f2a480be4544774fa29804df6600133b847`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`

## Summary

Executed a full Spanish playtest QA session over `CH_01` (`CH_SURFACE`) against the live Godot 4.7.2 runtime (`WorldData`, `Interpreter`, `IllustrationView`, `AudioController`), established the master QA ledger `PLAYTEST_INDEX.md` (`CAR-QA-001`–`009`), and registered the focal regression suite in `verify.ps1`:

- **Focal playtest (`test_playtest_ch01.gd`):** exercises Spanish commands and synonyms across `LOC_START`, `LOC_BUILDING`, `LOC_HILL`, `LOC_ROADEND`, `LOC_FOREST1`, `LOC_VALLEY`, `LOC_SLIT`, `LOC_SEWER`, `LOC_GRATE` (`GRATE_CLOSED`↔`GRATE_OPEN`), and `LOC_BELOWGRATE`, plus `31/31` `CH_SURFACE` standing-room visual resolution and biome transitions (`surface`/`water`/`cavern`).
- **QA findings (`PLAYTEST_CH_01.md`):** `0 P0` blockers, `3 P1` Spanish parser UX frictions (`VACIAR BOTELLA`, `ENTRAR` at `LOC_START`, 3-word article phrases), and `1 P2` minor note (`SALIR AFUERA`). No engine code was silently modified in this QA cut.

## Files

- `07_godot_open_adventure/godot/tests/test_playtest_ch01.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/reports/PLAYTEST_CH_01.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_001_playtest_ch01_surface/CHANGE.md`

## Verification

- `test_playtest_ch01.gd` -> PASS (`85 checks, 0 failures`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
