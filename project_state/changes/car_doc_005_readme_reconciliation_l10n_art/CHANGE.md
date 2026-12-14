# CHANGE: CAR-DOC-005 — README Reconciliation (CAR-L10N-001..005 & CAR-ART-006..011)

## Metadata

- **Cut ID:** `CAR-DOC-005`
- **Status:** `CLOSED / PASS`
- **Baseline:** `19af0ddc32a0c45c1da30521eb68761e7409616d`
- **Authority:** `AGENTS.md`, `CAR-AUTO-001`

## Summary

Reconciled [README.md](../../../README.md) and [07_godot_open_adventure/README.md](../../../07_godot_open_adventure/README.md) with all completed cuts through `CAR-ART-011`:

- Replaced obsolete CH_01-only art and CH_02–CH_11 English-only claims with the verified current state (`CAR-CORE-001`..`012`, `CAR-L10N-001`..`005` 100 % `ES`/`EN` localization, `CAR-ART-006`..`011` 131 progressive vector scenes, 162/162 standing rooms, `PITCH_DARK`, and 13 state-bound locations).
- Updated verified check counts in the root `README.md` table (`run_tests.gd`: 1,523; `test_l10n_infrastructure.gd`: 2,439; `test_vector_manifest.gd`: 545; `test_art_batch1..4.gd`: 682 / 551 / 881 / 1,097; `test_art_variants.gd`: 460) and linked all `CAR-L10N-*` and `CAR-ART-*` change records.
- Updated the `07_godot_open_adventure/README.md` directory tree and known limitations while preserving license notices (`GPL-3.0-or-later`, `BSD-2-Clause`, `NOTICE.md`), `Steamworks: PENDING / NOT INTEGRATED`, and the pending status of audio, visual/UI polish, and human playthrough validation.

## Files

- `README.md`
- `07_godot_open_adventure/README.md`
- `project_state/CURRENT_STATE.md`
- `project_state/changes/car_doc_005_readme_reconciliation_l10n_art/CHANGE.md`

## Verification

- `git diff --check` + `tools/finalize_cut.ps1` (including `07_godot_open_adventure/tools/verify.ps1` and `sync_to_drive.ps1`).
