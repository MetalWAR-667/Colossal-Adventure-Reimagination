# CHANGE: CAR-QA-007-FIX — Preserve Apostrophe in Spanish SAY Verbs for zzword

## Metadata

- **Cut ID:** `CAR-QA-007-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `3eef988b8dc73d561178d4a6fb50b80d59d65809`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`
- **Steamworks:** `PENDING / NOT INTEGRATED`

## Summary

Resolved `QA-07-01` (`P1`) from `project_state/reports/PLAYTEST_CH_07_10.md`:

- **`07_godot_open_adventure/godot/src/core/interpreter.gd`:** generalized `_do_say()` raw-argument extraction after the first space in `command.raw` (instead of checking only the English `"SAY"` prefix), stripping optional `""` or `«»` quotes. This preserves apostrophes in `zzword` (`I'EFX`) for `DECIR`, `DI`, `PRONUNCIAR`, and `HABLAR` as well as English `SAY` variants.
- **`07_godot_open_adventure/godot/tests/test_playtest_ch07_10.gd`:** promoted `DECIR <zzword>`, `DI <zzword>`, `PRONUNCIAR <zzword>`, and bare `<zzword>` into hard regression assertions (`87 checks, 0 failures`).

## Files

- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch07_10.gd`
- `project_state/reports/PLAYTEST_CH_07_10.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_007_fix_say_zzword/CHANGE.md`

## Verification

- `test_playtest_ch07_10.gd` -> PASS (`87 checks, 0 failures`)
- `test_upstream_zzword.gd` -> PASS (`9 checks, 0 failures`)
- `test_l10n_infrastructure.gd` -> PASS (`2441 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
