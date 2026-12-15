# CHANGE: CAR-UX-002 — Bilingual Frustration-Responsive Parser Replies

## Metadata

- **Cut ID:** `CAR-UX-002`
- **Status:** `CLOSED / PASS`
- **Baseline:** `a30a7cac4d71a51caa4eaba80f96979e0d7b27f5`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`

## Summary

Added a playful bilingual (`ES` / `EN`) frustration-responsive easter-egg module (`FrustrationResponses`) hooked into `Interpreter.submit()` exclusively for `Command.Kind.UNKNOWN` and >2-word frustrated inputs, without altering any historical Open Adventure verb or consuming `OaRng`:

- **5 categories (`frustration_responses.gd`):** insults (including `"¡imbécil!"` -> `"¡Le dijo la sartén al cazo!"`), profanity/curses, cave/maze frustration, dramatic pleas/threats, and meta/retro cheat codes (`IDDQD`, `IDKFA`, `GODMODE`), with deterministic rotation and a 5th-hit narrator patience footnote.
- **Historical safety (`interpreter.gd`):** ordinary unknown inputs still return `CANT_APPLY`, ordinary >2-word inputs still return `TWO_WORDS`, and historical verbs (including `FUCK`, `XYZZY`, `BLAST`) remain 100 % untouched.

## Files

- `07_godot_open_adventure/godot/src/core/frustration_responses.gd` (+ `.uid`)
- `07_godot_open_adventure/godot/src/core/interpreter.gd`
- `07_godot_open_adventure/godot/tests/test_frustration_responses.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_ux_002_frustration_responsive_parser/CHANGE.md`

## Verification

- `test_frustration_responses.gd` -> PASS (`13 checks, 0 failures`)
- `test_action_dispatch.gd` -> PASS (`6 checks, 0 failures`)
- `test_l10n_infrastructure.gd` -> PASS (`2439 checks, 0 failures`)
- `test_hints_and_full_endgame428.gd` -> PASS (`17 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
