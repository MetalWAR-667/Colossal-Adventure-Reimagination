# CAR-ART-008 — Lote 2 de arte vectorial subterráneo (`CH_MAZE_ALIKE` + `CH_BEDQUILT`)

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14 (`TECHNICAL VERIFICATION COMPLETE / MANUAL_VALIDATION PENDING` para aceptación visual humana).
**Baseline:** `cd1c8c6bfc629d80f7fd0169a44cb07633f6acda`.

## Alcance

Segundo lote de producción vectorial del subsuelo (**22 escenas únicas + 26 alias**, cubriendo las **48 salas estables** de `CH_MAZE_ALIKE` y `CH_BEDQUILT`):

1. **22 escenas en `07_godot_open_adventure/godot/data/vector_batch2/` ([build_art_batch2.py](../../07_godot_open_adventure/tools/build_art_batch2.py)):**
   - `CH_MAZE_ALIKE` (7 únicas): `LOC_MISTWEST`, `LOC_ALIKE1`, `LOC_MAZEEND1`, `LOC_PITBRINK`, `LOC_LONGEAST`, `LOC_LONGWEST`, `LOC_TOPSTALACTITE`.
   - `CH_BEDQUILT` (15 únicas): `LOC_COMPLEX`, `LOC_BEDQUILT`, `LOC_SWISSCHEESE`, `LOC_SLAB`, `LOC_SECRET1`, `LOC_SECRET2`, `LOC_THREEJUNCTION`, `LOC_LOWROOM`, `LOC_DEADCRAWL`, `LOC_SECRET3`, `LOC_WIDEPLACE`, `LOC_TIGHTPLACE`, `LOC_TALL`, `LOC_BOULDERS1`, `LOC_SECRET4`.
2. **Manifiesto y verificación:**
   - Registradas las 22 escenas y los 26 alias (`LOC_ALIKE2..14`, `LOC_MAZEEND2..12` + `LOC_DEADEND7`, `LOC_SECRET5..6`) en [vector_manifest.json](../../07_godot_open_adventure/godot/data/vector_manifest.json).
   - Añadida la suite [test_art_batch2.gd](../../07_godot_open_adventure/godot/tests/test_art_batch2.gd) (paridad exacta área/hash/semilla BFS en Godot y cobertura 48/48) y `--check` en [verify.ps1](../../07_godot_open_adventure/tools/verify.ps1).

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local (`ALL CHECKS PASSED`).
