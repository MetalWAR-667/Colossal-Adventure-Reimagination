# CHANGE: CAR-AUDIO-001 — Decoupled Procedural Audio & Mute Toggle

## Metadata

- **Cut ID:** `CAR-AUDIO-001`
- **Status:** `CLOSED / PASS`
- **Baseline:** `ee3e1700e0a444b5348996bd803d148dd31cd2ca`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`

## Summary

Implemented a decoupled, 100 % self-contained procedural audio controller in pure GDScript (`AudioController`) with zero external assets and zero coupling to engine/parser/RNG determinism:

- **Procedural synthesis (`audio_controller.gd`):** lazy per-instance `AudioStreamWAV` synthesis (`11025 Hz` seamless loop beds for `surface`, `water`, `cavern`, `volcano`; `22050 Hz` tactile envelopes for `command`, `move`, `lamp_on`, `lamp_off`, `treasure`, `danger`, `combat`, `death`, `victory`) played through a fixed 3-node `AudioStreamPlayer` pool (1 ambient + 2 SFX) using a private integer LCG for noise.
- **Read-only turn observer (`main.gd`):** `capture_snapshot()` + `observe_turn()` inspect before/after turn state without modifying `Interpreter`, `GameState`, `OaRng`, `Parser`, or `WorldData`.
- **Localized Mute toggle (`main.gd`):** added `_btn_audio` in `_quick_bar` toggling between `Sonido` / `Silenciado` (ES) and `Audio` / `Muted` (EN) while preserving `terminal.input` focus.
- **Headless verification (`test_audio.gd`):** validates biome classification, all 9 SFX WAV buffers, state-transition triggers, mute suppression, localized button states, and bounded node pool under `--headless` (`Dummy` audio driver).

## Files

- `07_godot_open_adventure/godot/src/audio/audio_controller.gd` (+ `.uid`)
- `07_godot_open_adventure/godot/src/ui/main.gd`
- `07_godot_open_adventure/godot/tests/test_audio.gd` (+ `.uid`)
- `07_godot_open_adventure/tools/verify.ps1`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_audio_001_procedural_audio_and_mute/CHANGE.md`

## Verification

- `test_audio.gd` -> PASS (`46 checks, 0 failures`)
- `test_ui_ux.gd` -> PASS (`31 checks, 0 failures`)
- `test_runtime_illustration.gd` -> PASS (`64 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
