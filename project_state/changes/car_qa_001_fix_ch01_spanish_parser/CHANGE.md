# CHANGE: CAR-QA-001-FIX — Fix CH_01 Spanish Parser P1 Frictions

## Metadata

- **Cut ID:** `CAR-QA-001-FIX`
- **Status:** `CLOSED / PASS`
- **Baseline:** `aaa79121cefb1fcc50e4f0a21a50b21275b75328`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`, `03_reinterpretation/GLOSSARY_ES.md`

## Summary

Resolved all three `P1` Spanish parser ergonomics findings logged in `project_state/reports/PLAYTEST_CH_01.md` without affecting English upstream oracle replays, historical `ENTRANCE` rules, or `OaRng`:

- **`QA-01-01` (`_do_pour` in `interpreter.gd`):** `VACIAR BOTELLA` (`POUR BOTTLE`) now resolves `BOTTLE` to its held liquid (`WATER`/`OIL`) or returns the natural `POUR` empty-bottle message instead of `"No puedes llenar eso."`.
- **`QA-01-02` (`_preprocess_command` in `interpreter.gd`):** `ENTRAR` / `ENTRAR CASA` fall back contextually to `INSIDE`, `ENTER`, or the second word's motion when the current room has no `ENTRANCE` travel rule (preserving `ENTRANCE` at `LOC_GRATE`).
- **`QA-01-03` (`submit` in `interpreter.gd`):** in localized `es` mode, Spanish articles/prepositions (`_SPANISH_FILLERS`) are compacted when `input_words.size() > 2` so natural commands like `COGER LAS LLAVES`, `ABRIR LA REJA`, and `ENTRAR A LA CASA` succeed cleanly while non-article >2-word inputs still return `TWO_WORDS`.

## Files

- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_playtest_ch01.gd`
- `project_state/reports/PLAYTEST_CH_01.md`
- `project_state/reports/PLAYTEST_INDEX.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_qa_001_fix_ch01_spanish_parser/CHANGE.md`

## Verification

- `test_playtest_ch01.gd` -> PASS (`95 checks, 0 failures`)
- `test_preprocess_command.gd` -> PASS (`14 checks, 0 failures`)
- `test_l10n_infrastructure.gd` -> PASS (`2439 checks, 0 failures`)
- `test_hints_and_full_endgame428.gd` -> PASS (`17 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
