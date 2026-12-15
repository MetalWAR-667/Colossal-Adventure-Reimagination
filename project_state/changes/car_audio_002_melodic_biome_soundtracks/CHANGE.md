# CHANGE: CAR-AUDIO-002 — Procedural Melodic Biome Soundtracks & Harmonic SFX Polish

## Metadata

- **Cut ID:** `CAR-AUDIO-002`
- **Status:** `CLOSED / PASS`
- **Baseline:** `cf8b04f5d31749dc3c8bd85645737cad18e48dde`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`

## Summary

Replaced the short static sine-drone hum from `CAR-AUDIO-001` with bar-aligned procedural melodic themes (`7.68 s`–`8.96 s` seamless `LOOP_FORWARD` loops at `16000 Hz`) and warmer harmonic SFX envelopes in pure GDScript:

- **4 original biome themes (`audio_controller.gd`):**
  - `amb_surface`: Pastoral D-major plucked harp (`8.0 s`, warm D/G/A bass, subtle `0.25 s` echo, whisper breeze).
  - `amb_cavern`: Mysterious D-minor subterranean harp (`8.96 s`, spaced phrasing with rests, resonant `0.34 s` cave echo, zero hum).
  - `amb_water`: Sparkling E-minor/G-major celesta-bell arpeggios (`7.68 s`, crystal `0.28 s` echo, soft brook shimmer).
  - `amb_volcano`: Dramatic E-Phrygian low plucked adventure theme (`8.0 s`, deep bass pulse, `0.25 s` echo).
- **Harmonic SFX polish:** enriched `move`, `lamp_on`, `lamp_off`, `treasure`, `danger`, `combat`, `death`, and `victory` with 2nd-harmonic warmth and clean exponential decay envelopes while keeping `command` subtle.
- **Verification (`test_audio.gd`):** extended to assert multi-second `LOOP_FORWARD` WAV size and dynamic amplitude variation across bars (rejecting flat constant drones).

## Files

- `07_godot_open_adventure/godot/src/audio/audio_controller.gd`
- `07_godot_open_adventure/godot/tests/test_audio.gd`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_audio_002_melodic_biome_soundtracks/CHANGE.md`

## Verification

- `test_audio.gd` -> PASS (`62 checks, 0 failures`)
- `test_ui_ux.gd` -> PASS (`31 checks, 0 failures`)
- `test_runtime_illustration.gd` -> PASS (`64 checks, 0 failures`)
- `run_tests.gd` -> PASS (`1523 checks`)
- Full `07_godot_open_adventure/tools/verify.ps1` -> executed via `tools/finalize_cut.ps1`
